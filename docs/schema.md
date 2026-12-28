# Relational schema

Each relation lists all attributes in DDL order. PK and FK entries show ordered key groups. See data_dictionary.md for unique constraints, checks, types and indexes.

## 01  Access and organization

### ORGANIZATION

org_id, org_name, tax_id, industry_type, billing_email, website

- PK (org_id)

### ROLE

role_id, role_name, description, is_system_default

- PK (role_id)

### PERMISSION

permission_id, permission_code, resource_scope, action_type

- PK (permission_id)

### USER

user_id, full_name, email, password_hash, account_status, preferred_language, created_at

- PK (user_id)

### USER_PHONE

user_id, phone_number

- PK (user_id, phone_number)
- FK (user_id) → USER (user_id)

### USER_ORG_MEMBERSHIP

user_id, org_id, role_id, joined_at, job_title

- PK (user_id, org_id, role_id, joined_at)
- FK (user_id) → USER (user_id)
- FK (org_id) → ORGANIZATION (org_id)
- FK (role_id) → ROLE (role_id)

### USER_BUILDING_ROLE

user_id, building_id, role_id, assigned_at, expires_at

- PK (user_id, building_id, role_id, assigned_at)
- FK (user_id) → USER (user_id)
- FK (building_id) → BUILDING (target_id)
- FK (role_id) → ROLE (role_id)

### ROLE_PERMISSION

role_id, permission_id

- PK (role_id, permission_id)
- FK (role_id) → ROLE (role_id)
- FK (permission_id) → PERMISSION (permission_id)

## 02  Sessions and dashboards

### AUDIT_LOG_ENTRY

audit_id, action_verb, target_entity_type, target_entity_id, occurred_at, change_payload, performed_by_user_id

- PK (audit_id)
- FK (performed_by_user_id) → USER (user_id)

### USER_SESSION

session_id, token_hash, ip_address, user_agent, issued_at, expires_at, revoked_at, user_id

- PK (session_id)
- FK (user_id) → USER (user_id)

### NOTIFICATION_CHANNEL

user_id, channel_seq, channel_type, destination_address, is_verified, quiet_hours_start, quiet_hours_end

- PK (user_id, channel_seq)
- FK (user_id) → USER (user_id)

### DASHBOARD

dashboard_id, dashboard_name, is_shared, created_at, owner_user_id

- PK (dashboard_id)
- FK (owner_user_id) → USER (user_id)

### DASHBOARD_WIDGET

dashboard_id, widget_seq, widget_title, chart_type, metric_query, refresh_interval_sec, grid_position

- PK (dashboard_id, widget_seq)
- FK (dashboard_id) → DASHBOARD (dashboard_id)

### DASHBOARD_BUILDING

dashboard_id, building_id

- PK (dashboard_id)
- FK (dashboard_id) → DASHBOARD (dashboard_id)
- FK (building_id) → BUILDING (target_id)

## 03  Scheduled analytics

### SAVED_REPORT_DEFINITION

report_def_id, report_name, report_type, filter_criteria_json, time_granularity, top_n_limit, created_at, created_by_user_id

- PK (report_def_id)
- FK (created_by_user_id) → USER (user_id)

### REPORT_SCHEDULE

report_schedule_id, cron_expression, output_format, is_active, last_run_at, report_def_id

- PK (report_schedule_id)
- FK (report_def_id) → SAVED_REPORT_DEFINITION (report_def_id)

### REPORT_SCHEDULE_RECIPIENT

report_schedule_id, recipient_user_id, subscribed_at

- PK (report_schedule_id, recipient_user_id)
- FK (report_schedule_id) → REPORT_SCHEDULE (report_schedule_id)
- FK (recipient_user_id) → USER (user_id)

### REPORT_BUILDING_SCOPE

report_def_id, building_id

- PK (report_def_id, building_id)
- FK (report_def_id) → SAVED_REPORT_DEFINITION (report_def_id)
- FK (building_id) → BUILDING (target_id)

