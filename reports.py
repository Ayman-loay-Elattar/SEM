from core import *


def report(d, name, site_id, start, end):
    require(start <= end, "Check dates", 422)
    scope = [site_id] if site_id else d.allowed()
    if site_id:
        d.check(site_id, "energy.read")
    a = ids(scope)
    m = ids(set(scope) & set(d.allowed("sites.manage")))
    where = (
        lambda x: f"{x} >= '{start.isoformat()}' AND {x} < DATE_ADD('{end.isoformat()}',INTERVAL 1 DAY)"
    )
    data = {
        "grid": f"SELECT * FROM v_grid_flow WHERE building_id IN {a} AND {where('reading_timestamp')} ORDER BY reading_timestamp",
        "daily": f"SELECT building_id,DATE(reading_timestamp) day,SUM(import_kwh) imports,SUM(export_kwh) exports,SUM(net_kwh) net,COUNT(*) samples FROM v_grid_flow WHERE is_primary_billing AND building_id IN {a} AND {where('reading_timestamp')} GROUP BY building_id,day ORDER BY day",
        "payments": f"SELECT b.building_id,b.bill_id,p.*,a.allocated_amount FROM PAYMENT p JOIN PAYMENT_BILL_ALLOCATION a USING(payment_id) JOIN v_bill_amounts b USING(bill_id) WHERE b.building_id IN {m} AND {where('payment_date')}",
        "assignments": f"SELECT m.building_id,t.*,u.assignee_user_id,a.alert_id FROM v_ticket_timing t JOIN ({MAP}) m ON m.target_id=t.asset_id LEFT JOIN MAINTENANCE_TICKET_USER u USING(ticket_id) LEFT JOIN MAINTENANCE_TICKET_ALERT a USING(ticket_id) WHERE m.building_id IN {a}",
        "panels": f"SELECT p.building_id,p.target_id panel,p.rated_amperage,c.target_id circuit,c.breaker_slot,c.breaker_amps,c.is_critical_load FROM ELECTRICAL_PANEL p JOIN CIRCUIT c ON c.panel_id=p.target_id WHERE building_id IN {a}",
        "groups": f"SELECT m.building_id,g.*,t.device_id FROM DEVICE_GROUP g JOIN DEVICE_GROUP_MEMBER t USING(group_id) JOIN ({MAP}) m ON m.target_id=t.device_id WHERE building_id IN {a}",
        "scenes": f"SELECT m.building_id,s.*,t.device_id,t.target_state FROM SCENE s JOIN SCENE_DEVICE_SETTING t USING(scene_id) JOIN ({MAP}) m ON m.target_id=t.device_id WHERE building_id IN {a}",
        "policies": f"SELECT m.building_id,t.* FROM THRESHOLD_POLICY t JOIN ({MAP}) m USING(target_id) WHERE building_id IN {a}",
        "channels": f"SELECT * FROM NOTIFICATION_CHANNEL WHERE user_id={int(d.uid)}",
        "monthly": f"SELECT building_id,LEFT(reading_timestamp,7) period,SUM(import_kwh) imports,SUM(export_kwh) exports,SUM(net_kwh) net,MAX(peak_demand_kw) peak_kw,COUNT(*) samples FROM v_grid_flow WHERE is_primary_billing AND building_id IN {a} AND {where('reading_timestamp')} GROUP BY building_id,period ORDER BY period",
        "ranking": f"SELECT building_id,device_id,device_name,SUM(energy_kwh) kWh,COUNT(*) samples,ROW_NUMBER() OVER(PARTITION BY building_id ORDER BY SUM(energy_kwh) DESC,device_id) position_no FROM v_device_reading_detail WHERE building_id IN {a} AND {where('recorded_at')} GROUP BY building_id,device_id,device_name ORDER BY building_id,position_no",
        "devices": f"SELECT * FROM v_device_reading_detail WHERE building_id IN {a} AND {where('recorded_at')} ORDER BY recorded_at DESC",
        "loads": f"SELECT v.building_id,v.space_code,c.circuit_id,cir.panel_id,cir.is_critical_load,SUM(v.energy_kwh) kwh,COUNT(*) samples FROM v_device_reading_detail v LEFT JOIN SMART_DEVICE_CIRCUIT c ON v.device_id=c.target_id LEFT JOIN CIRCUIT cir ON cir.target_id=c.circuit_id WHERE v.building_id IN {a} AND {where('recorded_at')} GROUP BY v.building_id,v.space_code,c.circuit_id,cir.panel_id,cir.is_critical_load",
        "solar": f"SELECT m.building_id,g.* FROM GENERATION_READING g JOIN ({MAP}) m ON m.target_id=g.inverter_id WHERE m.building_id IN {a} AND {where('measured_at')} ORDER BY measured_at DESC",
        "sensors": f"SELECT m.building_id,g.* FROM v_sensor_observations g JOIN ({MAP}) m ON m.target_id=g.sensor_id WHERE m.building_id IN {a} AND {where('sampled_at')} ORDER BY sampled_at DESC",
        "goals": f"SELECT v.*,g.goal_name,g.period_start,g.period_end FROM v_goal_state v JOIN ENERGY_GOAL g USING(goal_id) WHERE v.building_id IN {a}",
        "billing": f"SELECT b.*,p.currency_code FROM v_monthly_bill_summary b JOIN TARIFF_SUBSCRIPTION s ON b.utility_account_id=s.utility_account_id AND b.period_start_date BETWEEN s.effective_from AND IFNULL(s.effective_to,'9999-12-31') JOIN TARIFF_PLAN p USING(tariff_id) WHERE b.building_id IN {m} AND {where('period_start_date')}",
        "lines": f"SELECT b.building_id,l.* FROM v_bill_lines l JOIN v_bill_amounts b USING(bill_id) WHERE b.building_id IN {m} AND {where('period_start_date')}",
        "taxes": f"SELECT b.building_id,t.*,r.fee_name,r.jurisdiction FROM BILL_TAX_APPLICATION t JOIN TAX_OR_FEE_RULE r USING(tax_rule_id) JOIN v_bill_amounts b USING(bill_id) WHERE b.building_id IN {m} AND {where('period_start_date')}",
        "access": f"SELECT b.*,r.role_name,u.full_name FROM USER_BUILDING_ROLE b JOIN ROLE r USING(role_id) JOIN USER u USING(user_id) WHERE building_id IN {m}",
        "alerts": f"SELECT m.building_id,v.* FROM v_alert_state v JOIN ({MAP}) m USING(target_id) WHERE m.building_id IN {a} AND {where('triggered_at')}",
        "frequency": f"SELECT m.building_id,v.severity,COUNT(*) incidents,AVG(IF(v.resolved_at IS NULL,NULL,v.duration_minutes)) mean_resolution_min FROM v_alert_state v JOIN ({MAP}) m USING(target_id) WHERE m.building_id IN {a} AND {where('triggered_at')} GROUP BY m.building_id,v.severity",
        "dr": f"SELECT e.*,t.dr_event_id,t.event_start,t.requested_reduction_kw,p.response_status,p.actual_reduction_kw FROM DR_ENROLLMENT e LEFT JOIN DEMAND_RESPONSE_EVENT t ON e.dr_program_id=t.dr_program_id AND {where('t.event_start')} LEFT JOIN DR_EVENT_PARTICIPATION p ON p.building_id=e.building_id AND p.dr_event_id=t.dr_event_id WHERE e.building_id IN {a}",
        "assets": f"SELECT m.building_id,v.*,h.install_date,h.model_id,e.model_number,n.name FROM v_asset_state v JOIN ({MAP}) m USING(target_id) JOIN HARDWARE_ASSET h USING(target_id) JOIN EQUIPMENT_MODEL e USING(model_id) JOIN MONITORED_ENTITY n USING(target_id) WHERE m.building_id IN {a}",
        "sessions": "SELECT v.*,s.issued_at,s.expires_at,s.revoked_at FROM v_session_state v JOIN USER_SESSION s USING(session_id) WHERE v.user_id="
        + str(d.uid),
        "inbox": "SELECT audit_id,occurred_at,action_verb,change_payload FROM AUDIT_LOG_ENTRY WHERE target_entity_type='INBOX' AND target_entity_id="
        + str(d.uid)
        + " ORDER BY occurred_at DESC LIMIT 100",
        "dashboards": f"SELECT b.building_id,d.dashboard_name,w.* FROM DASHBOARD d JOIN DASHBOARD_WIDGET w USING(dashboard_id) LEFT JOIN DASHBOARD_BUILDING b USING(dashboard_id) WHERE (d.owner_user_id={int(d.uid)} OR d.is_shared) AND (b.building_id IN {a} OR (b.building_id IS NULL AND d.owner_user_id={int(d.uid)}))",
        "spaces": f"SELECT s.*,n.name FROM SPACE s JOIN MONITORED_ENTITY n USING(target_id) WHERE s.building_id IN {a}",
        "meters": f"SELECT m.building_id,t.* FROM UTILITY_METER t JOIN ({MAP}) m USING(target_id) WHERE m.building_id IN {a}",
    }
    for key, table, id_col, ts in [
        ("charging", "v_charge_timing", "charger_id", "started_at"),
        ("tickets", "v_ticket_timing", "asset_id", None),
        ("repairs", "MAINTENANCE_TICKET", "asset_id", None),
        ("warranty", "v_warranty_state", "asset_id", None),
        ("calibration", "CALIBRATION_RECORD", "meter_id", None),
        ("commands", "v_command_timing", "device_id", "issued_at"),
        ("firmware", "FIRMWARE_UPDATE_JOB", "asset_id", None),
    ]:
        data[key] = (
            f"SELECT m.building_id,t.* FROM {table} t JOIN ({MAP}) m ON t.{id_col}=m.target_id WHERE building_id IN {a}"
            + (" AND " + where(ts) if ts else "")
            + (" AND closed_at IS NULL" if key == "repairs" else "")
        )
    require(name in data, "Unknown report", 404)
    return d.q(data[name])


