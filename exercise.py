from check import *
from datetime import datetime

login()
k = act(
    "site",
    name="Lake",
    address="House",
    city="Cairo",
    country="EG",
    postal="11111",
    latitude=30,
    longitude=31,
    timezone="Africa/Cairo",
    area=150,
    year=2020,
    type="Residential",
    category="Villa",
    occupants=4,
    room="Hall",
)
s = next(x["target_id"] for x in data()["spaces"] if x["building_id"] == k)
dev = act("device", name="Pump", space_id=s, model_id=7)
aid = act(
    "rule",
    device_id=dev,
    name="Test",
    schedule="* * * * *",
    priority=1,
    logic="AND",
    cooldown=30,
    command="off",
    delay=0,
)
act("toggle", id=aid)
act("toggle", id=aid)
cmd = act("command", id=dev, command="on")
alert = act("fault", id=dev, code="Test", severity="critical")
act("acknowledge", id=alert)
assert any(
    a["id"] == alert and a["status"] == "open" and a["severity"] == "critical"
    for a in data()["alerts"]
)
act("resolve", id=alert)
act(
    "goal",
    building_id=k,
    name="Saving",
    metric="import_kwh",
    target=300,
    start="2026-01-01",
    end="2026-12-31",
)
act(
    "dashboard",
    building_id=k,
    name="Review",
    shared=0,
    title="Usage",
    chart="bar",
    report="grid",
    refresh=60,
)
act(
    "schedule",
    building_id=1,
    name="Month",
    report="monthly",
    cron="* * * * *",
    format="csv",
    grain="month",
    limit=5,
    filters={"start": "2025-01-01", "end": "2025-12-31"},
)
act(
    "reading",
    id=dev,
    watts=100,
    energy=0.5,
    voltage=220,
    amps=0.5,
    factor=0.9,
    status="on",
)
print(k, dev, cmd, aid, alert)
login("shems_readonly", "Viewer-Local-26!")
assert (
    not data()["bills"]
    and client.post("/api/action/command", json=dict(id=dev, command="on")).status_code
    == 403
)
login("shems_tech", "Repair-Local-26!")
assert len(data()["sites"]) == 5 and not data()["bills"]
login("platform", "Admin-Local-26!")
assert len(act("catalog")) == 102
act(
    "batch",
    rows=[
        dict(
            table="MANUFACTURER",
            values=dict(manufacturer_name="New Co", country_of_origin="EG"),
        ),
        dict(
            table="EQUIPMENT_MODEL",
            values=dict(
                manufacturer_id="@1",
                model_number="New123",
                spec_sheet_url="https://example.org/model",
            ),
        ),
    ],
)
print("PASS")