## 04  Buildings and space

### MONITORED_ENTITY

target_id, name

- PK (target_id)

### BUILDING

target_id, street_address, city, postal_code, country, latitude, longitude, time_zone, gross_area_sqm, year_built

- PK (target_id)
- FK (target_id) → MONITORED_ENTITY (target_id)

### RESIDENTIAL_BUILDING

target_id, dwelling_type, occupant_count

- PK (target_id)
- FK (target_id) → BUILDING (target_id)

### COMMERCIAL_BUILDING

target_id, commercial_category, operating_hours_start, operating_hours_end, target_energy_star_score

- PK (target_id)
- FK (target_id) → BUILDING (target_id)

### FLOOR

building_id, floor_number, floor_label, area_sqm

- PK (building_id, floor_number)
- FK (building_id) → BUILDING (target_id)

### SPACE

target_id, space_code, space_type, area_sqm, occupancy_capacity, target_temp_c, building_id, floor_number

- PK (target_id)
- FK (building_id, floor_number) → FLOOR (building_id, floor_number)
- FK (target_id) → MONITORED_ENTITY (target_id)

### BUILDING_ORGANIZATION

target_id, org_id

- PK (target_id)
- FK (target_id) → BUILDING (target_id)
- FK (org_id) → ORGANIZATION (org_id)

## 05  Distribution and escalation

### ELECTRICAL_PANEL

target_id, rated_amperage, voltage_rating, phase_type, location_note, building_id

- PK (target_id)
- FK (target_id) → HARDWARE_ASSET (target_id)
- FK (building_id) → BUILDING (target_id)

### CIRCUIT

target_id, breaker_slot, breaker_amps, circuit_type, is_critical_load, panel_id

- PK (target_id)
- FK (target_id) → MONITORED_ENTITY (target_id)
- FK (panel_id) → ELECTRICAL_PANEL (target_id)

### ESCALATION_POLICY

escalation_policy_id, policy_name, repeat_interval_min

- PK (escalation_policy_id)

### ESCALATION_STEP

escalation_policy_id, step_number, wait_minutes, notify_method, notify_role_id

- PK (escalation_policy_id, step_number)
- FK (escalation_policy_id) → ESCALATION_POLICY (escalation_policy_id)
- FK (notify_role_id) → ROLE (role_id)

### THRESHOLD_POLICY

policy_id, policy_name, metric_type, upper_limit, lower_limit, evaluation_window_min, severity_level, is_active, target_id

- PK (policy_id)
- FK (target_id) → MONITORED_ENTITY (target_id)

### THRESHOLD_POLICY_ESCALATION_POLICY

policy_id, escalation_policy_id

- PK (policy_id)
- FK (policy_id) → THRESHOLD_POLICY (policy_id)
- FK (escalation_policy_id) → ESCALATION_POLICY (escalation_policy_id)

## 06  Incidents and notifications

### ALERT

alert_id, alert_code, severity, triggered_at, resolved_at

- PK (alert_id)

### FAULT_ALERT

alert_id, fault_code, diagnostics_payload, target_id

- PK (alert_id)
- FK (alert_id) → ALERT (alert_id)
- FK (target_id) → MONITORED_ENTITY (target_id)

### ALERT_DELIVERY_LOG

alert_id, delivery_seq, sent_at, delivery_status, error_message, channel_user_id, channel_seq

- PK (alert_id, delivery_seq)
- FK (channel_user_id, channel_seq) → NOTIFICATION_CHANNEL (user_id, channel_seq)
- FK (alert_id) → ALERT (alert_id)

### THRESHOLD_ALERT

alert_id, observed_value, breached_limit_value, policy_id

- PK (alert_id)
- FK (alert_id) → ALERT (alert_id)
- FK (policy_id) → THRESHOLD_POLICY (policy_id)

### ALERT_ACKNOWLEDGMENT