def workspace(d, b, day):
    a = ids(d.allowed())
    m = ids(d.allowed("sites.manage"))
    if b:
        d.check(b, "energy.read")
    s = ids([b]) if b else a
    day = (
        day
        or d.val(
            f"SELECT MAX(DATE(reading_timestamp)) FROM v_grid_flow WHERE building_id IN {s}"
        )
        or date.today()
    )
    start = day - timedelta(days=29)
    sites = d.q(
        f"""SELECT b.target_id id,n.name,b.city,b.time_zone,IF(c.target_id IS NULL,'Residential','Commercial') type,
 (SELECT COUNT(*) FROM SMART_DEVICE x JOIN SPACE y ON y.target_id=x.space_id WHERE y.building_id=b.target_id) devices,
 (SELECT SUM(import_kwh) FROM v_grid_flow WHERE is_primary_billing AND building_id=b.target_id AND DATE(reading_timestamp)=%s) AS kwh,
 (SELECT SUM(import_kwh) FROM v_grid_flow WHERE is_primary_billing AND building_id=b.target_id AND DATE(reading_timestamp)=%s) prior
 FROM BUILDING b JOIN MONITORED_ENTITY n USING(target_id) LEFT JOIN COMMERCIAL_BUILDING c USING(target_id) WHERE b.target_id IN {a} ORDER BY kwh DESC""",
        day,
        day - timedelta(days=1),
    )
    devices = d.q(
        f"""SELECT x.target_id id,n.name,h.model_id,y.building_id,y.space_code room,b.name site,IF(v.target_id IS NOT NULL,'EV',IF(hv.target_id IS NOT NULL,'HVAC','Appliance')) type,
 COALESCE((SELECT command_type FROM CONTROL_COMMAND WHERE device_id=x.target_id AND execution_status='completed' ORDER BY executed_at DESC,command_id DESC LIMIT 1),r.device_status_snapshot,h.operational_state) status,
 r.power_watts/1000 power,r.recorded_at,(SELECT GROUP_CONCAT(supported_command) FROM SMART_DEVICE_MODEL_COMMAND WHERE model_id=h.model_id) commands,x.is_controllable
 FROM SMART_DEVICE x JOIN MONITORED_ENTITY n USING(target_id) JOIN HARDWARE_ASSET h USING(target_id) JOIN SPACE y ON y.target_id=x.space_id JOIN MONITORED_ENTITY b ON b.target_id=y.building_id LEFT JOIN EV_CHARGER v ON v.target_id=x.target_id LEFT JOIN HVAC_DEVICE hv ON hv.target_id=x.target_id
 LEFT JOIN DEVICE_READING r ON r.device_id=x.target_id AND r.recorded_at=(SELECT MAX(recorded_at) FROM DEVICE_READING WHERE device_id=x.target_id) WHERE y.building_id IN {s}"""
    )
    alerts = d.q(
        f"""SELECT v.alert_id id,m.building_id,v.alert_code code,n.name location,v.severity,v.triggered_at time,v.alert_status status,COALESCE(f.fault_code,p.policy_name,v.alert_code) title,(SELECT ack_type FROM ALERT_ACKNOWLEDGMENT WHERE alert_id=v.alert_id ORDER BY ack_id DESC LIMIT 1) ack FROM v_alert_state v JOIN ({MAP}) m USING(target_id) JOIN MONITORED_ENTITY n USING(target_id) LEFT JOIN FAULT_ALERT f USING(alert_id) LEFT JOIN THRESHOLD_ALERT t ON t.alert_id=v.alert_id LEFT JOIN THRESHOLD_POLICY p ON p.policy_id=t.policy_id WHERE m.building_id IN {s} ORDER BY v.triggered_at DESC"""
    )
    rules = d.q(
        f"""SELECT DISTINCT r.rule_id id,r.rule_name name,r.is_enabled enabled,b.name site,m.building_id,coalesce(t.cron_expression,t.event_source_type) schedule,(SELECT COUNT(*) FROM RULE_COMMAND c WHERE c.rule_id=r.rule_id) runs FROM AUTOMATION_RULE r JOIN RULE_TRIGGER t USING(rule_id) JOIN RULE_ACTION_DEVICE ad USING(rule_id) JOIN ({MAP}) m ON m.target_id=ad.device_id JOIN MONITORED_ENTITY b ON b.target_id=m.building_id WHERE m.building_id IN {s}"""
    )
    bills = report(d, "billing", b, date(1900, 1, 1), date(9998, 1, 1))
    for v in bills:
        v.update(
            id=v["bill_id"],
            site=next(z["name"] for z in sites if z["id"] == v["building_id"]),
            period=str(v["period_start_date"])[:7],
            due=v["due_date"],
            amount=v["total_due"],
            paid=v["paid_total"],
            status=v["payment_status"],
        )
    for z in sites:
        z.update(
            usage=z["kwh"],
            status=(
                "Attention"
                if any(
                    i["building_id"] == z["id"] and i["status"] == "open"
                    for i in alerts
                )
                else "Optimal"
            ),
            change=(
                round(100 * (z["kwh"] / z["prior"] - 1), 1)
                if z["prior"] and z["kwh"] != None
                else None
            ),
        )
    energy = d.q(
        f"""SELECT DATE(reading_timestamp) day,SUM(import_kwh) kwh FROM v_grid_flow WHERE building_id IN {s} AND is_primary_billing AND DATE(reading_timestamp) BETWEEN %s AND %s GROUP BY day ORDER BY day""",
        start,
        day,
    )
    solar = d.q(
        f"""SELECT DATE(measured_at) day,SUM(solar_energy_kwh) kwh FROM GENERATION_READING g JOIN ({MAP}) m ON m.target_id=g.inverter_id WHERE building_id IN {s} AND DATE(measured_at) BETWEEN %s AND %s GROUP BY day ORDER BY day""",
        start,
        day,
    )
    return dict(
        account=d.account(),
        sites=sites,
        devices=devices,
        alerts=alerts,
        bills=bills,
        automations=rules,
        day=day,
        dashboard=dict(energy=energy, generation=solar, activity=alerts[:4]),
        ranking=report(d, "ranking", b, start, day),
        spaces=report(d, "spaces", b, start, day),
        models=d.q(
            "SELECT model_id,model_number FROM SMART_DEVICE_MODEL JOIN EQUIPMENT_MODEL USING(model_id)"
        ),
    )
