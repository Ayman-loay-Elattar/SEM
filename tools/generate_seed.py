"""Regenerate SQL and expected counts using Python 3.12 and pinned Faker."""

from pathlib import Path
from datetime import date, datetime, timedelta
from decimal import Decimal, ROUND_HALF_UP
from hashlib import sha256
import re, random, json
from faker import Faker

root = Path(__file__).resolve().parents[1]
rng = random.Random(2025)
fake = Faker("en_US")
fake.seed_instance(2025)
schema = (root / "sql/01_schema.sql").read_text()
columns = {
    t: re.findall(r"^  `(\w+)` ", body, re.M)
    for t, body in re.findall(r"CREATE TABLE `(\w+)` \((.*?)\) ENGINE", schema, re.S)
}
rows = {t: [] for t in columns}


def add(t, *row):
    assert len(row) == len(columns[t]), (t, row)
    rows[t].append(row)


def digest(text):
    return sha256(text.encode()).hexdigest()


def money(value):
    return Decimal(str(value)).quantize(Decimal(".01"), rounding=ROUND_HALF_UP)


def asset(key, name, model):
    add("MONITORED_ENTITY", key, name)
    add("HARDWARE_ASSET", key, f"SN-24-{key:06}", "2024-09-01", "online", model)


cities = [
    ("Arlington", "22201", 38.89, -77.09),
    ("Richmond", "23220", 37.55, -77.46),
    ("Norfolk", "23510", 36.85, -76.29),
    ("Alexandria", "22314", 38.81, -77.05),
    ("Reston", "20190", 38.95, -77.34),
    ("Fairfax", "22030", 38.85, -77.31),
    ("Roanoke", "24011", 37.27, -79.94),
    ("Charlottesville", "22902", 38.03, -78.48),
]
setup = "2024-09-02"
start = date(2025, 1, 1)
end = date(2025, 12, 31)
for i, role in enumerate(["Manager", "Technician", "Viewer"], 1):
    add(
        "ROLE",
        i,
        role,
        ["Manage site", "Repair equipment", "Review trends"][i - 1],
        int(i == 3),
    )
    add(
        "PERMISSION",
        i,
        ["sites.manage", "tickets.update", "energy.read"][i - 1],
        ["sites", "tickets", "energy"][i - 1],
        ["manage", "update", "read"][i - 1],
    )
    for j in range(i, 4):
        add("ROLE_PERMISSION", i, j)
add("ESCALATION_POLICY", 1, "On-call dispatch", 30)
add("ESCALATION_STEP", 1, 1, 5, "email", 2)
add("ESCALATION_STEP", 1, 2, 20, "email", 1)
add("TAX_OR_FEE_RULE", 1, "Demo energy tax", "percentage", 0.05, "VA")
for i in range(1, 11):
    add(
        "ORGANIZATION",
        i,
        fake.company(),
        f"90-{i:07}",
        "Property management",
        f"accounts{i}@example.org",
        None,
    )
for i, region in enumerate(["Northern", "Central", "Coastal"], 1):
    add(
        "UTILITY_PROVIDER",
        i,
        region + " Grid Cooperative",
        "VA",
        "+1703555010" + str(i),
        None,
    )
    add("DEMAND_RESPONSE_PROGRAM", i, region + " Summer Flex", 0.22, 12, 60, i)
    for m in range(6, 10):
        event = datetime(2025, m, 15, 17)
        add(
            "DEMAND_RESPONSE_EVENT",
            i * 10 + m,
            event,
            event + timedelta(hours=2),
            15,
            "completed",
            i,
        )
    add("TARIFF_PLAN", i, region + " Saver", "tiered", "USD", 12, setup, None, i)
    add("TARIFF_TIER", i, 1, 600, 0.1235)
    add("TARIFF_TIER", i, 2, None, 0.1595)
    add(
        "TARIFF_PLAN", i + 3, region + " Flex", "time_of_use", "USD", 12, setup, None, i
    )
    for code, a, b, rate in [
        ("day", 8, 20, 0.18),
        ("evening", 20, 24, 0.09),
        ("night", 0, 8, 0.09),
    ]:
        add(
            "TIME_OF_USE_WINDOW",
            i + 3,
            code,
            "annual",
            "all",
            f"{a:02}:00:00",
            f"{b:02}:00:00",
            rate,
            0,
        )