ack_id, ack_type, comment, acknowledged_at, snooze_until, alert_id, acknowledged_by_user_id

- PK (ack_id)
- FK (alert_id) → ALERT (alert_id)
- FK (acknowledged_by_user_id) → USER (user_id)

## 07  Utility contracts and tariffs

### UTILITY_PROVIDER

provider_id, provider_name, service_region, support_phone, website

- PK (provider_id)

### UTILITY_ACCOUNT

utility_account_id, account_number, customer_name, customer_type, contract_start_date, contract_end_date, account_status, building_id

- PK (utility_account_id)
- FK (building_id) → BUILDING (target_id)

### TARIFF_SUBSCRIPTION

utility_account_id, effective_from, effective_to, tariff_id

- PK (utility_account_id, effective_from)
- FK (utility_account_id) → UTILITY_ACCOUNT (utility_account_id)
- FK (tariff_id) → TARIFF_PLAN (tariff_id)

### TARIFF_PLAN

tariff_id, tariff_name, tariff_type, currency_code, fixed_monthly_charge, effective_from, effective_to, provider_id

- PK (tariff_id)
- FK (provider_id) → UTILITY_PROVIDER (provider_id)

### TARIFF_TIER

tariff_id, tier_number, max_kwh, rate_per_kwh

- PK (tariff_id, tier_number)
- FK (tariff_id) → TARIFF_PLAN (tariff_id)

### TIME_OF_USE_WINDOW

tariff_id, window_code, season_name, day_type, start_time, end_time, rate_per_kwh, demand_charge_per_kw

- PK (tariff_id, window_code)
- FK (tariff_id) → TARIFF_PLAN (tariff_id)

## 08  Invoices and settlement

### TAX_OR_FEE_RULE

tax_rule_id, fee_name, calculation_type, rate_or_amount, jurisdiction

- PK (tax_rule_id)

### MONTHLY_BILL

bill_id, period_start_date, period_end_date, issue_date, due_date, utility_account_id

- PK (bill_id)
- FK (utility_account_id) → UTILITY_ACCOUNT (utility_account_id)

### BILL_LINE_ITEM

bill_id, line_number, charge_category, description, quantity, unit_rate

- PK (bill_id, line_number)
- FK (bill_id) → MONTHLY_BILL (bill_id)

### PAYMENT

payment_id, payment_date, amount_paid, payment_method, transaction_ref, payment_status

- PK (payment_id)

### BILL_TAX_APPLICATION

bill_id, tax_rule_id, applied_rate, calculated_tax

- PK (bill_id, tax_rule_id)
- FK (bill_id) → MONTHLY_BILL (bill_id)
- FK (tax_rule_id) → TAX_OR_FEE_RULE (tax_rule_id)

### PAYMENT_BILL_ALLOCATION

payment_id, bill_id, allocated_amount

- PK (payment_id, bill_id)
- FK (payment_id) → PAYMENT (payment_id)
- FK (bill_id) → MONTHLY_BILL (bill_id)

## 09  Rules and overrides

### SCHEDULE_OVERRIDE

override_id, reason, start_at, end_at, override_mode, building_id

- PK (override_id)
- FK (building_id) → BUILDING (target_id)

### AUTOMATION_RULE

rule_id, rule_name, description, is_enabled, priority_order, logic_operator, cooldown_seconds, created_at, created_by_user_id

- PK (rule_id)
- FK (created_by_user_id) → USER (user_id)

### RULE_TRIGGER

rule_id, trigger_seq, trigger_type, cron_expression, event_source_type

- PK (rule_id, trigger_seq)
- FK (rule_id) → AUTOMATION_RULE (rule_id)

### RULE_CONDITION

rule_id, condition_seq, metric_name, comparison_operator, threshold_value, unit, target_id

- PK (rule_id, condition_seq)
- FK (rule_id) → AUTOMATION_RULE (rule_id)
- FK (target_id) → MONITORED_ENTITY (target_id)

