"""Run immediately after exercise.py on a disposable copy only."""

from check import *
from worker import tick
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timedelta


def reject(op, **kw):
    r = client.post("/api/action/" + op, json=kw)
    assert 400 <= r.status_code < 500, (op, r.text)


login()
act("profile", language="ar", phone="555-9193")
act("channel", type="email", destination="test@example.invalid")
act(
    "space",
    building_id=1,
    floor=2,
    floor_name="Upper",
    floor_area=100,
    name="Panel room",
    code="F02",
    type="Lounge",
    area=20,
    occupants=4,
    temp=19,
)
act("heartbeat", id=301)
act(
    "calibrate",
    id=401,
    date="2026-02-02",
    certificate="TEST-CAL",
    drift=0.1,
    next="2027-02-01",
)
act("generation", id=601, energy=2, kw=2, flow=1, soc=55, temp=24)
act(
    "policy",
    id=501,
    name="Humidity",
    metric="humidity_pct",
    upper=70,
    window=10,
    severity="warning",
    escalation=1,
)


def sample(i):
    act(
        "sensor",
        id=501,
        battery=93,
        time=f"2026-01-01T10:{i:02}:00",
        metrics=[
            dict(metric="temperature_c", value=33),
            dict(metric="humidity_pct", value=88),
        ],
    )


with ThreadPoolExecutor(4) as pool:
    list(pool.map(sample, [0, 11, 22, 33]))
reject("sensor", id=502, battery=4, metrics=[dict(metric="temperature_c", value=40)])
act("meter", id=401, time="2026-02-08T17:00:00Z", imports=700, exports=0, peak=3)
bid = act("bill", id=1, start="2026-02-01", tax=1)[0]["bill_id"]
act(
    "payment",
    id=1,
    amount=10,
    method="ACH",
    receipt="API-test",
    allocations=[dict(bill_id=bid, amount=10)],
)
reject(
    "payment",
    id=1,
    amount=200,
    method="ACH",
    receipt="API-over",
    allocations=[dict(bill_id=bid, amount=200)],
)
with transaction() as d:
    assert (
        float(d.val("SELECT balance_due FROM v_bill_amounts WHERE bill_id=%s", bid))
        == 97.15
    )
    assert (
        d.val(
            "SELECT HOUR(reading_timestamp) FROM METER_READING WHERE meter_id=401 AND YEAR(reading_timestamp)=2026"
        )
        == 12
    )
    d.q(
        "UPDATE TARIFF_SUBSCRIPTION SET effective_to='2026-02-28' WHERE utility_account_id=1"
    )
    d.q("INSERT INTO TARIFF_SUBSCRIPTION VALUES(1,'2026-03-01',NULL,4)")
    d.q(
        "UPDATE TIME_OF_USE_WINDOW SET season_name='spring',day_type='weekday',demand_charge_per_kw=2 WHERE tariff_id=4"
    )
act("meter", id=401, time="2026-03-09T12:00", imports=100, exports=0, peak=4)
bid2 = act("bill", id=1, start="2026-03-01", tax=1)[0]["bill_id"]
with transaction() as d:
    assert (
        float(
            d.val(
                "SELECT line_amount FROM v_bill_lines WHERE charge_category='demand' AND bill_id=%s",
                bid2,
            )
        )
        == 8
    )
    d.q(
        "INSERT INTO FIRMWARE_RELEASE VALUES (7,'demo',CURRENT_DATE,REPEAT('b',64),'test',0)"
    )
reject("firmware", id=301, version="demo", scheduled_at="2025-01-01")
job = act("firmware", id=1010, version="demo", scheduled_at="2025-01-01")
for stmt in [
    "DELETE FROM FIRMWARE_RELEASE WHERE model_id=7 AND version_number='demo'",
    "UPDATE FIRMWARE_RELEASE SET version_number='changed' WHERE model_id=7 AND version_number='demo'",
]:
    try:
        with transaction() as d:
            d.q(stmt)
    except pymysql.MySQLError as e:
        assert e.args[0] == (1142 if stmt.startswith("DELETE") else 1644)
    else:
        raise AssertionError(stmt)
