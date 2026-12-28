# Requirements and implementation guide

The numbered requirements are unchanged. This guide identifies the implementation path and its boundaries. A table name below means the platform operator uses Operations → Records. These forms enforce MySQL types, keys, authorization and integrity rules. They are intended for an administrator familiar with the schema.

## Working with related records

Sign in as platform. Use Operations → Records, select a table and choose Stage insert or Stage update. A star identifies required insert fields. Leave an auto-increment key blank on insert. For an update provide the key and changed fields. A blank input omits that field. Dates use YYYY-MM-DD and timestamps use YYYY-MM-DD HH:MM:SS. Related inserts can reference an earlier generated key as @1, @2 and so on. Select Commit changes after staging all required children. An integrity failure rolls back the batch. For example, stage a MANUFACTURER with its name and country, then EQUIPMENT_MODEL with manufacturer_id @1, model number and spec sheet URL. Some tables have mandatory children and cannot be committed alone.

Use specific operations for login accounts, session revocation, invoices and receipts. Audit events cannot be edited. The platform role can administer records across tenants. It is not a general end-user role.

## Functional requirements

| IDs | Feature and location |
|---|---|
| FR-1.01–05 | ORGANIZATION with USER_ORG_MEMBERSHIP, signup, profile and phones, Assign, USER_BUILDING_ROLE, ROLE, PERMISSION and ROLE_PERMISSION. Assigned site and membership dates are checked. |
| FR-1.06–08 | Digest-only sessions with eight-hour expiry, logout, Revoke, platform account suspension, AUDIT_LOG_ENTRY, Channel, Reports → Channels. Verify destinations administratively before delivery. |
| FR-1.09–11 | Dashboard, Widget and Schedule operations. Reports → Dashboards renders scoped widgets as tables or bar charts. The app does not execute stored SQL. Schedule stores filters, top N, recipients and cron. Results appear in Reports → Inbox. |
| FR-2.01–06 | Add site creates the selected subtype, manager assignment and an initial floor, space, panel and circuit in one transaction. The classroom defaults are a split-phase 200 A, 240 V panel and 20 A general circuit. Edit the physical values under Records. Space adds a room or a floor with its first room. Reports → Panels, Spaces and Assets identify monitored targets. |
| FR-2.07–13 | Policy, Fault, alert acknowledgment, snooze, resolution, ticket links, v_alert_state, ALERT_DELIVERY_LOG, ESCALATION_POLICY and ESCALATION_STEP. Hardware faults create tickets. Policy windows suppress duplicate alerts after immediate evaluation. |
| FR-3.01–07 | UTILITY_PROVIDER with TARIFF_PLAN, TARIFF_TIER or TIME_OF_USE_WINDOW, UTILITY_ACCOUNT with TARIFF_SUBSCRIPTION, TAX_OR_FEE_RULE and meter links. Tier minima use v_tariff_bands. |
| FR-3.08–11 | Bill uses the first day of a month, account and tax rule ID. Payment uses completed receipts with a JSON allocation list. Billing, Lines, Taxes and Payments expose historical results. Failed and pending attempts can be recorded by SQL without allocations. No gateway is contacted. |
| FR-4.01–05 | Create rule, conditions, scheduled or alert-code triggers, delayed actions, overrides, groups, scenes and command history. Extend rule children under Records. A schedule uses five-field cron, e.g. 0 21 * * *. An event value such as SENSOR_LIMIT replaces the schedule. Conditions support device watts, kWh and sensor metrics. |
| FR-4.06–08 | DEMAND_RESPONSE_PROGRAM and DEMAND_RESPONSE_EVENT, Enroll, Participate, DR command and Reports → DR. Actual reductions are supplied by the operator. |
| FR-5.01–05 | MANUFACTURER, EQUIPMENT_MODEL, SMART_DEVICE_MODEL and its commands, FIRMWARE_RELEASE, MONITORED_ENTITY, HARDWARE_ASSET and subtype. Heartbeat and asset status use a five-minute timeout. |
| FR-5.06–10 | Register device, Make group, Firmware, WARRANTY, Ticket, Work, Assignments, Repairs, Calibration and Warranty reports. Commands and firmware jobs execute against simulated equipment. |
| FR-6.01–05 | UTILITY_METER and UTILITY_METER_UTILITY_ACCOUNT, Meter, Reading, Sensor, Calibrate and report histories. For a new sensor create a monitored entity, asset, ENVIRONMENTAL_SENSOR and ENVIRONMENTAL_SENSOR_METRIC in one batch. |
| FR-6.06–09 | SOLAR_ARRAY, INVERTER, BATTERY_STORAGE, Generation, Charge, Goal, reports for measured generation, charging and budget progress. |

## Service behavior and boundaries

- BR-01–12 and BRL-01–20 span these workflows. SQL constraints, triggers and sp_validate_integrity enforce the subtype and required-child rules. Call the validator inside an administrative transaction before committing manual imports. The web batch editor calls it automatically.
- NFR-01–05 and NFR-07 use indexed histories, per-request identity, active site grants, foreign keys, role-based actions and audit records. A four-thread sample test is a smoke test. It does not establish production throughput, latency or uptime. The original SQL reporting account is intentionally trusted across sites.
- NFR-06 and NFR-10 use persistent MySQL data, a daily Compose dump and status views. Keep backups outside the application directory for real deployments. Protect them as sensitive data. Set retention and off-site copies according to local policy. No automatic purge is configured.
- NFR-08, NFR-09 and NFR-11 cover language preferences, site-local reporting, currency grouping and retained assessments. The GUI is English. New meter inputs accept local time or an explicit ISO offset. The billing procedure requires one calendar-month subscription and applies one selected jurisdictional rule per issue. Use separate rule identities when calculation methods change. Tax rules are selected by the operator.
- Section 7 reports accept building scope and dates for event histories. Inventory and open-item reports use current state. Use identical ranges and units to compare sites. Devices report sampled energy. Whole-building totals use primary register readings. A dash or absent time bucket means no observations. Rankings show only measured devices. The seed has two grid buckets and one generation total per site-month.
- Rules use site clocks. The scheduler checks approximately every 12 seconds. Report cron runs in UTC. Scope is the intersection of creator and recipient sites. Set start and end in the filter JSON for the 2025 sample. CSV or PDF snapshots are available in the recipient inbox. The worker does not backfill schedules missed while stopped.
- Notifications appear in the app inbox. To connect email, SMS or push, configure NOTIFY_URL and NOTIFY_TOKEN for a trusted HTTPS gateway. The worker posts JSON containing channel, destination and alert, with Bearer authorization. Successful HTTP delivery means gateway acceptance. The bundled test uses only a local mock receiver. Verify channel destinations and replace example addresses before enabling external routing.
- No physical drivers, payment processor or prediction model are included, consistent with section 8. The worker records simulated command completion and firmware execution. These outcomes are not proof of real hardware behavior. Savings, reductions in downtime and regulatory compliance require operational measurements beyond this demo.
