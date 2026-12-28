"""One local scheduler. All durable state lives in MySQL. Hardware is simulated."""

from core import *
from reports import report
from croniter import croniter
import time, operator, logging, urllib.request


def due(expr, now):
    return (
        expr
        and croniter.is_valid(expr)
        and croniter.match(expr, now.replace(second=0, microsecond=0))
    )


def condition(d, r):
    target = r["target_id"]
    metric = r["metric_name"]
    if metric == "temperature":
        metric = "temperature_c"
    if metric in ("power_watts", "energy_kwh"):
        rows = d.q(
            f"SELECT {metric} v FROM DEVICE_READING WHERE device_id=%s ORDER BY recorded_at DESC LIMIT 1",
            target,
        )
    else:
        rows = d.q(
            "SELECT measured_value v FROM SENSOR_READING WHERE sensor_id=%s AND metric_type=%s ORDER BY sampled_at DESC LIMIT 1",
            target,
            metric,
        )
    return bool(rows) and {
        "<": operator.lt,
        ">": operator.gt,
        "=": operator.eq,
        "==": operator.eq,
        "!=": operator.ne,
        "<=": operator.le,
        ">=": operator.ge,
    }[r["comparison_operator"]](rows[0]["v"], r["threshold_value"])


def rules(d, now):
    for r in d.q(
        "SELECT * FROM AUTOMATION_RULE WHERE is_enabled ORDER BY priority_order,rule_id"
    ):
        k = r["rule_id"]
        actions = d.q(
            "SELECT * FROM RULE_ACTION JOIN RULE_ACTION_DEVICE USING(rule_id,action_seq) WHERE rule_id=%s",
            k,
        )
        if not actions:
            continue
        b = site(d, actions[0]["device_id"])
        clock = local(d, b)
        if d.q(
            "SELECT 1 FROM SCHEDULE_OVERRIDE JOIN OVERRIDE_SUSPENDED_RULE USING(override_id) WHERE rule_id=%s AND %s BETWEEN start_at AND COALESCE(end_at,'9999-12-31')",
            k,
            clock,
        ):
            continue
        if d.q(
            "SELECT 1 FROM CONTROL_COMMAND JOIN RULE_COMMAND USING(command_id) WHERE rule_id=%s AND issued_at>=GREATEST('1970-01-01',LEAST(%s,%s))",
            k,
            now.replace(second=0, microsecond=0),
            now - timedelta(seconds=r["cooldown_seconds"]),
        ):
            continue
        triggers = d.q("SELECT * FROM RULE_TRIGGER WHERE rule_id=%s", k)
        if not any(
            due(t["cron_expression"], clock)
            or (
                t["event_source_type"]
                and d.q(
                    f"SELECT 1 FROM v_alert_state a JOIN ({MAP}) m USING(target_id) WHERE m.building_id=%s AND a.alert_code=%s AND a.triggered_at BETWEEN %s AND %s",
                    b,
                    t["event_source_type"],
                    (
                        clock
                        if t["event_source_type"] in ("LIMIT", "SENSOR_LIMIT")
                        else now
                    ).replace(second=0, microsecond=0),
                    (
                        clock
                        if t["event_source_type"] in ("LIMIT", "SENSOR_LIMIT")
                        else now
                    ),
                )
            )
            for t in triggers
        ):
            continue
        d.actor(r["created_by_user_id"])
        cond = d.q("SELECT * FROM RULE_CONDITION WHERE rule_id=%s", k)
        if any(site(d, c["target_id"]) != b for c in cond):
            continue
        if cond and not (all if r["logic_operator"] == "AND" else any)(
            condition(d, c) for c in cond
        ):
            continue
        if any(
            site(d, a["device_id"]) not in d.allowed("sites.manage") for a in actions
        ):
            continue
        for a in actions:
            command(
                d,
                a["device_id"],
                a["command_name"],
                "RULE",
                k,
                json.loads(a["command_parameters"]),
                a["delay_seconds"],
            )


