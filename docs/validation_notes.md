# Verification on MySQL Community Server 8.0.46

The server ran locally on Linux. The MySQL client executed the numbered setup files in order. PyMySQL checked results and permission failures. Tests used strict mode. No unexpected SQL errors remained. Docker itself was unavailable.

## What was tested

- Initial install, repeat setup on an existing demo, then 99 followed by 01–05. Scripts 01 and 99 are destructive. The seed is designed to run after 01.
- A single-transaction mysqldump with routines, events and triggers. The test removed the schema and demo logins, restored the dump, reapplied 05, and repeated the checks and write exercises.
- The independent count comparison found 102 populated tables and 21,836 base rows. The 135 foreign-key checks and the derived firmware reference check found no orphans. All 25 views returned data under their intended logins. The four v_my_ counts use shems_app. A standalone root connection has no assigned site.
- The catalog reported zero redundant indexes. Composite primary keys support time series. This is a functional test. It does not benchmark concurrent production loads.
- The seed checks reconcile metered imports, tax, payment allocations and nonnegative balances. There were 500 settled bills, 41 partially paid and 59 unpaid. Overdue state depends on the date of execution.
- Reports cannot read either hash column or delete rows. The original shems_app and shems_tech SQL logins have no direct base-table access. The private web service uses a separate trusted principal. The manager saw one building, the technician saw five and could read no bills. The technician closed a ticket with an audited work log.
- Tests opened and immediately revoked a session, rejected an invalid digest, processed a heartbeat, queued a supported manual command, recorded two simultaneous metrics and raised a threshold alert. Other-site requests were denied.
- Billing tests assessed 700 kWh at two tiers for $107.15 including tax. A second month with 300 daytime and 100 off-peak kWh cost $78.75. Single and split payments succeeded. Mismatched totals, excessive allocations and overlapping subscriptions failed.
- A test created an incomplete role inside an administrator transaction. The integrity procedure rolled back that transaction. Invalid subtypes, destructive child removals, cross-site wiring, negative energy, invalid goal dates, invalid statuses, audit changes and unsupported metrics were rejected.
- The generator reproduced the seed byte for byte. SHA-256 is `ace9ce211f1c7c6cb940008abd0c469f7da9228c80e6b932f36b2b77cd6b81e9`.

## Web integration

The final catalog comparison checked 102 tables, 499 columns, all primary keys in order and 135 physical foreign keys. The regression runs against a disposable database. An administrator cannot delete a referenced release. The web login is denied direct release deletion. The asset model is immutable. A version on another model cannot be used for this job.

I exercised 36 report endpoints, live login, logout, role assignment, site creation with required children, devices, commands, incident handling, policy suppression, a four-thread sample ingestion test, time-zone conversion, partial payment, excessive payment rejection, seasonal weekday demand billing, calibration, jobs, group and scene execution, scheduled report snapshots, PDF rendering, profile changes and read restrictions. Local HTTP responses verified channel dispatch. Browser checks covered sign-in, main navigation, goal creation and reloading the app. See application_test.log and mysql_test.log. Fresh-seed counts follow below.

## Limits of evidence

Tests use simulated assets and classroom accounts. Neither Docker nor a live external provider was used. A functioning local backup and restore validates the script and data, not continuous deployment. Not every possible administrative record, cron schedule, time-zone transition or device was tested. The isolated SQL regression and the application tests each require a clean rebuild. The app tests and browser tests write persistent records.

## Views

| Object | Measured rows |
|---|---:|
| `account_bill_summary` | 600 |
| `device_activity` | 2,678 |
| `v_alert_state` | 200 |
| `v_asset_state` | 460 |
| `v_bill_amounts` | 600 |
| `v_bill_lines` | 1,698 |
| `v_building_floors` | 50 |
| `v_charge_timing` | 600 |
| `v_command_timing` | 600 |
| `v_device_energy_by_building` | 160 |
| `v_device_reading_detail` | 2,678 |
| `v_event_timing` | 12 |
| `v_goal_state` | 50 |
| `v_grid_flow` | 1,200 |
| `v_hourly_building_device_energy` | 2,665 |
| `v_monthly_bill_summary` | 600 |
| `v_my_bills` | 12 |
| `v_my_grid` | 24 |
| `v_my_hub_tickets` | 2 |
| `v_my_permissions` | 3 |
| `v_sensor_observations` | 1,200 |
| `v_session_state` | 996 |
| `v_tariff_bands` | 6 |
| `v_ticket_timing` | 100 |
| `v_warranty_state` | 157 |


## Base tables

