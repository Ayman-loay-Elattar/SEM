from core import *
from fastapi import FastAPI, Depends, Request
from fastapi.responses import FileResponse, JSONResponse
from fastapi.staticfiles import StaticFiles
from actions import run
from reports import workspace, report

app = FastAPI(title="SHEMS")
app.mount("/static", StaticFiles(directory=ROOT / "web"), name="static")


@app.get("/")
def index():
    return FileResponse(ROOT / "web/index.html")


def dbconn():
    with transaction() as d:
        yield d


def current(request: Request, d=Depends(dbconn)):
    token = request.headers.get("Authorization", "").removeprefix("Bearer ")
    rows = d.q(
        "SELECT v.user_id,v.session_id FROM v_session_state v JOIN USER_SESSION s USING(session_id) WHERE v.is_valid AND s.token_hash=%s",
        digest(token),
    )
    require(rows, "Please sign in again", 401)
    d.actor(rows[0]["user_id"])
    d.sid = rows[0]["session_id"]
    return d


@app.exception_handler(pymysql.MySQLError)
async def error(req, e):
    code = e.args[0]
    return JSONResponse(
        {
            "detail": (
                str(e.args[1])
                if code in [1644, 3819, 1048, 1364, 1406, 1264, 1292]
                else (
                    "Duplicate record"
                    if code == 1062
                    else f"Database request rejected ({code}). Check required fields and related IDs."
                )
            )
        },
        status_code=409,
    )


for exc in [KeyError, ValueError, TypeError]:
    app.add_exception_handler(
        exc,
        lambda req, e: JSONResponse(
            {"detail": "Missing or invalid field. " + str(e)[:90]}, status_code=422
        ),
    )


@app.get("/api/health")
def health(d=Depends(dbconn)):
    return d.one(
        "SELECT DATABASE() AS db,VERSION() AS mysql,COUNT(*) AS tables_count FROM information_schema.tables WHERE table_schema=DATABASE() AND table_type='BASE TABLE'"
    )


@app.get("/api/auth/me")
def me(d=Depends(current)):
    return d.account()


@app.post("/api/auth/logout")
def logout(d=Depends(current)):
    d.q("UPDATE USER_SESSION SET revoked_at=NOW(3) WHERE session_id=%s", d.sid)
    return {"ok": True}


@app.post("/api/auth/{mode}")
def signin(mode: str, p: dict, request: Request, d=Depends(dbconn)):
    email = p["email"].lower().strip()
    pw = p["password"]
    if mode == "signup":
        require(
            len(p["name"].strip()) >= 2
            and re.fullmatch(r"[^@\s]+@[^@\s]+\.[^@\s]+", email)
            and len(pw) >= 10
            and p["phone"].strip()
            and not p.get("role"),
            "Enter name, phone, valid email and 10+ character password. Roles are assigned separately.",
            422,
        )
        uid = d.add(
            "USER",
            full_name=p["name"],
            email=email,
            password_hash=password(pw),
            account_status="active",
            preferred_language=p.get("language", "en"),
        )
        d.q("INSERT INTO USER_PHONE VALUES(%s,%s)", uid, p["phone"])
    else:
        require(mode == "login", "Invalid request", 400)
        alias = {"shems_app": 1, "shems_tech": 51, "shems_readonly": 61, "platform": 98}
        rows = d.q(
            "SELECT user_id,password_hash FROM USER WHERE account_status='active' AND "
            + ("user_id" if email in alias else "email")
            + "=%s",
            alias.get(email, email),
        )
        h = rows[0]["password_hash"] if rows else ""
        require(
            "$" in h and hmac.compare_digest(h, password(pw, h.split("$")[0])),
            "Invalid sign-in",
            401,
        )
        uid = rows[0]["user_id"]
    d.actor(uid)
    token = secrets.token_urlsafe(40)
    d.q(
        "INSERT INTO USER_SESSION(token_hash,ip_address,user_agent,expires_at,user_id) VALUES(%s,%s,%s,NOW(3)+INTERVAL 8 HOUR,%s)",
        digest(token),
        request.client.host,
        request.headers.get("user-agent", ""),
        uid,
    )
    d.audit(mode, "USER", uid, {})
    return dict(account=d.account(), token=token)