def execute(d, now):
    d.q(
        """UPDATE CONTROL_COMMAND SET executed_at=NOW(3),execution_status='completed'
 WHERE execution_status='queued' AND TIMESTAMPDIFF(SECOND,issued_at,NOW(3))>=IFNULL(JSON_EXTRACT(payload,'$.delay')+0,0)"""
    )
    d.q(
        """UPDATE FIRMWARE_UPDATE_JOB SET started_at=NOW(3),completed_at=NOW(3),job_status='completed'
 WHERE job_status IN ('pending','scheduled','queued') AND scheduled_at<=NOW(3)"""
    )


def send_reports(d, now):
    for row in d.q(
        """SELECT s.*,r.created_by_user_id,r.report_type,r.report_name,r.filter_criteria_json,r.time_granularity,r.top_n_limit FROM REPORT_SCHEDULE s JOIN SAVED_REPORT_DEFINITION r USING(report_def_id) WHERE s.is_active"""
    ):
        k = row["report_schedule_id"]
        if (
            not due(row["cron_expression"], now)
            or row["last_run_at"]
            and row["last_run_at"] >= now.replace(second=0, microsecond=0)
        ):
            continue
        d.actor(row["created_by_user_id"])
        scope = {
            x["building_id"]
            for x in d.q(
                "SELECT * FROM REPORT_BUILDING_SCOPE WHERE report_def_id=%s",
                row["report_def_id"],
            )
        } or set(d.allowed())
        scope = scope.intersection(d.allowed())
        owner_billing = d.allowed("sites.manage")
        filters = json.loads(row["filter_criteria_json"] or "{}")
        start = (
            date.fromisoformat(filters["start"])
            if filters.get("start")
            else now.date() - timedelta(days=30)
        )
        end = date.fromisoformat(filters["end"]) if filters.get("end") else now.date()
        for user in d.q(
            "SELECT recipient_user_id FROM REPORT_SCHEDULE_RECIPIENT WHERE report_schedule_id=%s",
            k,
        ):
            uid = user["recipient_user_id"]
            d.actor(uid)
            out = []
            for b in sorted(scope.intersection(d.allowed())):
                kind = row["report_type"]
                if kind in ("energy", "monthly") and row["time_granularity"] == "day":
                    kind = "daily"
                if kind == "energy":
                    kind = "monthly" if row["time_granularity"] == "month" else "grid"
                if kind not in (
                    "monthly",
                    "daily",
                    "grid",
                    "ranking",
                    "goals",
                    "solar",
                    "billing",
                    "loads",
                    "commands",
                    "devices",
                    "sensors",
                    "alerts",
                    "charging",
                ):
                    continue
                if kind == "billing" and b not in owner_billing:
                    continue
                out.extend(report(d, kind, b, start, end)[: row["top_n_limit"] or 500])
            if out:
                d.audit(
                    "report",
                    "INBOX",
                    uid,
                    dict(
                        name=row["report_name"],
                        format=row["output_format"],
                        records=out,
                    ),
                )
        d.q(
            "UPDATE REPORT_SCHEDULE SET last_run_at=NOW(3) WHERE report_schedule_id=%s",
            k,
        )


