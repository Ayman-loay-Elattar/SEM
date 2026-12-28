import os, json, hashlib, secrets, hmac, re
from contextlib import contextmanager
from datetime import datetime, date, timedelta
from zoneinfo import ZoneInfo
from pathlib import Path
import pymysql
from fastapi import HTTPException

ROOT = Path(__file__).resolve().parent
DB = "smart_home_energy_management"


def require(ok, msg="Permission denied", code=403):
    if not ok:
        raise HTTPException(code, msg)


def password(s, salt=None):
    salt = salt or secrets.token_hex(16)
    return (
        salt
        + "$"
        + hashlib.scrypt(
            s.encode(), salt=salt.encode(), n=32768, r=8, p=2, maxmem=67108864
        ).hex()
    )


def digest(t):
    return hashlib.sha256(t.encode()).hexdigest()


@contextmanager
def transaction():
    conn = pymysql.connect(
        host=os.getenv("DB_HOST", "127.0.0.1"),
        port=int(os.getenv("DB_PORT", "3306")),
        user="shems_web",
        password=os.getenv("DB_PASSWORD", "Classroom_Web_2026!"),
        database=DB,
        charset="utf8mb4",
        cursorclass=pymysql.cursors.DictCursor,
        connect_timeout=5,
    )
    try:
        db = Session(conn.cursor())
        db.q("SET time_zone='+00:00'")
        yield db
        conn.commit()
    except:
        conn.rollback()
        raise
    finally:
        conn.close()


class Session:
    def __init__(self, c):
        self.c = c
        self.uid = None
        self.admin = False

    def q(self, sql, *args):
        self.c.execute(sql, args or None)
        return list(self.c.fetchall())

    def one(self, *args):
        rows = self.q(*args)
        require(rows, "Record unavailable", 404)
        return rows[0]

    def val(self, *args):
        return next(iter(self.one(*args).values()))

    def add(self, table, **fields):
        self.q(
            f"INSERT INTO `{table}` ("
            + ",".join(f"`{x}`" for x in fields)
            + ") VALUES ("
            + ",".join(["%s"] * len(fields))
            + ")",
            *fields.values(),
        )
        return self.c.lastrowid

    def actor(self, uid):
        self.uid = uid
        self.q("SET @actor=%s", uid)
        self.admin = uid == int(os.getenv("PLATFORM_USER_ID", "98"))
        self.grants = {}
        for r in self.q("SELECT * FROM v_my_permissions"):
            self.grants.setdefault(r["building_id"], set()).add(r["permission_code"])

    def allowed(self, permission="energy.read"):
        return [k for k, v in self.grants.items() if permission in v]

    def check(self, site, perm="sites.manage"):
        require(int(site) in self.allowed(perm))

    def audit(self, verb, kind, key, payload):
        self.add(
            "AUDIT_LOG_ENTRY",
            action_verb=verb,
            target_entity_type=kind,
            target_entity_id=key,
            change_payload=json.dumps(payload, default=str),
            performed_by_user_id=self.uid,
        )

    def account(self):
        a = self.one(
            "SELECT user_id id,full_name name,email,preferred_language language FROM USER WHERE user_id=%s",
            self.uid,
        )
        return dict(
            a,
            admin=self.admin,
            role=(
                "manager"
                if self.allowed("sites.manage") or self.admin
                else "technician" if self.allowed("tickets.update") else "viewer"
            ),
            manage=self.allowed("sites.manage"),
            service=self.allowed("tickets.update"),
        )


