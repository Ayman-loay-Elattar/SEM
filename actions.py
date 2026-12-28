from core import *
from croniter import croniter
from reports import report
from zoneinfo import ZoneInfoNotFoundError


# Identifiers for administrative forms come exclusively from the shipped schema.
def catalog():
    s = (ROOT / "sql/01_schema.sql").read_text()
    return {
        n: {
            "fields": [
                x
                for x in re.findall(r"^  `(\w+)`", body, re.M)
                if x not in ["password_hash", "token_hash"]
            ],
            "pk": re.findall(r"`(\w+)`", re.search(r"PRIMARY KEY \((.*?)\)", body)[1]),
        }
        for n, body in re.findall(r"CREATE TABLE `(\w+)` \((.*?)\) ENGINE", s, re.S)
    }


tables = catalog()
for n, body in re.findall(
    r"CREATE TABLE `(\w+)` \((.*?)\) ENGINE",
    (ROOT / "sql/01_schema.sql").read_text(),
    re.S,
):
    tables[n]["required"] = [
        x
        for x, z in re.findall(r"^  `(\w+)` ([^,\n]*(?:,\d+\))?[^\n]*)", body, re.M)
        if "NOT NULL" in z and "DEFAULT" not in z and "AUTO_INCREMENT" not in z
    ]


def admin(d, op, p):
    require(d.admin)
    if op == "catalog":
        return tables
    if op == "browse":
        t = p["table"]
        fields = tables[t]["fields"]
        return d.q(
            "SELECT "
            + ",".join(f"`{f}`" for f in fields)
            + f" FROM `{t}` ORDER BY 1 DESC LIMIT 100 OFFSET %s",
            int(p.get("offset", 0)),
        )
    results = []
    for item in p["rows"]:
        t = item["table"]
        meta = tables[t]
        require(
            t
            not in (
                "AUDIT_LOG_ENTRY",
                "USER_SESSION",
                "PAYMENT_BILL_ALLOCATION",
                "BILL_LINE_ITEM",
                "BILL_TAX_APPLICATION",
                "MONTHLY_BILL",
                "PAYMENT",
                "USER",
            )
        )
        values = item["values"]
        require(values and set(values) <= set(meta["fields"]))
        for k, v in values.items():
            if isinstance(v, str) and re.fullmatch(r"@\d+", v):
                require(
                    0 < int(v[1:]) <= len(results),
                    "References must point to earlier staged records",
                    422,
                )
                values[k] = results[int(v[1:]) - 1]
            elif isinstance(v, (list, dict)):
                values[k] = json.dumps(v)
        if t == "BUILDING" and "time_zone" in values:
            ZoneInfo(values["time_zone"])
        if t == "REPORT_SCHEDULE" and "cron_expression" in values:
            checkcron(values["cron_expression"])
        if t == "RULE_TRIGGER" and "cron_expression" in values:
            checkcron(values["cron_expression"])
        if t == "FIRMWARE_RELEASE" and "checksum_sha256" in values:
            require(
                re.fullmatch("[0-9a-fA-F]{64}", values["checksum_sha256"]),
                "Supply a valid SHA-256 checksum",
                422,
            )
        if item.get("update"):
            keys = meta["pk"]
            sets = [k for k in values if k not in keys]
            require(
                sets and set(keys) <= set(values),
                "Supply the key and changed fields",
                422,
            )
            d.q(
                f"UPDATE `{t}` SET "
                + ",".join(f"`{k}`=%s" for k in sets)
                + " WHERE "
                + " AND ".join(f"`{k}`=%s" for k in keys),
                *[values[k] for k in sets + keys],
            )
            require(d.c.rowcount, "No matching change", 422)
            key = values[keys[0]]
        else:
            key = d.add(t, **values) or values.get(meta["pk"][0])
        d.audit(
            "modify" if item.get("update") else "create",
            t,
            key if str(key).isdigit() else 0,
            values,
        )
        results.append(key)
    d.q("CALL sp_validate_integrity()")
    return results


def entity(d, name):
    return d.add("MONITORED_ENTITY", name=name)