act(
    "charge",
    id=1011,
    start_at="2026-01-01T00:00",
    end_at="2026-01-01T01:00",
    target=80,
    energy=3,
)
act("enroll", building_id=1, program=1, kw=1, opt_in=1)
sc = act("make_scene", building_id=1, name="Night", devices=[1010], command="off")
act("scene", id=sc)
gr = act("make_group", building_id=1, name="New", devices=[1010], type="Flexible")
act("group", id=gr, command="on")
act(
    "override",
    building_id=1,
    rules=[1],
    reason="Away",
    start_at="2025-01-01",
    end_at="2025-01-03",
)
a = act("fault", id=301, code="Fault", severity="warning")
act("snooze", id=a, minutes=10)
t = act("ticket", id=301, summary="Test", priority="high", alert=a, assignee=51)
act("work", id=t, minutes=7, work="Reset", cost=5, close=1)
tick()
with transaction() as d:
    assert (
        d.val("SELECT job_status FROM FIRMWARE_UPDATE_JOB WHERE update_job_id=%s", job)
        == "completed"
    )
    assert d.val(
        "SELECT COUNT(*) FROM AUDIT_LOG_ENTRY WHERE action_verb='report' AND target_entity_id=1"
    )
    assert d.val("SELECT COUNT(*) FROM RULE_COMMAND WHERE rule_id=51")
    assert (
        d.val(
            "SELECT COUNT(*) FROM SENSOR_READING WHERE sensor_id=501 AND YEAR(sampled_at)=2026"
        )
        == 8
    )
    d.q("CALL sp_validate_integrity()")
inbox = client.get("/api/report/inbox").json()
result = next(v for v in inbox if v["action_verb"] == "report")
assert client.get("/api/inbox/%s.pdf" % result["audit_id"]).content.startswith(b"%PDF")
print("PDF snapshot and extended workflow tests passed")
before = client.headers["Authorization"]
assert client.post("/api/auth/logout").is_success
assert client.get("/api/auth/me").status_code == 401
p = dict(
    name="New account",
    email="new@example.invalid",
    password="TestPassword-X",
    phone="555-9999",
)
assert client.post("/api/auth/signup", json=dict(p, role="manager")).status_code == 422
resp = client.post("/api/auth/signup", json=p).json()
uid = resp["account"]["id"]
login(p["email"], p["password"])
assert not data()["sites"]
login()
act("assign", user=uid, building_id=1, role_id=3)
login(p["email"], p["password"])
assert len(data()["sites"]) == 1 and not data()["bills"]
reject("command", id=1010, command="on")
print("Signup, assignment, revocation and read-only checks passed")
# Exercise notification dispatch against a loopback-only fake gateway.
from http.server import BaseHTTPRequestHandler, HTTPServer
import threading

deliveries = []


class Handler(BaseHTTPRequestHandler):
    def do_POST(self):
        deliveries.append(
            json.loads(self.rfile.read(int(self.headers["Content-Length"])))
        )
        self.send_response(204)
        self.end_headers()


login()
with transaction() as d:
    d.q(
        "UPDATE NOTIFICATION_CHANNEL SET quiet_hours_start=NULL,quiet_hours_end=NULL WHERE user_id=1"
    )
alert_id = act("fault", id=301, code="DeliveryTest", severity="warning")
act(
    "policy",
    id=1010,
    metric="power_watts",
    name="Load",
    upper=100,
    window=15,
    severity="warning",
)
for minute in ["00", "05"]:
    act(
        "reading",
        id=1010,
        watts=300,
        energy=0.3,
        voltage=230,
        amps=1.4,
        factor=0.93,
        status="on",
        time="2026-01-01T15:" + minute,
    )
with HTTPServer(("127.0.0.1", 0), Handler) as server:
    os.environ["NOTIFY_URL"] = "http://127.0.0.1:" + str(server.server_port)
    threading.Thread(target=server.serve_forever, daemon=True).start()
    tick()
    server.shutdown()
assert any(x["alert"]["alert_id"] == alert_id for x in deliveries)
with transaction() as d:
    assert d.val("SELECT COUNT(*) FROM ALERT WHERE alert_code='LIMIT'") == 1
    assert d.val(
        "SELECT COUNT(*) FROM ALERT_DELIVERY_LOG WHERE alert_id=%s AND delivery_status='sent'",
        alert_id,
    )
    assert d.val(
        "SELECT COUNT(*) FROM AUDIT_LOG_ENTRY WHERE performed_by_user_id=1 AND action_verb='payment'"
    )
    d.q("CALL sp_validate_integrity()")
print("Delivery adapter, suppression window and audit checks passed")