# Each monitored entity has a single site, including equipment behind panels.
MAP = """SELECT target_id,target_id building_id FROM BUILDING UNION ALL SELECT target_id,building_id FROM SPACE
 UNION ALL SELECT target_id,building_id FROM ELECTRICAL_PANEL
 UNION ALL SELECT c.target_id,p.building_id FROM CIRCUIT c JOIN ELECTRICAL_PANEL p ON p.target_id=c.panel_id
 UNION ALL SELECT m.target_id,p.building_id FROM UTILITY_METER m JOIN ELECTRICAL_PANEL p ON p.target_id=m.panel_id
 UNION ALL SELECT i.target_id,p.building_id FROM INVERTER i JOIN ELECTRICAL_PANEL p ON p.target_id=i.panel_id
 UNION ALL SELECT b.target_id,p.building_id FROM BATTERY_STORAGE b JOIN INVERTER i ON i.target_id=b.inverter_id JOIN ELECTRICAL_PANEL p ON p.target_id=i.panel_id""" + "".join(
    f" UNION ALL SELECT d.target_id,s.building_id FROM {t} d JOIN SPACE s ON s.target_id=d.space_id"
    for t in ["GATEWAY_HUB", "ENVIRONMENTAL_SENSOR", "SMART_DEVICE"]
)


def site(db, target):
    return db.val(f"SELECT building_id FROM ({MAP}) m WHERE target_id=%s", target)


def ids(seq):
    return "(" + ",".join(str(int(i)) for i in seq or [0]) + ")"


def local(db, b):
    return datetime.now(
        ZoneInfo(db.val("SELECT time_zone FROM BUILDING WHERE target_id=%s", b))
    ).replace(tzinfo=None)


def command(db, d, cmd, source, ref, params=None, delay=0):
    row = db.one(
        """SELECT s.building_id FROM SMART_DEVICE d JOIN SPACE s ON s.target_id=d.space_id JOIN HARDWARE_ASSET h ON h.target_id=d.target_id JOIN SMART_DEVICE_MODEL_COMMAND m ON m.model_id=h.model_id WHERE d.target_id=%s AND d.is_controllable AND m.supported_command=%s""",
        d,
        cmd,
    )
    db.check(row["building_id"])
    key = db.add(
        "CONTROL_COMMAND",
        device_id=d,
        command_type=cmd,
        payload=json.dumps({"parameters": params or {}, "delay": int(delay)}),
        execution_status="queued",
    )
    db.q(f"INSERT INTO {source}_COMMAND VALUES(%s,%s)", key, ref)
    return key


def ticket(db, asset, summary, priority, alert=None, user=None):
    k = db.add(
        "MAINTENANCE_TICKET",
        ticket_number=secrets.token_hex(8),
        issue_summary=summary,
        priority=priority,
        ticket_status="open",
        opened_at=datetime.utcnow(),
        asset_id=asset,
    )
    if alert:
        db.q("INSERT INTO MAINTENANCE_TICKET_ALERT VALUES(%s,%s)", k, alert)
    if user:
        db.q("INSERT INTO MAINTENANCE_TICKET_USER VALUES(%s,%s)", k, user)
    return k


def evaluate(d, targets, facts, observed):
    """One incident per configured window per entity/metric. A second target
    can independently breach the same limit, e.g. device and circuit."""
    for target in sorted(set(targets)):
        for row in d.q(
            "SELECT * FROM THRESHOLD_POLICY WHERE target_id=%s AND is_active FOR UPDATE",
            target,
        ):
            value = facts.get(row["metric_type"])
            if value is None:
                continue
            value = float(value)
            upper = row["upper_limit"]
            lower = row["lower_limit"]
            if upper is not None and value > upper:
                limit = upper
            elif lower is not None and value < lower:
                limit = lower
            else:
                continue
            if d.q(
                "SELECT 1 FROM THRESHOLD_ALERT JOIN ALERT USING(alert_id) WHERE policy_id=%s AND triggered_at>%s AND triggered_at<=%s FOR SHARE",
                row["policy_id"],
                observed - timedelta(minutes=row["evaluation_window_min"]),
                observed,
            ):
                continue
            alert = d.add(
                "ALERT",
                alert_code="LIMIT",
                severity=row["severity_level"],
                triggered_at=observed,
            )
            d.q(
                "INSERT INTO THRESHOLD_ALERT VALUES(%s,%s,%s,%s)",
                alert,
                value,
                limit,
                row["policy_id"],
            )
