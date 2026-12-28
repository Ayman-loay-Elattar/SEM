"""Integration tests. Only run on an isolated fresh demo. Some tests commit changes."""

import os, sys, json
from pathlib import Path
import pymysql as db

os.chdir(Path(__file__).resolve().parents[1])
if sys.argv[1:] != ["--modify-demo"] or not __debug__:
    sys.exit(
        "Use python tools/regression.py --modify-demo on an isolated, disposable seed only."
    )


def conn(user="root", password=""):
    if user == "root":
        user = os.getenv("SHEMS_ADMIN", "root")
        password = os.environ["SHEMS_ADMIN_PASSWORD"]
    return db.connect(
        host="127.0.0.1",
        port=int(os.getenv("SHEMS_PORT", "3306")),
        user=user,
        password=password,
        autocommit=True,
        client_flag=db.constants.CLIENT.MULTI_STATEMENTS,
    ).cursor()


c = conn()


def q(s, x=c):
    x.execute(s)
    result = x.fetchall()
    while x.nextset():
        pass
    return result


def run(f, x):
    q(Path(f).read_text(encoding="utf8"), x)


def use(c):
    q("use smart_home_energy_management", c)
    return c


def reject(s, x=c, allowed=(1644, 3819, 1452, 1062, 1142, 1143, 1370, 1366, 1044)):
    try:
        q(s, x)
    except db.MySQLError as e:
        assert e.args[0] in allowed, (s, e)
        print("rejected", e.args[0], s[:68])
    else:
        raise Exception("accepted " + s)