for i, name in enumerate(
    ["Blue Ridge Controls", "Piedmont Systems", "Harbor Electric", "Summit Energy"], 1
):
    add("MANUFACTURER", i, name, f"help{i}@example.org", None, "US")
models = [
    "Panel",
    "Gateway",
    "Meter",
    "Sensor",
    "Inverter",
    "Battery",
    "Heat pump",
    "EV charger",
    "Dishwasher",
    "Washer",
    "Dryer",
    "Dehumidifier",
]
watts = [3500, 7200, 1500, 800, 2900, 500]
for i, name in enumerate(models, 1):
    add(
        "EQUIPMENT_MODEL",
        i,
        f"{name[:3].upper()}-{i}00",
        f"https://example.org/specs/{i}",
        1 + i % 4,
    )
    add(
        "FIRMWARE_RELEASE",
        i,
        "2.1",
        "2024-12-05",
        digest(name),
        "Telemetry stability improvements",
        0,
    )
    if i >= 7:
        add("SMART_DEVICE_MODEL", i, watts[i - 7], 2, "WiFi")
        for cmd in ["on", "off"]:
            add("SMART_DEVICE_MODEL_COMMAND", i, cmd)
names = {}
for u in range(1, 101):
    names[u] = fake.unique.name()
    email = (
        re.sub("[^a-z]+", ".", names[u].lower()).strip(".") + str(u) + "@example.org"
    )
    add(
        "USER",
        u,
        names[u],
        email,
        {1: 'cfdf9fcb9f435ee82d5bcb9f7eb2ca94$129906acd59ea46f8db544c2527fb2de26eb22f1ce18671b4fb2a6f905912bd93592d0bcc0f242a0ab1c218b8f3eb831d155310e3b1f5d4c2698ccfa5c6b00d6', 51: '09a96075ee717f48d6f3663f8d1a2238$652136c93549361151ec992e133cbb9fae99157c834beb584f55a51e48077daadd6747e12a6aa3176e2117b1fb011d1ca587bbff1c2b9443c816629f08850e9e', 61: 'f848ae339654141db36e7c8c7f0108a5$24a58914881c5d5649b63bcff33d7faca718ab4f9c6976c156ad153d7133818e66537678767608d563a3308bb884faf780577d0b52fb9be4f6127e7adeddfa4c', 98: '6866c841aef7083692afaf8aa4fc1261$399b30ec83b916d52d2e9241849345d5c40147fcbd9ed0254192c8502aa282b220932220767e8ea5cf01b7867f90904adb55dda052d0bd93490cc0039a2705bc'}.get(u,digest(f"demo-only-{u}")),
        "active" if u < 99 else "pending",
        "en" if u % 8 else None,
        "2024-08-01",
    )
    add("USER_PHONE", u, f"+1{[703,571,804,757][u%4]}55501{u%100:02}")
    add("NOTIFICATION_CHANNEL", u, 1, "email", email, int(u < 99), "22:00", "07:00")
    if u >= 99:
        continue
    add(
        "USER_ORG_MEMBERSHIP",
        u,
        1 + (u - 1) % 10,
        1 if u <= 50 else (2 if u <= 60 else 3),
        setup,
        "Site manager" if u <= 50 else ("Technician" if u <= 60 else "Analyst"),
    )
    for n in range(rng.randint(4, 15)):
        ts = datetime(2025, 1, 1) + timedelta(
            days=n * 24 + rng.randrange(24), hours=rng.randrange(8, 18)
        )
        sid = u * 100 + n
        add(
            "USER_SESSION",
            sid,
            digest(f"session-{sid}"),
            f"192.0.2.{u}",
            fake.user_agent(),
            ts,
            ts + timedelta(hours=8),
            ts + timedelta(hours=1) if n == 0 else None,
            u,
        )
        add("AUDIT_LOG_ENTRY", sid, "login", "USER", u, ts, '{"method":"password"}', u)