@app.get("/api/workspace")
def data(site_id: int = 0, day: date | None = None, d=Depends(current)):
    return workspace(d, site_id, day)


@app.get("/api/report/{name}")
def reports(
    name: str,
    site_id: int = 0,
    start: date = date(2025, 1, 1),
    end: date = date(2025, 12, 31),
    d=Depends(current),
):
    return report(d, name, site_id, start, end)


@app.post("/api/action/{op}")
def action(op: str, p: dict, d=Depends(current)):
    result = run(d, op, p)
    if op not in ("catalog", "browse"):
        d.audit(op, "WEB", d.uid, {"fields": sorted(p.keys()), "result": result})
    return {"result": result}


@app.get("/api/inbox/{item}.pdf")
def pdf(item: int, d=Depends(current)):
    """Render an immutable scheduled snapshot for the recipient only."""
    from fastapi.responses import Response
    from reportlab.pdfgen.canvas import Canvas
    from reportlab.lib.pagesizes import landscape, A4
    from io import BytesIO
    import textwrap

    snapshot = json.loads(
        d.val(
            "SELECT change_payload FROM AUDIT_LOG_ENTRY WHERE target_entity_type='INBOX' AND action_verb='report' AND audit_id=%s AND target_entity_id=%s",
            item,
            d.uid,
        )
    )
    out = BytesIO()
    c = Canvas(out, pagesize=landscape(A4))
    y = 0
    for i, record in enumerate(snapshot["records"], 1):
        lines = textwrap.wrap(
            "    ".join(
                f"{k} = {v if v is not None else 'N/A'}" for k, v in record.items()
            ),
            width=128,
        )
        if y < 48 + len(lines) * 13:
            if y:
                c.showPage()
            c.setFont("Helvetica-Bold", 14)
            c.drawString(32, 555, snapshot["name"][:95])
            c.setFont("Courier", 9)
            y = 525
        c.drawString(32, y, str(i))
        for line in lines:
            c.drawString(70, y, line)
            y -= 13
        y -= 10
    c.save()
    return Response(
        out.getvalue(),
        media_type="application/pdf",
        headers={"Content-Disposition": f'attachment; filename="report-{item}.pdf"'},
    )


@app.get("/api/admin/audit")
def audit_page(offset: int = 0, d=Depends(current)):
    require(d.admin)
    require(offset >= 0)
    return d.q("""SELECT a.audit_id,a.occurred_at,u.full_name AS actor,a.performed_by_user_id AS user_id,
        a.action_verb,a.target_entity_type,a.target_entity_id FROM AUDIT_LOG_ENTRY a
        LEFT JOIN USER u ON u.user_id=a.performed_by_user_id ORDER BY a.audit_id DESC LIMIT 51 OFFSET %s""",offset)