### RULE_ACTION

rule_id, action_seq, command_name, command_parameters, delay_seconds

- PK (rule_id, action_seq)
- FK (rule_id) → AUTOMATION_RULE (rule_id)

### OVERRIDE_SUSPENDED_RULE

override_id, rule_id

- PK (override_id, rule_id)
- FK (override_id) → SCHEDULE_OVERRIDE (override_id)
- FK (rule_id) → AUTOMATION_RULE (rule_id)

### RULE_ACTION_DEVICE

rule_id, action_seq, device_id

- PK (rule_id, action_seq, device_id)
- FK (rule_id, action_seq) → RULE_ACTION (rule_id, action_seq)
- FK (device_id) → SMART_DEVICE (target_id)

## 10  Commands and scenes

### SCENE

scene_id, scene_name, icon_code, description

- PK (scene_id)

### CONTROL_COMMAND

command_id, command_type, payload, issued_at, executed_at, execution_status, device_id

- PK (command_id)
- FK (device_id) → SMART_DEVICE (target_id)

### SCENE_COMMAND

command_id, scene_id

- PK (command_id)
- FK (command_id) → CONTROL_COMMAND (command_id)
- FK (scene_id) → SCENE (scene_id)

### RULE_COMMAND

command_id, rule_id

- PK (command_id)
- FK (command_id) → CONTROL_COMMAND (command_id)
- FK (rule_id) → AUTOMATION_RULE (rule_id)

### MANUAL_COMMAND

command_id, issued_by_user_id

- PK (command_id)
- FK (command_id) → CONTROL_COMMAND (command_id)
- FK (issued_by_user_id) → USER (user_id)

### DR_COMMAND

command_id, dr_event_id

- PK (command_id)
- FK (command_id) → CONTROL_COMMAND (command_id)
- FK (dr_event_id) → DEMAND_RESPONSE_EVENT (dr_event_id)

### SCENE_DEVICE_SETTING

scene_id, device_id, target_state, target_value

- PK (scene_id, device_id)
- FK (scene_id) → SCENE (scene_id)
- FK (device_id) → SMART_DEVICE (target_id)

## 11  Demand response

### DEMAND_RESPONSE_EVENT

dr_event_id, event_start, event_end, requested_reduction_kw, event_status, dr_program_id

- PK (dr_event_id)
- FK (dr_program_id) → DEMAND_RESPONSE_PROGRAM (dr_program_id)

### DEMAND_RESPONSE_PROGRAM

dr_program_id, program_name, incentive_rate_per_kwh, max_events_per_year, notice_lead_time_min, provider_id

- PK (dr_program_id)
- FK (provider_id) → UTILITY_PROVIDER (provider_id)

### DR_ENROLLMENT

building_id, dr_program_id, enrolled_at, committed_reduction_kw, opt_in_status

- PK (building_id, dr_program_id, enrolled_at)
- FK (building_id) → BUILDING (target_id)
- FK (dr_program_id) → DEMAND_RESPONSE_PROGRAM (dr_program_id)

### DR_EVENT_PARTICIPATION

building_id, dr_event_id, response_status, actual_reduction_kw

- PK (building_id, dr_event_id)
- FK (building_id) → BUILDING (target_id)
- FK (dr_event_id) → DEMAND_RESPONSE_EVENT (dr_event_id)

## 12  Hardware and software

### HARDWARE_ASSET

target_id, serial_number, install_date, operational_state, model_id

- PK (target_id)
- FK (target_id) → MONITORED_ENTITY (target_id)
- FK (model_id) → EQUIPMENT_MODEL (model_id)

### MANUFACTURER

manufacturer_id, manufacturer_name, support_email, support_url, country_of_origin

- PK (manufacturer_id)

### EQUIPMENT_MODEL

model_id, model_number, spec_sheet_url, manufacturer_id