def notify(d, now):
    for a in d.q(
        f"""SELECT a.alert_id,a.alert_code,a.severity,m.building_id,a.triggered_at,e.escalation_policy_id,e.repeat_interval_min FROM v_alert_state a JOIN ({MAP}) m USING(target_id)
 LEFT JOIN THRESHOLD_ALERT t USING(alert_id) LEFT JOIN THRESHOLD_POLICY_ESCALATION_POLICY p USING(policy_id) LEFT JOIN ESCALATION_POLICY e USING(escalation_policy_id)
 WHERE a.resolved_at IS NULL AND NOT EXISTS(SELECT 1 FROM ALERT_ACKNOWLEDGMENT x WHERE x.alert_id=a.alert_id AND (x.ack_type<>'snooze' OR x.snooze_until>NOW(3)))"""
    ):
        b = a["building_id"]
        k = a["alert_id"]
        clock = local(d, b)
        t = timedelta(hours=clock.hour, minutes=clock.minute)
        age = (
            (clock if a["alert_code"] in ("SENSOR_LIMIT", "LIMIT") else now)
            - a["triggered_at"]
        ).total_seconds() / 60
        if age < 0:
            continue
        steps = d.q(
            "SELECT * FROM ESCALATION_STEP WHERE escalation_policy_id=%s AND wait_minutes<=%s ORDER BY step_number",
            a["escalation_policy_id"],
            age,
        )
        for c in d.q(
            """SELECT c.*,r.role_id FROM NOTIFICATION_CHANNEL c JOIN USER_BUILDING_ROLE r USING(user_id) JOIN USER u USING(user_id) WHERE r.building_id=%s AND c.is_verified AND u.account_status='active' AND r.assigned_at<=NOW(3) AND (r.expires_at IS NULL OR r.expires_at>NOW(3))""",
            b,
        ):
            uid = c["user_id"]
            q1, q2 = c["quiet_hours_start"], c["quiet_hours_end"]
            if (
                q1 != None
                and q2 != None
                and (q1 <= t < q2 if q1 <= q2 else t >= q1 or t < q2)
            ):
                continue
            eligible = [
                x
                for x in steps
                if x["notify_role_id"] == c["role_id"]
                and x["notify_method"] == c["channel_type"]
            ]
            if c["role_id"] != 1 and not eligible and a["escalation_policy_id"]:
                continue
            last = d.val(
                "SELECT MAX(sent_at) FROM ALERT_DELIVERY_LOG WHERE alert_id=%s AND channel_user_id=%s AND channel_seq=%s",
                k,
                uid,
                c["channel_seq"],
            )
            if last and (
                not eligible
                or not a["repeat_interval_min"]
                or (now - last).total_seconds() < 60 * a["repeat_interval_min"]
            ):
                continue
            d.actor(uid)
            if b not in d.allowed():
                continue
            seq = d.val(
                "SELECT IFNULL(MAX(delivery_seq),0)+1 FROM ALERT_DELIVERY_LOG WHERE alert_id=%s",
                k,
            )
            d.audit("alert", "INBOX", uid, a)
            status, error = "inbox", None
            url = os.getenv("NOTIFY_URL")
            if url:
                try:
                    body = json.dumps(
                        dict(
                            channel=c["channel_type"],
                            destination=c["destination_address"],
                            alert=a,
                        ),
                        default=str,
                    ).encode()
                    req = urllib.request.Request(
                        url,
                        body,
                        {
                            "Content-Type": "application/json",
                            "Authorization": "Bearer " + os.getenv("NOTIFY_TOKEN", ""),
                        },
                    )
                    with urllib.request.urlopen(req, timeout=5) as response:
                        status = "sent"
                except Exception as ex:
                    status, error = "failed", str(ex)[:250]
            d.q(
                "INSERT INTO ALERT_DELIVERY_LOG VALUES(%s,%s,NOW(3),%s,%s,%s,%s)",
                k,
                seq,
                status,
                error,
                uid,
                c["channel_seq"],
            )


def tick():
    with transaction() as lock:
        if not lock.val("SELECT GET_LOCK('shems_worker',0)"):
            return
        for job in [rules, execute, notify, send_reports]:
            try:
                with transaction() as d:
                    job(d, datetime.now(ZoneInfo("UTC")).replace(tzinfo=None))
            except Exception:
                logging.exception("Worker stage failed: %s", job.__name__)


if __name__ == "__main__":
    while True:
        try:
            tick()
        except Exception:
            logging.exception("MySQL unavailable")
        time.sleep(12)