@app.get("/api/admin/access")
def directory(d=Depends(current)):
    require(d.admin)
    return dict(
        sessions=d.q("""SELECT session_id id,user_id,ip_address,issued_at,expires_at FROM USER_SESSION
            WHERE revoked_at IS NULL AND issued_at<=NOW(3) AND (expires_at IS NULL OR expires_at>NOW(3))
            ORDER BY session_id DESC"""),
        buildings=d.q("""SELECT b.target_id id,n.name,b.city,b.street_address,
            b.time_zone,o.org_name,IF(c.target_id IS NULL,'Residential','Commercial') kind
            FROM BUILDING b JOIN MONITORED_ENTITY n USING(target_id)
            LEFT JOIN BUILDING_ORGANIZATION bo USING(target_id)
            LEFT JOIN ORGANIZATION o ON o.org_id=bo.org_id
            LEFT JOIN COMMERCIAL_BUILDING c ON c.target_id=b.target_id ORDER BY b.target_id"""),
        users=d.q("SELECT user_id id,full_name name,email,account_status status FROM USER ORDER BY full_name"),
        roles=d.q("SELECT role_id id,role_name name FROM ROLE ORDER BY role_id"),
        grants=d.q("""SELECT r.*, (u.account_status='active' AND
            (o.org_id IS NULL OR EXISTS(SELECT 1 FROM USER_ORG_MEMBERSHIP m
            WHERE m.org_id=o.org_id AND m.user_id=r.user_id AND m.joined_at<=NOW(3)))) effective
            FROM USER_BUILDING_ROLE r JOIN USER u USING(user_id)
            LEFT JOIN BUILDING_ORGANIZATION o ON o.target_id=r.building_id
            WHERE r.assigned_at<=NOW(3) AND (r.expires_at IS NULL OR r.expires_at>NOW(3))
            ORDER BY building_id,user_id,role_id,assigned_at""")
    )


@app.post("/api/admin/access/{operation}")
def change_access(operation:str,p:dict,d=Depends(current)):
    require(d.admin)
    require(operation in ('assign','edit','revoke'),'Unknown operation',404)
    b,u=int(p['building_id']),int(p['user_id'])
    d.one("SELECT target_id FROM BUILDING WHERE target_id=%s FOR UPDATE",b)
    d.one("SELECT user_id FROM USER WHERE user_id=%s FOR UPDATE",u)
    now=d.val("SELECT NOW(3)")
    previous=None
    if operation!='assign':
        prev=int(p['old_role'])
        stamp=datetime.fromisoformat(p['assigned_at'])
        previous=d.one("""SELECT * FROM USER_BUILDING_ROLE WHERE building_id=%s AND user_id=%s
        AND role_id=%s AND assigned_at=%s AND assigned_at<=NOW(3)
        AND (expires_at IS NULL OR expires_at>NOW(3)) FOR UPDATE""",b,u,prev,stamp)
        require(stamp<now,'Please retry in a moment',409)
        d.q("""UPDATE USER_BUILDING_ROLE SET expires_at=%s WHERE building_id=%s
        AND user_id=%s AND role_id=%s AND assigned_at=%s""",now,b,u,prev,stamp)
    role=expiry=None
    if operation!='revoke':
        role=int(p['role_id'])
        d.one("SELECT role_id FROM ROLE WHERE role_id=%s",role)
        if p.get('expires'):
            expiry=datetime.fromisoformat(p['expires'])
            require(expiry.tzinfo is None and expiry>now,'Expiry must be in the future (UTC)',422)
        require(not d.q("""SELECT role_id FROM USER_BUILDING_ROLE WHERE building_id=%s AND user_id=%s
        AND role_id=%s AND (expires_at IS NULL OR expires_at>%s) AND (%s IS NULL OR assigned_at<%s)
        FOR UPDATE""",b,u,role,now,expiry,expiry),'That role already exists for this period.',409)
        org=d.q("SELECT org_id FROM BUILDING_ORGANIZATION WHERE target_id=%s FOR SHARE",b)
        if org:
            oid=org[0]['org_id']
            if not d.q("SELECT 1 FROM USER_ORG_MEMBERSHIP WHERE org_id=%s AND user_id=%s AND joined_at<=NOW(3) FOR UPDATE",oid,u):
                d.q("INSERT INTO USER_ORG_MEMBERSHIP VALUES(%s,%s,%s,%s,'Member')",u,oid,role,now)
        d.q("INSERT INTO USER_BUILDING_ROLE VALUES(%s,%s,%s,%s,%s)",u,b,role,now,expiry)
    d.audit(operation,'BUILDING_ACCESS',b,dict(user_id=u,previous=previous,role_id=role,expires_at=expiry))
    return {'ok':True}