| Object | Measured rows |
|---|---:|
| `ALERT` | 200 |
| `ALERT_ACKNOWLEDGMENT` | 200 |
| `ALERT_DELIVERY_LOG` | 200 |
| `AUDIT_LOG_ENTRY` | 2,316 |
| `AUTOMATION_RULE` | 50 |
| `BATTERY_STORAGE` | 50 |
| `BILL_LINE_ITEM` | 1,698 |
| `BILL_TAX_APPLICATION` | 600 |
| `BUILDING` | 50 |
| `BUILDING_ORGANIZATION` | 50 |
| `CALIBRATION_RECORD` | 50 |
| `CIRCUIT` | 160 |
| `COMMERCIAL_BUILDING` | 10 |
| `CONTROL_COMMAND` | 600 |
| `DASHBOARD` | 50 |
| `DASHBOARD_BUILDING` | 50 |
| `DASHBOARD_WIDGET` | 50 |
| `DEMAND_RESPONSE_EVENT` | 12 |
| `DEMAND_RESPONSE_PROGRAM` | 3 |
| `DEVICE_GROUP` | 50 |
| `DEVICE_GROUP_MEMBER` | 160 |
| `DEVICE_READING` | 2,678 |
| `DR_COMMAND` | 171 |
| `DR_ENROLLMENT` | 50 |
| `DR_EVENT_PARTICIPATION` | 171 |
| `ELECTRICAL_PANEL` | 50 |
| `ENERGY_GOAL` | 50 |
| `ENVIRONMENTAL_SENSOR` | 50 |
| `ENVIRONMENTAL_SENSOR_METRIC` | 100 |
| `EQUIPMENT_MODEL` | 12 |
| `ESCALATION_POLICY` | 1 |
| `ESCALATION_STEP` | 2 |
| `EV_CHARGER` | 50 |
| `EV_CHARGING_SESSION` | 600 |
| `FAULT_ALERT` | 100 |
| `FIRMWARE_RELEASE` | 12 |
| `FIRMWARE_UPDATE_JOB` | 50 |
| `FLOOR` | 50 |
| `GATEWAY_HUB` | 50 |
| `GENERATION_READING` | 600 |
| `HARDWARE_ASSET` | 460 |
| `HVAC_DEVICE` | 50 |
| `INVERTER` | 50 |
| `MAINTENANCE_LOG` | 100 |
| `MAINTENANCE_TICKET` | 100 |
| `MAINTENANCE_TICKET_ALERT` | 100 |
| `MAINTENANCE_TICKET_USER` | 100 |
| `MANUAL_COMMAND` | 115 |
| `MANUFACTURER` | 4 |
| `METER_READING` | 1,200 |
| `MONITORED_ENTITY` | 720 |
| `MONTHLY_BILL` | 600 |
| `NOTIFICATION_CHANNEL` | 100 |
| `ORGANIZATION` | 10 |
| `OVERRIDE_SUSPENDED_RULE` | 50 |
| `PAYMENT` | 570 |
| `PAYMENT_BILL_ALLOCATION` | 541 |
| `PERMISSION` | 3 |
| `REPORT_BUILDING_SCOPE` | 50 |
| `REPORT_SCHEDULE` | 50 |
| `REPORT_SCHEDULE_RECIPIENT` | 50 |
| `RESIDENTIAL_BUILDING` | 40 |
| `ROLE` | 3 |
| `ROLE_PERMISSION` | 6 |
| `RULE_ACTION` | 50 |
| `RULE_ACTION_DEVICE` | 50 |
| `RULE_COMMAND` | 157 |
| `RULE_CONDITION` | 50 |
| `RULE_TRIGGER` | 50 |
| `SAVED_REPORT_DEFINITION` | 50 |
| `SCENE` | 50 |
| `SCENE_COMMAND` | 157 |
| `SCENE_DEVICE_SETTING` | 160 |
| `SCHEDULE_OVERRIDE` | 50 |
| `SENSOR_READING` | 1,200 |
| `SENSOR_SAMPLE` | 600 |
| `SMART_APPLIANCE` | 60 |
| `SMART_DEVICE` | 160 |
| `SMART_DEVICE_CIRCUIT` | 160 |
| `SMART_DEVICE_GATEWAY_HUB` | 160 |
| `SMART_DEVICE_MODEL` | 6 |
| `SMART_DEVICE_MODEL_COMMAND` | 12 |
| `SOLAR_ARRAY` | 50 |
| `SPACE` | 50 |
| `TARIFF_PLAN` | 6 |
| `TARIFF_SUBSCRIPTION` | 50 |
| `TARIFF_TIER` | 6 |
| `TAX_OR_FEE_RULE` | 1 |
| `THRESHOLD_ALERT` | 100 |
| `THRESHOLD_POLICY` | 50 |
| `THRESHOLD_POLICY_ESCALATION_POLICY` | 50 |
| `TIME_OF_USE_WINDOW` | 9 |
| `USER` | 100 |
| `USER_BUILDING_ROLE` | 150 |
| `USER_ORG_MEMBERSHIP` | 98 |
| `USER_PHONE` | 100 |
| `USER_SESSION` | 996 |
| `UTILITY_ACCOUNT` | 50 |
| `UTILITY_METER` | 50 |
| `UTILITY_METER_UTILITY_ACCOUNT` | 50 |
| `UTILITY_PROVIDER` | 3 |
| `WARRANTY` | 157 |