- PK (model_id)
- FK (manufacturer_id) → MANUFACTURER (manufacturer_id)

### SMART_DEVICE_MODEL

model_id, rated_power_watts, standby_power_watts, communication_protocol

- PK (model_id)
- FK (model_id) → EQUIPMENT_MODEL (model_id)

### SMART_DEVICE_MODEL_COMMAND

model_id, supported_command

- PK (model_id, supported_command)
- FK (model_id) → SMART_DEVICE_MODEL (model_id)

### FIRMWARE_RELEASE

model_id, version_number, release_date, checksum_sha256, release_notes, is_mandatory

- PK (model_id, version_number)
- FK (model_id) → EQUIPMENT_MODEL (model_id)

### FIRMWARE_UPDATE_JOB

update_job_id, scheduled_at, started_at, completed_at, job_status, failure_reason, firmware_version_number, asset_id

- PK (update_job_id)
- FK (asset_id) → HARDWARE_ASSET (target_id)
- Release checked by asset model and firmware version (triggers)

## 13  Device types and connections

### GATEWAY_HUB

target_id, mac_address, local_ip, last_heartbeat_at, space_id

- PK (target_id)
- FK (target_id) → HARDWARE_ASSET (target_id)
- FK (space_id) → SPACE (target_id)

### SMART_DEVICE

target_id, is_controllable, space_id

- PK (target_id)
- FK (target_id) → HARDWARE_ASSET (target_id)
- FK (space_id) → SPACE (target_id)

### HVAC_DEVICE

target_id, btu_rating, min_temp_c, max_temp_c

- PK (target_id)
- FK (target_id) → SMART_DEVICE (target_id)

### SMART_APPLIANCE

target_id, load_priority, supports_dimming, cycle_duration_min

- PK (target_id)
- FK (target_id) → SMART_DEVICE (target_id)

### EV_CHARGER

target_id, connector_type, max_charge_kw, supports_v2g

- PK (target_id)
- FK (target_id) → SMART_DEVICE (target_id)

### SMART_DEVICE_CIRCUIT

target_id, circuit_id

- PK (target_id)
- FK (target_id) → SMART_DEVICE (target_id)
- FK (circuit_id) → CIRCUIT (target_id)

### SMART_DEVICE_GATEWAY_HUB

target_id, gateway_id

- PK (target_id)
- FK (target_id) → SMART_DEVICE (target_id)
- FK (gateway_id) → GATEWAY_HUB (target_id)

## 14  Service and coverage

### WARRANTY

warranty_id, provider_name, policy_number, start_date, end_date, coverage_terms, asset_id

- PK (warranty_id)
- FK (asset_id) → HARDWARE_ASSET (target_id)

### MAINTENANCE_TICKET

ticket_id, ticket_number, issue_summary, priority, ticket_status, opened_at, closed_at, asset_id

- PK (ticket_id)
- FK (asset_id) → HARDWARE_ASSET (target_id)

### MAINTENANCE_LOG

ticket_id, log_seq, work_performed, logged_at, labor_minutes, parts_cost, logged_by_user_id

- PK (ticket_id, log_seq)
- FK (ticket_id) → MAINTENANCE_TICKET (ticket_id)
- FK (logged_by_user_id) → USER (user_id)

### MAINTENANCE_TICKET_ALERT

ticket_id, alert_id

- PK (ticket_id)
- FK (ticket_id) → MAINTENANCE_TICKET (ticket_id)
- FK (alert_id) → ALERT (alert_id)

### MAINTENANCE_TICKET_USER

ticket_id, assignee_user_id

- PK (ticket_id)
- FK (ticket_id) → MAINTENANCE_TICKET (ticket_id)
- FK (assignee_user_id) → USER (user_id)

## 15  Device groups and measurements

### DEVICE_GROUP

group_id, group_name, group_type, created_at

- PK (group_id)

### DEVICE_GROUP_MEMBER

group_id, device_id, added_at

