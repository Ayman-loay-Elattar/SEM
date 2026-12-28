# SHEMS • Smart Home Energy Management System

Open the original dashboard with MySQL-backed sign-in, reporting, site controls and a separate worker for scheduled actions. All business records use the same database. For verification status and deployment limits see docs/validation_notes.md. Use this as a local college demonstration.

**Fresh installation only.** The database name is smart_home_energy_management. Script 01 drops any existing database of this name. Script 99 also drops the four demo SQL principals. Export earlier work first. Previous in-memory operations and SQLite signups are not imported. Do not point these scripts at a shared server.

## Start with Docker Desktop

Open a terminal in the extracted folder containing docker-compose.yml. Use a new project name to avoid reusing a previous demo volume.

~~~sh
docker compose -p shemsfinal up --build -d
docker compose -p shemsfinal ps
docker compose -p shemsfinal logs -f web worker
~~~

Wait for the first database initialization to finish. Press Ctrl+C to leave the log view. Open http://127.0.0.1:8000 and check http://127.0.0.1:8000/api/health for MySQL 8.0 and 102 tables. Use http://127.0.0.1:8000/docs for the API. The web server binds to the local host via port mapping. FastAPI, the worker, MySQL 8.0 and a daily backup job are separate services. Leave ports 3306 and 8000 available.

Stop with `docker compose -p shemsfinal down`. This preserves data. To intentionally erase this project's volume, use `docker compose -p shemsfinal down -v` and start again. Initialization scripts run only for an empty volume. Existing SQL dumps in backups/ survive a volume reset.

## Web logins

| Login | Password | Access |
|---|---|---|
| shems_app | Manager-Local-26! | Site 1 manager. Start here. |
| shems_tech | Repair-Local-26! | Five sites, incidents and maintenance |
| shems_readonly | Viewer-Local-26! | Assigned reporting, no bills or device writes |
| platform | Admin-Local-26! | Platform record editor in Operations. Site scope is separate. |

Use the profile menu at the bottom left to sign out. New accounts use their email and phone number. They start without a site. The site manager can grant access via Operations → Assign using the numeric user ID, building, role ID and optional expiry. The platform user can look up user IDs under Records → USER. Seed role IDs are 1 manager, 2 technician and 3 viewer. Signing up cannot select a privileged role.

**Local classroom credentials are public.** The demo buttons fill sample passwords. Do not expose this setup on a public network. Rotate all example credentials and seed hashes, remove the buttons, configure TLS and keep the trusted service login private before using real data. The platform operator is explicitly designated by PLATFORM_USER_ID, default 98. Roles and site assignments govern ordinary operations.

## Start without Docker

Use Python 3.12 and MySQL Community Server 8.0.46 or a compatible recent MySQL 8.0 release. On Windows, run the following in Command Prompt inside this directory. The database administrator runs the five setup commands once. Use mysql.exe from the MySQL bin directory if mysql is missing from PATH.

~~~bat
mysql -u root -p < sql/01_schema.sql
mysql -u root -p < sql/02_seed.sql
mysql -u root -p < sql/03_views.sql
mysql -u root -p < sql/04_routines.sql
mysql -u root -p < sql/05_users.sql
py -3.12 -m venv .venv
.venv\Scripts\python -m pip install -r requirements.txt
.venv\Scripts\python -m uvicorn app:app --host 127.0.0.1 --port 8000
~~~

Keep that terminal open. In another terminal in this directory run the worker.

~~~bat
.venv\Scripts\python worker.py
~~~

On Linux or macOS use the same mysql commands, create the environment with python3.12 -m venv .venv and substitute .venv/bin/python for the Windows interpreter. For a non-default server set DB_HOST, DB_PORT and DB_PASSWORD in both terminals. Changing DB_PASSWORD also requires changing the shems_web account on the server. The worker runs every 12 seconds. Stop both processes with Ctrl+C. For manual installation schedule tools/backup.sh with ONCE=1 on a Unix host or schedule the equivalent mysqldump in docs/operations.md.

## Demonstrate the integration