def asset(d, name, model, serial=None):
    k = entity(d, name)
    d.q(
        "INSERT INTO HARDWARE_ASSET VALUES(%s,%s,CURRENT_DATE,'active',%s)",
        k,
        serial or secrets.token_hex(10),
        model,
    )
    return k


def checkcron(s):
    require(
        isinstance(s, str) and len(s.split()) == 5 and croniter.is_valid(s),
        "Use a five-field cron schedule",
        422,
    )


def run(d, op, p):
    uid = d.uid
    g = p.get
    key = g("id")
    b = int(g("building_id", 0))
    q = d.q
    if op in ("payment", "bill", "heartbeat", "sensor"):
        d.c.connection.commit()
    if op in ["catalog", "browse", "batch"]:
        return admin(d, op, p)
    if op == "profile":
        q("UPDATE USER SET preferred_language=%s WHERE user_id=%s", p["language"], uid)
        if g("phone"):
            q("INSERT INTO USER_PHONE VALUES(%s,%s)", uid, p["phone"])
        if g("remove_phone"):
            q(
                "DELETE FROM USER_PHONE WHERE user_id=%s AND phone_number=%s",
                uid,
                p["remove_phone"],
            )
    elif op == "channel":
        q("SELECT user_id FROM USER WHERE user_id=%s FOR UPDATE", uid)
        seq = d.val(
            "SELECT IFNULL(MAX(channel_seq),0)+1 FROM NOTIFICATION_CHANNEL WHERE user_id=%s",
            uid,
        )
        q(
            "INSERT INTO NOTIFICATION_CHANNEL VALUES(%s,%s,%s,%s,0,%s,%s)",
            uid,
            seq,
            p["type"],
            p["destination"],
            g("quiet_start"),
            g("quiet_end"),
        )
    elif op == "account":
        require(d.admin and int(key) != uid)
        q("UPDATE USER SET account_status=%s WHERE user_id=%s", p["status"], key)
        if p["status"] != "active":
            q(
                "UPDATE USER_SESSION SET revoked_at=NOW(3) WHERE user_id=%s AND revoked_at IS NULL AND issued_at<=NOW(3)",
                key,
            )
    elif op == "revoke":
        q(
            "UPDATE USER_SESSION SET revoked_at=NOW(3) WHERE session_id=%s AND (user_id=%s OR %s) AND revoked_at IS NULL",
            key,
            uid,
            d.admin,
        )
    elif op == "site":
        require(d.allowed("sites.manage") or d.admin)
        try:
            ZoneInfo(p["timezone"])
        except ZoneInfoNotFoundError:
            require(False, "Unknown time zone", 422)
        key = entity(d, p["name"])
        q(
            "INSERT INTO BUILDING VALUES(%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)",
            key,
            p["address"],
            p["city"],
            p["postal"],
            p["country"],
            p["latitude"],
            p["longitude"],
            p["timezone"],
            p["area"],
            p["year"],
        )
        if g("org_id"):
            require(
                d.admin
                or q(
                    "SELECT 1 FROM USER_ORG_MEMBERSHIP WHERE user_id=%s AND org_id=%s AND role_id=1",
                    uid,
                    p["org_id"],
                )
            )
            q("INSERT INTO BUILDING_ORGANIZATION VALUES(%s,%s)", key, p["org_id"])
        if p["type"] == "Residential":
            q(
                "INSERT INTO RESIDENTIAL_BUILDING VALUES(%s,%s,%s)",
                key,
                p["category"],
                p["occupants"],
            )
        else:
            require(p["type"] == "Commercial")
            q(
                "INSERT INTO COMMERCIAL_BUILDING VALUES(%s,%s,%s,%s,%s)",
                key,
                p["category"],
                p["opens"],
                p["closes"],
                p["score"],
            )
        q("INSERT INTO USER_BUILDING_ROLE VALUES(%s,%s,1,NOW(3),NULL)", uid, key)
        q("INSERT INTO FLOOR VALUES(%s,1,'Ground',%s)", key, p["area"])
        q(
            "INSERT INTO SPACE VALUES(%s,'G01','General',%s,NULL,NULL,%s,1)",
            entity(d, p["room"]),
            p["area"],
            key,
        )
        panel = asset(d, p["name"] + " panel", 1)
        q(
            "INSERT INTO ELECTRICAL_PANEL VALUES(%s,200,240,'split','Ground',%s)",
            panel,
            key,
        )
        q(
            "INSERT INTO CIRCUIT VALUES(%s,1,20,'General',0,%s)",
            entity(d, p["name"] + " circuit"),
            panel,
        )
    elif op == "device":
        d.check(site(d, p["space_id"]))
        d.one(
            "SELECT model_id FROM SMART_DEVICE_MODEL WHERE model_id=%s", p["model_id"]
        )
        key = asset(d, p["name"], p["model_id"], g("serial"))
        q("INSERT INTO SMART_DEVICE VALUES(%s,1,%s)", key, p["space_id"])
        if g("circuit"):
            q("INSERT INTO SMART_DEVICE_CIRCUIT VALUES(%s,%s)", key, p["circuit"])
        if g("gateway"):
            q("INSERT INTO SMART_DEVICE_GATEWAY_HUB VALUES(%s,%s)", key, p["gateway"])
        if g("type") == "HVAC":
            q(
                "INSERT INTO HVAC_DEVICE VALUES(%s,%s,%s,%s)",
                key,
                p["btu"],
                p["minimum"],
                p["maximum"],
            )
        if g("type") == "Appliance":
            q(
                "INSERT INTO SMART_APPLIANCE VALUES(%s,%s,%s,%s)",
                key,
                p["priority"],
                p["dimming"],
                p["cycle"],
            )
        if g("type") == "EV":
            q(
                "INSERT INTO EV_CHARGER VALUES(%s,%s,%s,%s)",
                key,
                p["connector"],
                p["kw"],
                p["v2g"],
            )
    elif op == "command":
        return command(d, key, p["command"], "MANUAL", uid)
    elif op in ["scene", "group", "dr_command"]:
        if op == "dr_command":
            d.check(b)
            d.one(
                "SELECT 1 FROM DEMAND_RESPONSE_EVENT f JOIN DR_ENROLLMENT e USING(dr_program_id) WHERE f.dr_event_id=%s AND e.building_id=%s AND e.opt_in_status=1",
                key,
                b,
            )
            require(site(d, p["device_id"]) == b)
            return command(d, p["device_id"], p["command"], "DR", key)
        items = (
            q(
                "SELECT device_id,target_state cmd,target_value FROM SCENE_DEVICE_SETTING WHERE scene_id=%s",
                key,
            )
            if op == "scene"
            else q(
                "SELECT device_id,%s cmd,NULL target_value FROM DEVICE_GROUP_MEMBER WHERE group_id=%s",
                p["command"],
                key,
            )
        )
        require(items, "Empty selection", 422)
        return [
            command(
                d,
                x["device_id"],
                x["cmd"],
                "SCENE" if op == "scene" else "MANUAL",
                key if op == "scene" else uid,
                {"value": x["target_value"]},
            )
            for x in items
        ]
    elif op == "rule":
        device = p["device_id"]
        building = site(d, device)
        d.check(building)
        d.one(
            "SELECT 1 FROM HARDWARE_ASSET JOIN SMART_DEVICE_MODEL_COMMAND USING(model_id) WHERE target_id=%s AND supported_command=%s",
            device,
            p["command"],
        )
        if not g("event"):
            checkcron(p["schedule"])
        key = d.add(
            "AUTOMATION_RULE",
            rule_name=p["name"],
            description=g("description"),
            is_enabled=1,
            priority_order=p["priority"],
            logic_operator=p["logic"],
            cooldown_seconds=p["cooldown"],
            created_by_user_id=uid,
        )
        q(
            "INSERT INTO RULE_TRIGGER VALUES(%s,1,%s,%s,%s)",
            key,
            "event" if g("event") else "schedule",
            None if g("event") else p["schedule"],
            g("event"),
        )
        q(
            "INSERT INTO RULE_ACTION VALUES(%s,1,%s,%s,%s)",
            key,
            p["command"],
            json.dumps(g("parameters", {})),
            p["delay"],
        )
        q("INSERT INTO RULE_ACTION_DEVICE VALUES(%s,1,%s)", key, device)
        if g("metric"):
            require(
                p["operator"] in ["<", ">", "==", "<=", ">=", "!=", "="],
                "Invalid operator",
                422,
            )
            require(site(d, p["target_id"]) == building)
            q(
                "INSERT INTO RULE_CONDITION VALUES(%s,1,%s,%s,%s,%s,%s)",
                key,
                p["metric"],
                p["operator"],
                p["threshold"],
                p["unit"],
                p["target_id"],
            )
    elif op == "toggle":
        sites = q(
            f"SELECT DISTINCT m.building_id FROM RULE_ACTION_DEVICE a JOIN ({MAP}) m ON a.device_id=m.target_id WHERE rule_id=%s",
            key,
        )
        require(sites)
        for row in sites:
            d.check(row["building_id"])
        q("UPDATE AUTOMATION_RULE SET is_enabled=1-is_enabled WHERE rule_id=%s", key)
    elif op in ["acknowledge", "snooze", "resolve"]:
        r = d.one(
            "SELECT target_id FROM v_alert_state WHERE alert_id=%s AND resolved_at IS NULL",
            key,
        )
        d.check(site(d, r["target_id"]), "tickets.update")
        q(
            "INSERT INTO ALERT_ACKNOWLEDGMENT(ack_type,comment,snooze_until,alert_id,acknowledged_by_user_id) VALUES(%s,%s,%s,%s,%s)",
            op,
            g("comment"),
            (
                datetime.utcnow() + timedelta(minutes=max(1, int(g("minutes", 30))))
                if op == "snooze"
                else None
            ),
            key,
            uid,
        )
        if op == "resolve":
            q(
                "UPDATE ALERT SET resolved_at=GREATEST(triggered_at,NOW(3)) WHERE alert_id=%s",
                key,
            )
    elif op == "fault":
        d.check(site(d, key))
        alert = d.add("ALERT", alert_code=p["code"], severity=p["severity"])
        q(
            "INSERT INTO FAULT_ALERT VALUES(%s,%s,%s,%s)",
            alert,
            p["code"],
            json.dumps(g("details", {})),
            key,
        )
        if q("SELECT 1 FROM HARDWARE_ASSET WHERE target_id=%s", key):
            ticket(d, key, p["code"], p["severity"], alert)
        return alert
    elif op == "ticket":
        dest = site(d, key)
        d.check(dest, "tickets.update")
        if g("alert"):
            require(
                site(
                    d,
                    d.val(
                        "SELECT target_id FROM v_alert_state WHERE alert_id=%s",
                        p["alert"],
                    ),
                )
                == dest
            )
        if g("assignee"):
            d.one(
                "SELECT 1 FROM USER_BUILDING_ROLE WHERE building_id=%s AND user_id=%s",
                dest,
                p["assignee"],
            )
        return ticket(d, key, p["summary"], p["priority"], g("alert"), g("assignee"))
    elif op == "work":
        asset_id = d.val(
            "SELECT asset_id FROM MAINTENANCE_TICKET WHERE ticket_id=%s AND closed_at IS NULL FOR UPDATE",
            key,
        )
        d.check(site(d, asset_id), "tickets.update")
        seq = d.val(
            "SELECT COALESCE(MAX(log_seq),0)+1 FROM MAINTENANCE_LOG WHERE ticket_id=%s",
            key,
        )
        q(
            "INSERT INTO MAINTENANCE_LOG VALUES(%s,%s,%s,NOW(3),%s,%s,%s)",
            key,
            seq,
            p["work"],
            p["minutes"],
            p["cost"],
            uid,
        )
        if int(g("close", 0)):
            q(
                "UPDATE MAINTENANCE_TICKET SET ticket_status='closed',closed_at=NOW(3) WHERE ticket_id=%s",
                key,
            )
    elif op == "calibrate":
        d.check(site(d, key), "tickets.update")
        q(
            "INSERT INTO CALIBRATION_RECORD VALUES(%s,%s,%s,%s,%s,%s)",
            key,
            p["date"],
            p["certificate"],
            p["drift"],
            d.account()["name"],
            p["next"],
        )
    elif op == "bill":
        return q("CALL sp_issue_bill(%s,%s,%s)", key, p["start"], p["tax"])
    elif op == "payment":
        return q(
            "CALL sp_post_payment(%s,%s,%s,%s,%s)",
            key,
            p["receipt"],
            p["method"],
            p["amount"],
            json.dumps(p["allocations"]),
        )
    elif op == "space":
        d.check(b)
        if not q(
            "SELECT 1 FROM FLOOR WHERE building_id=%s AND floor_number=%s",
            b,
            p["floor"],
        ):
            q(
                "INSERT INTO FLOOR VALUES(%s,%s,%s,%s)",
                b,
                p["floor"],
                p["floor_name"],
                p["floor_area"],
            )
        key = entity(d, p["name"])
        q(
            "INSERT INTO SPACE VALUES(%s,%s,%s,%s,%s,%s,%s,%s)",
            key,
            p["code"],
            p["type"],
            p["area"],
            p["occupants"],
            p["temp"],
            b,
            p["floor"],
        )
    elif op == "enroll":
        d.check(b)
        q(
            "INSERT INTO DR_ENROLLMENT VALUES(%s,%s,NOW(3),%s,%s)",
            b,
            p["program"],
            p["kw"],
            p["opt_in"],
        )
    elif op == "participate":
        d.check(b)
        e = d.one(
            "SELECT e.* FROM DR_ENROLLMENT e JOIN DEMAND_RESPONSE_EVENT f USING(dr_program_id) WHERE building_id=%s AND dr_event_id=%s ORDER BY enrolled_at DESC LIMIT 1",
            b,
            key,
        )
        require(e["opt_in_status"])
        q(
            "INSERT INTO DR_EVENT_PARTICIPATION VALUES(%s,%s,%s,%s)",
            b,
            key,
            p["response"],
            p["actual_kw"],
        )
    elif op == "firmware":
        d.check(site(d, key))
        return d.add(
            "FIRMWARE_UPDATE_JOB",
            asset_id=key,
            scheduled_at=p["scheduled_at"],
            firmware_version_number=p["version"],
            job_status="queued",
        )
    elif op == "charge":
        d.check(site(d, key))
        return d.add(
            "EV_CHARGING_SESSION",
            started_at=p["start_at"],
            ended_at=g("end_at"),
            target_soc_pct=p["target"],
            energy_delivered_kwh=p["energy"],
            charger_id=key,
        )
    elif op in ["make_scene", "make_group", "override"]:
        d.check(b)
        if op == "override":
            k = d.add(
                "SCHEDULE_OVERRIDE",
                reason=p["reason"],
                start_at=p["start_at"],
                end_at=p["end_at"],
                override_mode="suspend",
                building_id=b,
            )
            for rule in p["rules"]:
                require(
                    q(
                        f"SELECT 1 FROM RULE_ACTION_DEVICE x JOIN ({MAP}) m ON x.device_id=m.target_id WHERE m.building_id=%s AND x.rule_id=%s",
                        b,
                        rule,
                    )
                )
                q("INSERT INTO OVERRIDE_SUSPENDED_RULE VALUES(%s,%s)", k, rule)
            return k
        require(p["devices"], "Choose at least one device", 422)
        scene = op == "make_scene"
        k = (
            d.add(
                "SCENE",
                scene_name=p["name"],
                description=g("description"),
                icon_code=g("icon"),
            )
            if scene
            else d.add("DEVICE_GROUP", group_name=p["name"], group_type=p["type"])
        )
        for device in p["devices"]:
            require(site(d, device) == b)
            if scene:
                q(
                    "INSERT INTO SCENE_DEVICE_SETTING VALUES(%s,%s,%s,%s)",
                    k,
                    device,
                    p["command"],
                    g("value"),
                )
            else:
                q("INSERT INTO DEVICE_GROUP_MEMBER VALUES(%s,%s,NOW(3))", k, device)
        return k
    elif op == "assign":
        d.check(b)
        org = q("SELECT org_id FROM BUILDING_ORGANIZATION WHERE target_id=%s", b)
        if org and not q(
            "SELECT 1 FROM USER_ORG_MEMBERSHIP WHERE org_id=%s AND user_id=%s",
            org[0]["org_id"],
            p["user"],
        ):
            q(
                "INSERT INTO USER_ORG_MEMBERSHIP VALUES(%s,%s,%s,NOW(3),%s)",
                p["user"],
                org[0]["org_id"],
                p["role_id"],
                g("job_title", "Member"),
            )
        q(
            "INSERT INTO USER_BUILDING_ROLE VALUES(%s,%s,%s,NOW(3),%s)",
            p["user"],
            b,
            p["role_id"],
            g("expires"),
        )
    elif op == "widget":
        d.one(
            "SELECT 1 FROM DASHBOARD WHERE dashboard_id=%s AND owner_user_id=%s FOR UPDATE",
            key,
            uid,
        )
        n = d.val(
            "SELECT MAX(widget_seq)+1 FROM DASHBOARD_WIDGET WHERE dashboard_id=%s", key
        )
        q(
            "INSERT INTO DASHBOARD_WIDGET VALUES(%s,%s,%s,%s,%s,%s,%s)",
            key,
            n,
            p["title"],
            p["chart"],
            p["report"],
            p["refresh"],
            g("position"),
        )
    elif op == "goal":
        d.check(b)
        q(
            "INSERT INTO ENERGY_GOAL VALUES(NULL,%s,%s,%s,%s,%s,%s)",
            p["name"],
            p["metric"],
            p["target"],
            p["start"],
            p["end"],
            b,
        )
    elif op == "policy":
        require(int(p["window"]) > 0, "Window must be positive", 422)
        d.check(site(d, key))
        k = d.add(
            "THRESHOLD_POLICY",
            policy_name=p["name"],
            metric_type=p["metric"],
            upper_limit=g("upper"),
            lower_limit=g("lower"),
            evaluation_window_min=p["window"],
            severity_level=p["severity"],
            is_active=1,
            target_id=key,
        )
        if g("escalation"):
            q(
                "INSERT INTO THRESHOLD_POLICY_ESCALATION_POLICY VALUES(%s,%s)",
                k,
                p["escalation"],
            )
        return k
    elif op in ["sensor", "heartbeat", "meter", "reading", "generation"]:
        b = site(d, key)
        d.check(b)
        when = g("time") or local(d, b)
        if isinstance(when, str):
            when = datetime.fromisoformat(when)
            if when.tzinfo:
                when = when.astimezone(
                    ZoneInfo(
                        d.val("SELECT time_zone FROM BUILDING WHERE target_id=%s", b)
                    )
                ).replace(tzinfo=None)
        if op == "heartbeat":
            return q("CALL sp_heartbeat(%s)", key)
        if op == "sensor":
            return q(
                "CALL sp_ingest_sample(%s,%s,%s,%s)",
                key,
                when,
                p["battery"],
                json.dumps(p["metrics"]),
            )
        if op == "meter":
            q(
                "INSERT INTO METER_READING VALUES(%s,%s,%s,%s,%s,'gateway')",
                key,
                when,
                p["imports"],
                p["exports"],
                p["peak"],
            )
        if op == "reading":
            q(
                "INSERT INTO DEVICE_READING VALUES(%s,%s,%s,%s,%s,%s,%s,%s)",
                key,
                when,
                p["watts"],
                p["energy"],
                p["voltage"],
                p["amps"],
                p["factor"],
                p["status"],
            )
        if op == "generation":
            q(
                "INSERT INTO GENERATION_READING VALUES(%s,%s,%s,%s,%s,%s,%s)",
                key,
                when,
                p["energy"],
                p["kw"],
                p["flow"],
                p["soc"],
                p["temp"],
            )
        if op == "meter":
            evaluate(
                d,
                [b, int(key)],
                dict(
                    import_kwh=p["imports"],
                    export_kwh=p["exports"],
                    net_kwh=float(p["imports"]) - float(p["exports"]),
                    peak_demand_kw=p["peak"],
                ),
                when,
            )
        elif op == "generation":
            evaluate(
                d,
                [b, int(key)],
                dict(
                    solar_energy_kwh=p["energy"],
                    solar_output_kw=p["kw"],
                    battery_soc_pct=p["soc"],
                    battery_flow_kw=p["flow"],
                    inverter_temp_c=p["temp"],
                ),
                when,
            )
        elif op == "reading":
            evaluate(
                d,
                [int(key)],
                dict(
                    power_watts=p["watts"],
                    energy_kwh=p["energy"],
                    voltage_volts=p["voltage"],
                    current_amps=p["amps"],
                ),
                when,
            )
            # Total coincident device readings at this timestamp, never fill missing samples with zero.
            for field in ["x.space_id", "s.building_id", "c.circuit_id"]:
                total = d.one(
                    f"""SELECT {field} owner_id,SUM(r.power_watts) power_watts,SUM(r.energy_kwh) energy_kwh
      FROM DEVICE_READING r JOIN SMART_DEVICE x ON x.target_id=r.device_id JOIN SPACE s ON s.target_id=x.space_id LEFT JOIN SMART_DEVICE_CIRCUIT c ON c.target_id=x.target_id
      WHERE r.recorded_at=%s AND {field}<=>(SELECT {field} FROM SMART_DEVICE x JOIN SPACE s ON s.target_id=x.space_id LEFT JOIN SMART_DEVICE_CIRCUIT c ON c.target_id=x.target_id WHERE x.target_id=%s)
      GROUP BY {field}""",
                    when,
                    key,
                )
                if total["owner_id"]:
                    evaluate(d, [total["owner_id"]], total, when)
    elif op in ["dashboard", "schedule"]:
        if b:
            d.check(b, "energy.read")
        if op == "dashboard":
            k = d.add(
                "DASHBOARD",
                dashboard_name=p["name"],
                is_shared=p["shared"],
                owner_user_id=uid,
            )
            if b:
                q("INSERT INTO DASHBOARD_BUILDING VALUES(%s,%s)", k, b)
            q(
                "INSERT INTO DASHBOARD_WIDGET VALUES(%s,1,%s,%s,%s,%s,%s)",
                k,
                p["title"],
                p["chart"],
                p["report"],
                p["refresh"],
                g("position"),
            )
        else:
            checkcron(p["cron"])
            require(
                p["report"]
                in ["monthly", "grid", "ranking", "solar", "goals", "billing", "energy"]
                and 0 < int(p["limit"]) <= 1000,
                "Unsupported report or limit",
                422,
            )
            for fld in ["start", "end"]:
                if fld in g("filters", {}):
                    date.fromisoformat(p["filters"][fld])
            k = d.add(
                "SAVED_REPORT_DEFINITION",
                report_name=p["name"],
                report_type=p["report"],
                filter_criteria_json=json.dumps(g("filters", {})),
                time_granularity=p["grain"],
                top_n_limit=p["limit"],
                created_by_user_id=uid,
            )
            if b:
                q("INSERT INTO REPORT_BUILDING_SCOPE VALUES(%s,%s)", k, b)
            sch = d.add(
                "REPORT_SCHEDULE",
                cron_expression=p["cron"],
                output_format=p["format"],
                is_active=1,
                report_def_id=k,
            )
            require(g("recipients", [uid]), "Choose a recipient", 422)
            for u in set(g("recipients", [uid])):
                q("INSERT INTO REPORT_SCHEDULE_RECIPIENT VALUES(%s,%s,NOW(3))", sch, u)
        return k
    else:
        require(False, "Unknown operation", 404)
    return key or "Saved"
