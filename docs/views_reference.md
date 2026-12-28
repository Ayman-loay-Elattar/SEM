# View reference

Run examples in smart_home_energy_management. The four v_my_ views depend on the connected MySQL login. Use shems_app to reproduce their validation counts. Use shems_readonly for all other examples.

## v_device_reading_detail

Device readings joined to device, room, building, and asset identifiers for operational drill-down.

Columns in output order — device_id, serial_number, device_name, building_id, city, space_code, space_type, recorded_at, power_watts, energy_kwh, device_status_snapshot

```sql
SELECT * FROM v_device_reading_detail LIMIT 5;
```

## v_hourly_building_device_energy

Hourly device energy and average load, grouped by building and timestamp hour.

Columns in output order — building_id, city, hour_start, reporting_devices, energy_kwh, avg_power_watts

```sql
SELECT * FROM v_hourly_building_device_energy LIMIT 5;
```

## v_device_energy_by_building

Device usage ranking within each building over all stored readings.

Columns in output order — building_id, city, device_id, device_name, total_energy_kwh, reading_count

```sql
SELECT * FROM v_device_energy_by_building LIMIT 5;
```

## v_bill_amounts

Billing rollup showing line subtotal, applied tax, allocated payments, and outstanding balance.

Columns in output order — bill_id, building_id, utility_account_id, account_number, period_start_date, period_end_date, due_date, period_days, total_energy_kwh, subtotal, tax_total, total_due, paid_total, balance_due

```sql
SELECT * FROM v_bill_amounts LIMIT 5;
```

## v_monthly_bill_summary

Settlement and delinquency are independent so a partial bill can be overdue.

Columns in output order — bill_id, building_id, utility_account_id, account_number, period_start_date, period_end_date, due_date, period_days, total_energy_kwh, subtotal, tax_total, total_due, paid_total, balance_due, payment_status, is_overdue

```sql
SELECT * FROM v_monthly_bill_summary LIMIT 5;
```

## device_activity

Short alias for device activity.

Columns in output order — device_id, serial_number, device_name, building_id, city, space_code, space_type, recorded_at, power_watts, energy_kwh, device_status_snapshot

```sql
SELECT * FROM device_activity LIMIT 5;
```

## account_bill_summary

Short alias for account billing.

Columns in output order — bill_id, building_id, utility_account_id, account_number, period_start_date, period_end_date, due_date, period_days, total_energy_kwh, subtotal, tax_total, total_due, paid_total, balance_due, payment_status, is_overdue

```sql
SELECT * FROM account_bill_summary LIMIT 5;
```

## v_building_floors

Number of levels at each site.

Columns in output order — building_id, floor_count

```sql
SELECT * FROM v_building_floors LIMIT 5;
```

## v_alert_state

Elapsed incident time and absolute distance past the breached limit.

Columns in output order — alert_id, alert_code, severity, triggered_at, resolved_at, alert_status, duration_minutes, excess_amount, target_id

```sql
SELECT * FROM v_alert_state LIMIT 5;
```

## v_tariff_bands

Lower tier boundary equals the previous cumulative maximum.

Columns in output order — tariff_id, tier_number, max_kwh, rate_per_kwh, min_kwh

```sql
SELECT * FROM v_tariff_bands LIMIT 5;
```

## v_bill_lines

Assessed line amounts using cent rounding.

Columns in output order — bill_id, line_number, charge_category, description, quantity, unit_rate, line_amount

```sql
SELECT * FROM v_bill_lines LIMIT 5;
```

## v_command_timing

Command execution delay in milliseconds.

Columns in output order — command_id, command_type, payload, issued_at, executed_at, execution_status, device_id, latency_ms

```sql
SELECT * FROM v_command_timing LIMIT 5;
```

## v_event_timing

Requested duration per demand event.

Columns in output order — dr_event_id, event_start, event_end, requested_reduction_kw, event_status, dr_program_id, duration_hours

```sql
SELECT * FROM v_event_timing LIMIT 5;
```

## v_warranty_state

Coverage through the end date.

Columns in output order — warranty_id, provider_name, policy_number, start_date, end_date, coverage_terms, asset_id, is_expired

```sql
SELECT * FROM v_warranty_state LIMIT 5;
```

## v_asset_state

Installed age and hub connectivity with a five-minute heartbeat timeout.

Columns in output order — target_id, serial_number, age_days, connection_status

```sql
SELECT * FROM v_asset_state LIMIT 5;
```

## v_ticket_timing

Time to closure, left null for open tickets.

Columns in output order — ticket_id, ticket_number, issue_summary, priority, ticket_status, opened_at, closed_at, asset_id, resolution_hours

```sql
SELECT * FROM v_ticket_timing LIMIT 5;
```

## v_grid_flow

Signed grid transfer per register observation.

Columns in output order — building_id, meter_id, reading_timestamp, import_kwh, export_kwh, peak_demand_kw, reading_source, net_kwh, is_primary_billing

```sql
SELECT * FROM v_grid_flow LIMIT 5;
```

## v_charge_timing

Time connected to the charging point.

Columns in output order — charging_session_id, started_at, ended_at, target_soc_pct, energy_delivered_kwh, charger_id, duration_minutes

```sql
SELECT * FROM v_charge_timing LIMIT 5;
```

## v_goal_state

Fraction of an import or net-energy budget used. Missing measurements remain null.

Columns in output order — goal_id, building_id, metric_type, target_value, actual_kwh, progress_pct

```sql
SELECT * FROM v_goal_state LIMIT 5;
```

## v_sensor_observations

Sample battery state shared by simultaneous sensor readings.

Columns in output order — sensor_id, sampled_at, metric_type, measured_value, battery_percent

```sql
SELECT * FROM v_sensor_observations LIMIT 5;
```

## v_session_state

Exposes session validity without returning authentication material.

Columns in output order — session_id, user_id, is_valid

```sql
SELECT * FROM v_session_state LIMIT 5;
```

## v_my_permissions

Map each demo database login to its active site assignments and organization memberships.

Columns in output order — user_id, building_id, permission_code

```sql
SELECT * FROM v_my_permissions LIMIT 5;
```

## v_my_grid

Restrict register readings to the caller's authorized sites.

Columns in output order — building_id, meter_id, reading_timestamp, import_kwh, export_kwh, peak_demand_kw, reading_source, net_kwh, is_primary_billing

```sql
SELECT * FROM v_my_grid LIMIT 5;
```

## v_my_bills

Restrict invoice access to site managers.

Columns in output order — bill_id, building_id, utility_account_id, account_number, period_start_date, period_end_date, due_date, period_days, total_energy_kwh, subtotal, tax_total, total_due, paid_total, balance_due, payment_status, is_overdue

```sql
SELECT * FROM v_my_bills LIMIT 5;
```

## v_my_hub_tickets

Maintenance queue for gateway faults within the caller's authorized sites.

Columns in output order — building_id, ticket_id, ticket_number, issue_summary, priority, ticket_status, opened_at, closed_at, asset_id, resolution_hours

```sql
SELECT * FROM v_my_hub_tickets LIMIT 5;
```