- PK (group_id, device_id)
- FK (group_id) → DEVICE_GROUP (group_id)
- FK (device_id) → SMART_DEVICE (target_id)

### DEVICE_READING

device_id, recorded_at, power_watts, energy_kwh, voltage_volts, current_amps, power_factor, device_status_snapshot

- PK (device_id, recorded_at)
- FK (device_id) → SMART_DEVICE (target_id)

### EV_CHARGING_SESSION

charging_session_id, started_at, ended_at, target_soc_pct, energy_delivered_kwh, charger_id

- PK (charging_session_id)
- FK (charger_id) → EV_CHARGER (target_id)

## 16  Meters and energy targets

### UTILITY_METER

target_id, meter_type, directionality, unit_of_measure, is_primary_billing, panel_id

- PK (target_id)
- FK (target_id) → HARDWARE_ASSET (target_id)
- FK (panel_id) → ELECTRICAL_PANEL (target_id)

### CALIBRATION_RECORD

meter_id, calibration_date, certificate_number, drift_percent, technician_name, next_due_date

- PK (meter_id, calibration_date)
- FK (meter_id) → UTILITY_METER (target_id)

### METER_READING

meter_id, reading_timestamp, import_kwh, export_kwh, peak_demand_kw, reading_source

- PK (meter_id, reading_timestamp)
- FK (meter_id) → UTILITY_METER (target_id)

### ENERGY_GOAL

goal_id, goal_name, metric_type, target_value, period_start, period_end, building_id

- PK (goal_id)
- FK (building_id) → BUILDING (target_id)

### UTILITY_METER_UTILITY_ACCOUNT

target_id, utility_account_id

- PK (target_id)
- FK (target_id) → UTILITY_METER (target_id)
- FK (utility_account_id) → UTILITY_ACCOUNT (utility_account_id)

## 17  Environmental observations

### ENVIRONMENTAL_SENSOR

target_id, calibration_date, space_id

- PK (target_id)
- FK (target_id) → HARDWARE_ASSET (target_id)
- FK (space_id) → SPACE (target_id)

### ENVIRONMENTAL_SENSOR_METRIC

target_id, measured_metric

- PK (target_id, measured_metric)
- FK (target_id) → ENVIRONMENTAL_SENSOR (target_id)

### SENSOR_SAMPLE

sensor_id, sampled_at, battery_percent

- PK (sensor_id, sampled_at)
- FK (sensor_id) → ENVIRONMENTAL_SENSOR (target_id)

### SENSOR_READING

sensor_id, sampled_at, metric_type, measured_value

- PK (sensor_id, sampled_at, metric_type)
- FK (sensor_id, sampled_at) → SENSOR_SAMPLE (sensor_id, sampled_at)
- FK (sensor_id, metric_type) → ENVIRONMENTAL_SENSOR_METRIC (target_id, measured_metric)

## 18  Solar and battery storage

### SOLAR_ARRAY

array_id, array_name, rated_capacity_kw, panel_count, tilt_degrees, azimuth_degrees, commission_date, inverter_id

- PK (array_id)
- FK (inverter_id) → INVERTER (target_id)

### INVERTER

target_id, rated_output_kw, efficiency_pct, panel_id

- PK (target_id)
- FK (target_id) → HARDWARE_ASSET (target_id)
- FK (panel_id) → ELECTRICAL_PANEL (target_id)

### BATTERY_STORAGE

target_id, capacity_kwh, max_charge_kw, max_discharge_kw, min_reserve_pct, inverter_id

- PK (target_id)
- FK (target_id) → HARDWARE_ASSET (target_id)
- FK (inverter_id) → INVERTER (target_id)

### GENERATION_READING

inverter_id, measured_at, solar_energy_kwh, solar_output_kw, battery_flow_kw, battery_soc_pct, inverter_temp_c

- PK (inverter_id, measured_at)
- FK (inverter_id) → INVERTER (target_id)
