# Operating the database

## Access and transaction boundaries

The database login supplies the user identity. v_my_permissions checks active account status, current building assignment, matching organization membership where applicable and the permission catalog. The two classroom principals are bound to user IDs 1 and 51 by name. The global reporting login is for a trusted analyst. A SQL login is different from an application session. Revoking a session marks its token invalid. It does not disconnect the authenticated MySQL client. The API validates each session, sets @actor on its own connection and uses web_actor() under the dedicated shems_web login. Never provide this login to end users.

Run transaction-owning procedures on a connection with no open transaction. Each procedure that writes multiple tables commits on success and rolls back on error. Never let untrusted callers submit SQL as widget configuration. The database stores widget text without executing it.

| Procedure | Purpose and inputs |
|---|---|
| sp_open_session | Supply a 64-character hexadecimal digest of a fresh application token, client IP and user agent. Returns a session ID with an eight-hour lifetime. |
| sp_revoke_session | Revoke an owned session by ID. v_session_state reflects revocation, account status and expiry. |
| sp_heartbeat | Record the current time for an authorized hub. v_asset_state uses a five-minute timeout. Historical gateways initially appear offline. |
| sp_manual_command | Pass a device ID, supported command and JSON payload. Queues the command with its manual source. A worker records actual execution separately. |
| sp_ingest_sample | Pass sensor ID, local sample timestamp, battery percentage and a JSON array of metric/value pairs. Unsupported or duplicate metrics roll back the group. An out-of-range value raises an immediate incident. Repeat breaches of the same policy inside the evaluation window are suppressed. |
| sp_close_hub_ticket | Pass ticket ID, work description and minutes. Closes an accessible open gateway ticket with an attributed maintenance log. |
| sp_issue_bill | Pass account ID, first day of a month and tax rule ID. Requires primary readings and a single active full-month subscription. Returns the bill ID. |
| sp_post_payment | Pass account ID, unique receipt reference, payment method, amount and an array of bill allocations. Serializes by account and rejects incorrect totals and excess balances. |
| sp_validate_integrity | Administrative check for missing mandatory children, conflicting subtypes, incomplete payments and site mismatches. Rolls back the current transaction on a detected violation. |

For example, on a disposable seed as shems_app the following calls create new data.

```sql
CALL sp_heartbeat(301);
CALL sp_manual_command(1010, 'off', '{}');
CALL sp_ingest_sample(501,'2026-03-02 10:00:00',60,
 '[{"metric":"temperature_c","value":37},{"metric":"humidity_pct","value":65}]');
```

For a payment use an actual outstanding bill from v_my_bills and never exceed balance_due. The allocation argument has the form `[{"bill_id":123,"amount":5.00}]`. The seed may already have settled that example ID. See tools/regression.py for tested billing and split-payment transactions.

## Integrity and administrative imports

Foreign keys restrict deletes and cascade key updates. Checks enforce domains. Triggers guard disjoint subtypes, mandatory child removal, ownership, tariff dates, immutable payments, site consistency and posted invoice amounts. Changes to master and transaction data are audited with the database login, connection, object and action. Bulk measurements are excluded. The seed is loaded before the triggers and contains simulated history. The audit target ID refers to the first key component for composite records.

MySQL cannot defer a parent-child requirement until commit. Operational accounts have no direct base-table writes. Administrators must create a parent and its dependent rows in one explicit transaction. Use START TRANSACTION, perform the inserts, run docs/check_integrity.sql on that same connection for diagnostics, then CALL sp_validate_integrity() before COMMIT. Roll back on any error. Avoid DDL during the transaction. A privileged administrator can bypass this process. The SQL is intended for controlled imports, without concurrent structural changes.

## Billing assumptions

Money settles in cents. Each quantity times unit price rounds to cents before summation. The sample percentage rate of 0.05 means 5%. Only completed allocations count. Partial and overdue are independent states. No export credit is assumed. Interval imports are priced using cumulative tiers or non-overlapping time bands. The sample window boundaries are inclusive at the start and exclusive at the end.

Billing accepts annual or winter, spring, summer and autumn bands by site-local calendar month. Winter starts in December. Day types are all, weekday and weekend. The demand charge uses the highest measured kW in each band. A single selected percentage or fixed fee applies per bill. Subscription and readings must cover the chosen plan. The procedure checks each recorded interval for unique band coverage. It does not know how many samples the utility should have sent. Confirm completeness before billing.

Register timestamps are site-local. The web API converts timestamp inputs with offsets and accepts local civil times without offsets. Sessions and worker schedules use UTC. Rule schedules and quiet hours use site time. Repeated civil timestamps during daylight saving changes need distinct upstream intervals. Use the worker for simulated commands and firmware jobs, inbox delivery, on-call dispatch and scheduled reports.

## Backup and recovery

Use a protected directory outside this project. Schedule the following backup via a trusted host scheduler, for example nightly and before migrations. Use a configured MySQL login path for unattended runs. Retain multiple copies off the database host. The dump includes authentication digests and personal fields.

```sh
mysqldump -u root -p --single-transaction --routines --triggers --events --no-tablespaces --set-gtid-purged=OFF --databases smart_home_energy_management > shems_backup.sql
```

Avoid schema changes while backing up. Test restoration on a separate, empty MySQL 8.0 server. Ensure definers exist on the destination. The dump does not include server accounts. The demo grant script resets privileges for the three named accounts. For non-demo installations restore managed credentials and grants separately.

```sh
mysql -u root -p < shems_backup.sql
mysql -u root -p < sql/05_users.sql
mysql -u root -p < docs/check_integrity.sql
```

Compare the restored counts with the backup source. Run docs/verify_seed.sql only when restoring the unmodified classroom seed. Never restore an untrusted dump or overwrite a live schema as a test.