for i in range(1, 51):
    city, postal, lat, lon = cities[(i - 1) % 8]
    provider = [1, 2, 3, 1, 1, 1, 2, 2][(i - 1) % 8]
    tariff = provider + (3 if i % 3 == 0 else 0)
    commercial = i % 5 == 0
    org = 1 + (i - 1) % 10
    tech = 50 + org
    area = rng.randrange(310, 580) if commercial else rng.randrange(95, 240)
    space, panel, hub, meter, sensor, inv, bat = [k * 100 + i for k in range(1, 8)]
    add("MONITORED_ENTITY", i, city + f" Site {i}")
    add(
        "BUILDING",
        i,
        fake.street_address(),
        city,
        postal,
        "US",
        round(lat + rng.uniform(-0.01, 0.01), 4),
        round(lon + rng.uniform(-0.01, 0.01), 4),
        "America/New_York",
        area,
        rng.randint(1965, 2022),
    )
    add("BUILDING_ORGANIZATION", i, org)
    if commercial:
        add("COMMERCIAL_BUILDING", i, "Office", "08:00", "18:00", 85)
    else:
        add("RESIDENTIAL_BUILDING", i, "Townhouse", rng.randint(1, 6))
    add("USER_BUILDING_ROLE", i, i, 1, setup, None)
    add("USER_BUILDING_ROLE", tech, i, 2, setup, None)
    add("USER_BUILDING_ROLE", 60 + org, i, 3, setup, None)
    add("FLOOR", i, 1, "Ground", area)
    add("MONITORED_ENTITY", space, "Utility room " + str(i))
    add("SPACE", space, "U01", "Utility", 18, 3, 22, i, 1)
    for model, key in enumerate([panel, hub, meter, sensor, inv, bat], 1):
        asset(key, models[model - 1] + f" {i}", model)
    add("ELECTRICAL_PANEL", panel, 200, 240, "split", "Utility room", i)
    add("GATEWAY_HUB", hub, f"02:00:00:0A:01:{i:02X}", f"10.0.{i}.2", end, space)
    add("UTILITY_METER", meter, "smart", "bidirectional", "kWh", 1, panel)
    add(
        "CALIBRATION_RECORD",
        meter,
        "2024-09-01",
        f"CAL-{i}",
        round(rng.uniform(-0.5, 0.5), 3),
        names[tech],
        "2026-09-01",
    )
    add("ENVIRONMENTAL_SENSOR", sensor, setup, space)
    add("ENVIRONMENTAL_SENSOR_METRIC", sensor, "temperature_c")
    add("ENVIRONMENTAL_SENSOR_METRIC", sensor, "humidity_pct")
    add("INVERTER", inv, 6, 97.5, panel)
    add("BATTERY_STORAGE", bat, 13.5, 5, 5, 15, inv)
    add("SOLAR_ARRAY", i, "Roof " + str(i), 6, 15, 30, 180, setup, inv)
    add(
        "UTILITY_ACCOUNT",
        i,
        f"VA-{i:07}",
        names[i],
        "commercial" if commercial else "residential",
        setup,
        None,
        "active",
        i,
    )
    add("UTILITY_METER_UTILITY_ACCOUNT", meter, i)
    add("TARIFF_SUBSCRIPTION", i, setup, None, tariff)
    add("DR_ENROLLMENT", i, provider, setup, 1.5, 1)
    add(
        "ENERGY_GOAL",
        i,
        "Annual grid budget",
        "import_kwh",
        16000 if commercial else 9500,
        start,
        end,
        i,
    )
    add("DASHBOARD", i, city + " energy", i % 2, setup, i)
    add("DASHBOARD_BUILDING", i, i)
    add(
        "DASHBOARD_WIDGET",
        i,
        1,
        "Monthly load",
        "bar",
        f"SELECT * FROM v_hourly_building_device_energy WHERE building_id={i}",
        900,
        None,
    )
    add(
        "SAVED_REPORT_DEFINITION",
        i,
        "Usage summary",
        "energy",
        "{}",
        "month",
        5,
        setup,
        i,
    )
    add("REPORT_BUILDING_SCOPE", i, i)
    add("REPORT_SCHEDULE", i, "0 8 1 * *", "csv", 1, "2025-12-01", i)
    add("REPORT_SCHEDULE_RECIPIENT", i, i, setup)
    add("DEVICE_GROUP", i, city + " flexible loads " + str(i), "flexible", setup)
    add("SCENE", i, "Away " + str(i), None, "Stop flexible loads")
    add("AUTOMATION_RULE", i, "Idle cutoff " + str(i), None, 1, 1, "AND", 600, setup, i)
    add("RULE_TRIGGER", i, 1, "schedule", "0 21 * * *", None)
    add("RULE_CONDITION", i, 1, "temperature", "<", 22, "C", sensor)
    add("RULE_ACTION", i, 1, "off", "{}", 0)
    add("SCHEDULE_OVERRIDE", i, "Holiday", "2025-12-24", "2025-12-27", "suspend", i)
    add("OVERRIDE_SUSPENDED_RULE", i, i)
    add(
        "THRESHOLD_POLICY",
        i,
        "High temperature",
        "temperature_c",
        28,
        None,
        10,
        "warning",
        1,
        sensor,
    )
    add("THRESHOLD_POLICY_ESCALATION_POLICY", i, 1)
    add(
        "WARRANTY",
        i,
        "Summit Care",
        f"POL-{i}",
        setup,
        "2027-09-01",
        "Parts and labor",
        hub,
    )
    add(
        "FIRMWARE_UPDATE_JOB",
        i,
        "2025-02-01",
        "2025-02-01 02:00",
        "2025-02-01 02:05",
        "completed",
        None,
        "2.1",
        hub,
    )
    # Ten larger installations have six devices, others have two or three.
    for j in range(6 if i % 5 == 0 else 2 + i % 2):
        device = i * 10 + j + 1000
        circuit = device + 1000
        add("MONITORED_ENTITY", circuit, f"Branch {i}-{j+1}")
        add("CIRCUIT", circuit, j + 1, 40 if j == 1 else 20, "dedicated", 0, panel)
        asset(device, models[6 + j] + f" {i}", 7 + j)
        add("SMART_DEVICE", device, 1, space)
        if device % 3:
            add(
                "WARRANTY",
                device,
                "Summit Care",
                f"POL-{device}",
                setup,
                "2025-06-30" if device % 3 == 1 else "2030-09-01",
                "Parts and labor",
                device,
            )
        add("SMART_DEVICE_CIRCUIT", device, circuit)
        add("SMART_DEVICE_GATEWAY_HUB", device, hub)
        add("DEVICE_GROUP_MEMBER", i, device, setup)
        add("SCENE_DEVICE_SETTING", i, device, "off", None)
        if j == 0:
            add("HVAC_DEVICE", device, 24000, 16, 30)
            add("RULE_ACTION_DEVICE", i, 1, device)
        elif j == 1:
            add("EV_CHARGER", device, "J1772", 7.2, 0)
        else:
            add("SMART_APPLIANCE", device, j, 0, 90)
        for day in sorted(
            rng.sample(range(365), min(90, int(6 * rng.paretovariate(1.65))))
        ):
            ts = datetime(2025, 1, 1) + timedelta(
                days=day, hours=rng.choice([7, 12, 17, 18, 19, 21])
            )
            power = 2 if rng.random() < 0.3 else rng.randint(watts[j] // 3, watts[j])
            add(
                "DEVICE_READING",
                device,
                ts,
                power,
                power / 1000,
                240,
                round(power / 240 / 0.96, 4),
                0.96,
                "standby" if power == 2 else "on",
            )
    base = 1000 + i * 10
    for m in range(1, 13):
        # Include an hourly observation in every site-month in addition to irregular samples.
        add("DEVICE_READING", base, datetime(2025, m, 1, 6), 1200, 1.2, 240, 5, 1, "on")
        first = date(2025, m, 1)
        after = date(2025 + m // 12, m % 12 + 1, 1)
        ts = datetime(2025, m, 15, 12)
        ident = i * 100 + m
        temp = round(rng.uniform(28.1, 33) if m in (7, 8) else rng.uniform(17, 26), 2)
        add("SENSOR_SAMPLE", sensor, ts, 99 - 3 * m)
        add("SENSOR_READING", sensor, ts, "temperature_c", temp)
        add("SENSOR_READING", sensor, ts, "humidity_pct", 35 + (i + m) % 28)
        add(
            "GENERATION_READING",
            inv,
            ts,
            [360, 405, 530, 630, 720, 770, 790, 680, 590, 490, 370, 325][m - 1]
            + (i * 7) % 82,
            round(rng.uniform(0.4, 5.7), 3),
            round(rng.uniform(-2, 2), 2),
            rng.randrange(20, 95),
            round(temp + 5, 2),
        )
        charge = ts + timedelta(hours=8)
        add(
            "EV_CHARGING_SESSION",
            ident,
            charge,
            charge + timedelta(hours=4),
            90,
            round(rng.uniform(10, 28), 2),
            base + 1,
        )
        source = (
            "DR" if 6 <= m <= 9 and (i + m) % 7 else ["MANUAL", "RULE", "SCENE"][m % 3]
        )
        issued = ts + timedelta(hours=5 if source == "DR" else 9)
        add(
            "CONTROL_COMMAND",
            ident,
            "off",
            "{}",
            issued,
            issued + timedelta(seconds=2),
            "executed",
            base,
        )
        if source == "DR":
            event_id = provider * 10 + m
            add(
                "DR_EVENT_PARTICIPATION",
                i,
                event_id,
                "accepted",
                round(rng.uniform(0.8, 2.2), 2),
            )
            add("DR_COMMAND", ident, event_id)
        else:
            add(source + "_COMMAND", ident, i)
        if m in (3, 7, 8, 11):
            fault = m in (3, 11)
            closed = not (m == 11 and i % 4 == 0)
            resolved = ts + timedelta(hours=4 if fault else 1) if closed else None
            add(
                "ALERT",
                ident,
                "HUB_TIMEOUT" if fault else "HIGH_TEMP",
                "critical" if fault else "warning",
                ts,
                resolved,
            )
            add(
                "ALERT_DELIVERY_LOG",
                ident,
                1,
                ts + timedelta(seconds=8),
                "delivered",
                None,
                i,
                1,
            )
            add(
                "ALERT_ACKNOWLEDGMENT",
                ident,
                "acknowledge",
                None,
                ts + timedelta(minutes=6),
                None,
                ident,
                i,
            )
            if fault:
                add("FAULT_ALERT", ident, "NET-04", '{"missed":4}', hub)
                add(
                    "MAINTENANCE_TICKET",
                    ident,
                    f"MT-{ident}",
                    "Gateway heartbeat lost",
                    "high",
                    "closed" if closed else "open",
                    ts,
                    resolved,
                    hub,
                )
                add("MAINTENANCE_TICKET_ALERT", ident, ident)
                add("MAINTENANCE_TICKET_USER", ident, tech)
                add(
                    "MAINTENANCE_LOG",
                    ident,
                    1,
                    "Replaced patch cable" if closed else "Started network diagnostics",
                    ts + timedelta(hours=1),
                    30,
                    8 if closed else None,
                    tech,
                )
            else:
                add("THRESHOLD_ALERT", ident, temp, 28, i)
        # Monthly register deltas by rate band. Tiered plans use combined imports.
        usage = (
            rng.randint(380, 890)
            + (450 if commercial else 0)
            + (180 if m in (1, 2, 7, 8) else 0)
        )
        day = int(usage * rng.uniform(0.44, 0.68))
        for hour, kwh in [(6, usage - day), (14, day)]:
            add(
                "METER_READING",
                meter,
                datetime(2025, m, (after - timedelta(days=1)).day, hour),
                kwh,
                rng.randrange(5, 80) if hour == 14 else 0,
                round(rng.uniform(4, 12), 2),
                "monthly_day" if hour == 14 else "monthly_offpeak",
            )
        add(
            "MONTHLY_BILL",
            ident,
            first,
            after - timedelta(days=1),
            after,
            after + timedelta(days=21),
            i,
        )
        lines = [("Service", 1, "12.00")]
        if tariff > 3:
            lines.extend([("Day", day, "0.18"), ("Off-peak", usage - day, "0.09")])
        else:
            lines.append(("Tier 1", min(600, usage), "0.1235"))
            if usage > 600:
                lines.append(("Tier 2", usage - 600, "0.1595"))
        subtotal = Decimal(0)
        for n, (label, qty, rate) in enumerate(lines, 1):
            add(
                "BILL_LINE_ITEM",
                ident,
                n,
                "fixed" if n == 1 else "energy",
                label,
                qty,
                Decimal(rate),
            )
            subtotal += money(qty * Decimal(rate))
        tax = money(subtotal * Decimal(".05"))
        add("BILL_TAX_APPLICATION", ident, 1, 0.05, tax)
        due = subtotal + tax
        state = (
            rng.choices(["completed", "partial", "failed", "unpaid"], [88, 6, 3, 3])[0]
            if m < 12
            else rng.choice(["pending", "unpaid", "partial", "completed"])
        )
        if state != "unpaid":
            amount = money(due / 2) if state == "partial" else due
            status = "completed" if state == "partial" else state
            add(
                "PAYMENT",
                ident,
                after + timedelta(days=rng.randint(1, 14)),
                amount,
                rng.choice(["card", "ACH", "ACH"]),
                f"TXN-25-{ident}",
                status,
            )
            if status == "completed":
                add("PAYMENT_BILL_ALLOCATION", ident, ident, amount)


# Synthetic audit history. IDs after the login series are allocated in order.
for table, key, when, verb in [
    ("AUTOMATION_RULE", 0, 7, "create"),
    ("PAYMENT", 0, 1, "payment"),
    ("MAINTENANCE_TICKET", 0, 5, "open"),
    ("CONTROL_COMMAND", 0, 3, "issue"),
]:
    for row in rows[table]:
        add(
            "AUDIT_LOG_ENTRY",
            10000 + len(rows["AUDIT_LOG_ENTRY"]),
            verb,
            table,
            row[key],
            row[when],
            json.dumps({"source": "history"}),
            row[-1] if table == "AUTOMATION_RULE" else None,
        )


def literal(v):
    if v is None:
        return "NULL"
    if isinstance(v, (int, float, Decimal)):
        return str(v)
    return "'" + str(v).replace("'", "''") + "'"


with (root / "sql/02_seed.sql").open("w", encoding="utf8", newline="\n") as out:
    print(
        "USE smart_home_energy_management;\nSET NAMES utf8mb4;\nSTART TRANSACTION;",
        file=out,
    )
    for t, data in rows.items():
        assert data, t
        fields = ", ".join(f"`{c}`" for c in columns[t])
        for n in range(0, len(data), 200):
            print(f"INSERT INTO `{t}` ({fields}) VALUES", file=out)
            print(
                ",\n".join(
                    "(" + ",".join(map(literal, row)) + ")" for row in data[n : n + 200]
                )
                + ";",
                file=out,
            )
    print("COMMIT;", file=out)
(root / "docs/expected_row_counts.json").write_bytes(
    (json.dumps({t: len(r) for t, r in rows.items()}, indent=2) + "\n").encode()
)