def verify():
    use(c)
    print(q("select version()"))
    r = use(conn("shems_readonly", "ChangeMe_SHEMS_Read_2026!"))
    a = use(conn("shems_app", "ChangeMe_SHEMS_App_2026!"))
    t = use(conn("shems_tech", "ChangeMe_SHEMS_Tech_2026!"))
    run("docs/test_queries.sql", r)
    for f in ["check_integrity", "verify_seed"]:
        res = q(Path("docs/" + f + ".sql").read_text().split("management;")[1], r)
        assert not res, res
    q("call sp_validate_integrity()")
    counts = {
        tb: q(f"select count(*) from `{tb}`", a if tb.startswith("v_my_") else c)[0][0]
        for tb, in q("show tables")
    }
    print({k: v for k, v in counts.items() if k.islower()})
    assert all(counts.values())
    assert {k: v for k, v in counts.items() if k.isupper()} == json.loads(
        Path("docs/expected_row_counts.json").read_text()
    )
    print(sum(n for k, n in counts.items() if k.isupper()))

    print(
        q(
            "select count(*) from information_schema.triggers where trigger_schema=database()"
        )
    )
    print(
        q(
            "select count(*) from sys.schema_redundant_indexes where table_schema=database()"
        )
    )
    print(
        q(
            "select payment_status,count(*) from v_monthly_bill_summary group by payment_status"
        )
    )
    print(q("select * from v_my_permissions", a))
    assert q("select distinct building_id from v_my_grid", a) == ((1,),)
    assert q("select count(distinct building_id) from v_my_grid", t) == ((5,),)
    assert not q("select * from v_my_bills", t)
    for s in [
        "select password_hash from USER",
        "select token_hash from USER_SESSION",
        "delete from ALERT where 0",
    ]:
        reject(s, r)
    for s in [
        'update AUDIT_LOG_ENTRY set action_verb="x" limit 1',
        "select * from USER",
        "select * from PAYMENT",
    ]:
        reject(s, a)
    q("start transaction")
    for s in [
        "update BILL_TAX_APPLICATION set calculated_tax='banana' limit 1",
        "update USER set account_status='bad' limit 1",
        "update UTILITY_ACCOUNT set account_status='bad' limit 1",
        "update PAYMENT set payment_status='bad' where payment_status='failed' limit 1",
        "update ENERGY_GOAL set target_value=-1 limit 1",
        "update ENERGY_GOAL set period_end='2000-01-01' limit 1",
        "insert into COMMERCIAL_BUILDING values(1,'office','08:00','17:00',80)",
        "delete from RULE_TRIGGER where rule_id=1",
        "delete from RULE_ACTION_DEVICE where rule_id=1",
        "delete from RULE_ACTION where rule_id=1",
        "delete from ROLE_PERMISSION where role_id=1",
        "delete from BILL_LINE_ITEM where bill_id=101",
        "update SMART_DEVICE_CIRCUIT set circuit_id=2020 where target_id=1010",
        "update SMART_DEVICE_GATEWAY_HUB set gateway_id=302 where target_id=1010",
        "update PAYMENT_BILL_ALLOCATION set allocated_amount=9999 limit 1",
        "update EV_CHARGING_SESSION set energy_delivered_kwh=-5 limit 1",
        "update USER_SESSION set expires_at='2000-01-01' limit 1",
        "update AUTOMATION_RULE set logic_operator='BOGUS' limit 1",
        "update SENSOR_READING set metric_type='unknown' limit 1",
        "insert into TARIFF_SUBSCRIPTION values(1,'2025-01-01',NULL,1)",
        "update AUDIT_LOG_ENTRY set action_verb='oops' limit 1",
    ]:
        reject(s)
    reject("DELETE FROM FIRMWARE_RELEASE WHERE model_id=2 AND version_number='2.1'")
    q("rollback")
    q("start transaction")
    q("insert into ROLE values(8888,'Test',null,0)")
    reject("call sp_validate_integrity()")
    assert not q("select * from ROLE where role_id=8888")
    reject("call sp_issue_bill(2,'2026-02-01',1)", a)
    reject(
        """call sp_ingest_sample(501,'2026-03-02',60,'[{"metric":"unknown","value":1}]')""",
        a,
    )
    assert not q("select * from SENSOR_SAMPLE where sampled_at='2026-03-02'")
    q(
        """call sp_ingest_sample(501,'2026-03-02',60,'[{"metric":"temperature_c","value":37},{"metric":"humidity_pct","value":65}]')""",
        a,
    )
    assert q("select count(*) from ALERT where alert_code='SENSOR_LIMIT'") == ((1,),)
    q("call sp_revoke_session(101)", a)
    sid = q("call sp_open_session(SHA2(UUID(),256),'192.0.2.27','regression')", a)[0][0]
    assert q(f"select is_valid from v_session_state where session_id={sid}") == ((1,),)
    q(f"call sp_revoke_session({sid})", a)
    assert q(f"select is_valid from v_session_state where session_id={sid}") == ((0,),)
    reject("call sp_open_session('raw','192.0.2.27','regression')", a)
    q("call sp_heartbeat(301)", a)
    assert q("select connection_status from v_asset_state where target_id=301") == (
        ("online",),
    )
    reject("call sp_heartbeat(302)", a)
    cmd = q("call sp_manual_command(1010,'off','{}')", a)[0][0]
    assert q(
        f"select issued_by_user_id from MANUAL_COMMAND where command_id={cmd}"
    ) == ((1,),)
    reject("call sp_manual_command(1020,'off','{}')", a)
    reject("call sp_manual_command(1010,'bogus','{}')", a)
    reject("call sp_revoke_session(201)", a)
    q("INSERT INTO METER_READING VALUES(401,'2026-02-08 12:00',700,0,3,'lab')")
    bid = q("call sp_issue_bill(1,'2026-02-01',1)", a)[0][0]
    print(
        "tiered bill",
        q(f"select total_due from v_monthly_bill_summary where bill_id={bid}"),
    )
    assert (
        float(
            q(f"select total_due from v_monthly_bill_summary where bill_id={bid}")[0][0]
        )
        == 107.15
    )

    def pay(amt, share, ref):
        return f"""call sp_post_payment(1,'{ref}','ACH',{amt},'[{{"bill_id":{bid},"amount":{share}}}]')"""

    reject(pay(5, 10, "bad1"), a)
    reject(pay(1000, 1000, "bad2"), a)
    reject(pay(5, 3, "bad3"), a)
    q(pay(10, 10, "ok1"), a)
    assert (
        float(
            q(f"select balance_due from v_monthly_bill_summary where bill_id={bid}")[0][
                0
            ]
        )
        == 97.15
    )
    q(
        "INSERT INTO METER_READING VALUES(401,'2026-03-08 12:00',300,0,3,'lab'),(401,'2026-03-09 06:00',100,0,2,'lab')"
    )
    q(
        "update TARIFF_SUBSCRIPTION set effective_to='2026-02-28' where utility_account_id=1"
    )
    q("insert into TARIFF_SUBSCRIPTION values(1,'2026-03-01',NULL,4)")
    bid2 = q("call sp_issue_bill(1,'2026-03-01',1)", a)[0][0]
    assert (
        float(
            q(f"select total_due from v_monthly_bill_summary where bill_id={bid2}")[0][
                0
            ]
        )
        == 78.75
    )
    q(
        f"""call sp_post_payment(1,'split','ACH',15,'[{{"bill_id":{bid},"amount":5}},{{"bill_id":{bid2},"amount":10}}]')""",
        a,
    )
    q(
        "update MAINTENANCE_TICKET set closed_at=NULL,ticket_status='open' where ticket_id=103"
    )
    q("call sp_close_hub_ticket(103,'Complete',20)", t)
    assert (
        q(
            "select count(*) from AUDIT_LOG_ENTRY where performed_by_user_id=51 and action_verb='UPDATE'"
        )[0][0]
        > 0
    )
    q("call sp_validate_integrity()")
    print("PASS", flush=True)


verify()