1. Log in as shems_app. The date defaults to the last grid reading. Seed history spans 2025. Sparse readings are intentional. A missing sample displays as a gap or a dash. It is never extrapolated into whole-day consumption.
2. In Devices register a device named Demo pump. Choose the existing utility room, model 7 and General. Open the device and press On. Wait for the worker and refresh. Look at Reports → Commands using a date range that includes today.
3. In Operations → Goal, choose site 1 and enter an import target with start and end dates. Open Reports → Goals. Reload the application. The goal remains.
4. In Operations → Sensor use sensor 501, a new time, battery 90 and the supplied temperature metric with a value above 28. Check Alerts. Acknowledge the incident, inspect severity, then resolve it separately.
5. To confirm the same records in MySQL, sign into the reporting account shown below and run these queries.

~~~sql
USE smart_home_energy_management;
SELECT d.target_id, m.name, d.space_id
FROM SMART_DEVICE d JOIN MONITORED_ENTITY m USING(target_id)
WHERE m.name='Demo pump';
SELECT * FROM v_command_timing ORDER BY command_id DESC LIMIT 5;
SELECT * FROM v_goal_state ORDER BY goal_id DESC LIMIT 5;
SELECT * FROM v_sensor_observations WHERE sensor_id=501 ORDER BY sampled_at DESC LIMIT 5;
SELECT * FROM v_alert_state ORDER BY alert_id DESC LIMIT 5;
~~~

## SQL connections

Host 127.0.0.1, port 3306, database smart_home_energy_management. SQL and web passwords differ.

| SQL principal | Demo password | Purpose |
|---|---|---|
| shems_readonly | ChangeMe_SHEMS_Read_2026! | Trusted cross-site reporting with credential fields excluded |
| shems_app | ChangeMe_SHEMS_App_2026! | Site 1 views and procedures |
| shems_tech | ChangeMe_SHEMS_Tech_2026! | Assigned-site service procedures |
| shems_web | Classroom_Web_2026! | Private API and worker only. Can write application tables. |

The Docker bootstrap password defaults to LocalRoot_OnlyChange! and can be overridden through MYSQL_ROOT_PASSWORD before first start. The application never connects as root.

- CLI — mysql -h127.0.0.1 -P3306 -u shems_readonly -p smart_home_energy_management
- JDBC — jdbc:mysql://127.0.0.1:3306/smart_home_energy_management
- URI — mysql://shems_readonly:ChangeMe_SHEMS_Read_2026!@127.0.0.1:3306/smart_home_energy_management

## Supporting material

- [Requirements and implementation guide](docs/coverage.md) explains which workflows use dedicated screens, platform forms, jobs and external services.
- [Original requirements](docs/Requirements.pdf), [ERD](docs/SHEMS_Chen-ERD_A3_6.pdf), [pre-normalization mapping](docs/SHEMS_Mapping_6_A3.pdf), [normalization](docs/SHEMS_Normalization_Mapping_99.pdf), [schema](docs/Schema.pdf) and [data dictionary](docs/Data_dictionary.pdf).
- [View reference](docs/views_reference.md), [operations and recovery](docs/operations.md), [test results and row counts](docs/validation_notes.md), [SQL log](docs/mysql_test.log) and [integration log](docs/application_test.log).
- The final database has 102 tables, 499 columns, 135 foreign keys and 25 views. The firmware release model is derived through the asset. The 99-relation diagram deliberately retains the pre-normalization dependencies.

## Repeat verification

Install tools/test_requirements.txt with pip in the same environment. Run python tools/verify_schema.py against the live catalog. The command checks every table, column set, ordered primary key and foreign key. Run docs/check_integrity.sql for post-write integrity. Use docs/verify_seed.sql and docs/test_queries.sql against a fresh seed. Recreate the deterministic seed with Python 3.12, tools/requirements.txt and python tools/generate_seed.py. Regeneration overwrites sql/02_seed.sql and docs/expected_row_counts.json.

The following tests write to a disposable database. Stop the worker and never run on valuable records.

1. On a fresh seed, set SHEMS_ADMIN_PASSWORD, optionally SHEMS_ADMIN and SHEMS_PORT, and run python tools/regression.py --modify-demo. This verifies all views, counts, authorization and rejected writes.
2. Rebuild 01–05 again. Set DB_PORT if needed. Run python check.py, python exercise.py, then python verify.py once each, in this order. Keep NOTIFY_URL unset. These test accounts, reports, connected operations, concurrent readings, time-of-use billing, notifications with a local test receiver, release guards and scheduling.
3. For a browser smoke test, start the API, install Playwright and its Chromium binary, and run python tools/browser_test.py. CHROMIUM_PATH may select an existing Chromium executable. The test creates a goal and writes home.png.
