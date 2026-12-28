USE smart_home_energy_management;
-- Device readings joined to device, room, building, and asset identifiers for operational drill-down.
CREATE OR REPLACE VIEW v_device_reading_detail AS
SELECT dr.device_id, ha.serial_number, me.name AS device_name, b.target_id AS building_id, b.city,
       s.space_code, s.space_type, dr.recorded_at, dr.power_watts, dr.energy_kwh, dr.device_status_snapshot
FROM DEVICE_READING dr JOIN SMART_DEVICE sd ON sd.target_id=dr.device_id
JOIN HARDWARE_ASSET ha ON ha.target_id=sd.target_id JOIN MONITORED_ENTITY me ON me.target_id=sd.target_id
JOIN SPACE s ON s.target_id=sd.space_id JOIN BUILDING b ON b.target_id=s.building_id;

-- Hourly device energy and average load, grouped by building and timestamp hour.
CREATE OR REPLACE VIEW v_hourly_building_device_energy AS
SELECT b.target_id AS building_id, b.city, DATE_FORMAT(dr.recorded_at,'%Y-%m-%d %H:00:00') AS hour_start,
       COUNT(DISTINCT dr.device_id) AS reporting_devices, SUM(dr.energy_kwh) AS energy_kwh, AVG(dr.power_watts) AS avg_power_watts
FROM DEVICE_READING dr JOIN SMART_DEVICE sd ON sd.target_id=dr.device_id
JOIN SPACE s ON s.target_id=sd.space_id JOIN BUILDING b ON b.target_id=s.building_id
GROUP BY b.target_id,b.city,DATE_FORMAT(dr.recorded_at,'%Y-%m-%d %H:00:00');

-- Device usage ranking within each building over all stored readings.
CREATE OR REPLACE VIEW v_device_energy_by_building AS
SELECT b.target_id AS building_id,b.city,sd.target_id AS device_id,me.name AS device_name,
       SUM(dr.energy_kwh) AS total_energy_kwh,COUNT(*) AS reading_count
FROM SMART_DEVICE sd JOIN MONITORED_ENTITY me ON me.target_id=sd.target_id
JOIN SPACE s ON s.target_id=sd.space_id JOIN BUILDING b ON b.target_id=s.building_id
JOIN DEVICE_READING dr ON dr.device_id=sd.target_id
GROUP BY b.target_id,b.city,sd.target_id,me.name;

-- Billing rollup showing line subtotal, applied tax, allocated payments, and outstanding balance.
CREATE OR REPLACE VIEW v_bill_amounts AS
SELECT mb.bill_id,ua.building_id,ua.utility_account_id,ua.account_number,mb.period_start_date,mb.period_end_date,mb.due_date,
       DATEDIFF(mb.period_end_date,mb.period_start_date)+1 AS period_days, COALESCE(li.kwh,0) AS total_energy_kwh, COALESCE(li.subtotal,0) AS subtotal,COALESCE(tx.tax_total,0) AS tax_total,
       COALESCE(li.subtotal,0)+COALESCE(tx.tax_total,0) AS total_due,COALESCE(pa.paid_total,0) AS paid_total,
       COALESCE(li.subtotal,0)+COALESCE(tx.tax_total,0)-COALESCE(pa.paid_total,0) AS balance_due
FROM MONTHLY_BILL mb JOIN UTILITY_ACCOUNT ua ON ua.utility_account_id=mb.utility_account_id
LEFT JOIN (SELECT bill_id,SUM(IF(charge_category='energy',quantity,0)) kwh,SUM(ROUND(quantity*unit_rate,2)) subtotal FROM BILL_LINE_ITEM GROUP BY bill_id) li ON li.bill_id=mb.bill_id
LEFT JOIN (SELECT bill_id,SUM(calculated_tax) tax_total FROM BILL_TAX_APPLICATION GROUP BY bill_id) tx ON tx.bill_id=mb.bill_id
LEFT JOIN (SELECT bill_id,SUM(ROUND(allocated_amount,2)) paid_total FROM PAYMENT_BILL_ALLOCATION pa JOIN PAYMENT p ON p.payment_id=pa.payment_id WHERE p.payment_status='completed' GROUP BY bill_id) pa ON pa.bill_id=mb.bill_id;

-- Settlement and delinquency are independent so a partial bill can be overdue.
CREATE OR REPLACE VIEW v_monthly_bill_summary AS
SELECT a.*,CASE WHEN balance_due<=0 THEN 'paid' WHEN paid_total>0 THEN 'partial' ELSE 'unpaid' END payment_status,
       (balance_due>0 AND due_date<CURRENT_DATE) is_overdue
FROM v_bill_amounts a;

-- Short alias for device activity.
CREATE OR REPLACE VIEW device_activity AS SELECT * FROM v_device_reading_detail;

-- Short alias for account billing.
CREATE OR REPLACE VIEW account_bill_summary AS SELECT * FROM v_monthly_bill_summary;

-- Number of levels at each site.
CREATE OR REPLACE VIEW v_building_floors AS
SELECT b.target_id building_id,COUNT(f.floor_number) floor_count FROM BUILDING b LEFT JOIN FLOOR f ON f.building_id=b.target_id GROUP BY b.target_id;

-- Elapsed incident time and absolute distance past the breached limit.
CREATE OR REPLACE VIEW v_alert_state AS
SELECT a.*,IF(resolved_at IS NULL,'open','resolved') alert_status,
 TIMESTAMPDIFF(SECOND,triggered_at,COALESCE(resolved_at,NOW(3)))/60 duration_minutes,
 ABS(t.observed_value-t.breached_limit_value) excess_amount,COALESCE(p.target_id,f.target_id) target_id
FROM ALERT a LEFT JOIN THRESHOLD_ALERT t USING(alert_id)
LEFT JOIN THRESHOLD_POLICY p USING(policy_id) LEFT JOIN FAULT_ALERT f ON f.alert_id=a.alert_id;

-- Lower tier boundary equals the previous cumulative maximum.
CREATE OR REPLACE VIEW v_tariff_bands AS
SELECT t.*,LAG(max_kwh,1,0) OVER(PARTITION BY tariff_id ORDER BY tier_number) min_kwh FROM TARIFF_TIER t;

-- Assessed line amounts using cent rounding.
CREATE OR REPLACE VIEW v_bill_lines AS SELECT l.*,ROUND(quantity*unit_rate,2) line_amount FROM BILL_LINE_ITEM l;

-- Command execution delay in milliseconds.
CREATE OR REPLACE VIEW v_command_timing AS SELECT c.*,TIMESTAMPDIFF(MICROSECOND,issued_at,executed_at)/1000 latency_ms FROM CONTROL_COMMAND c;

-- Requested duration per demand event.
CREATE OR REPLACE VIEW v_event_timing AS SELECT d.*,TIMESTAMPDIFF(SECOND,event_start,event_end)/3600 duration_hours FROM DEMAND_RESPONSE_EVENT d;

-- Coverage through the end date.
CREATE OR REPLACE VIEW v_warranty_state AS SELECT w.*,end_date<CURRENT_DATE is_expired FROM WARRANTY w;

-- Installed age and hub connectivity with a five-minute heartbeat timeout.
CREATE OR REPLACE VIEW v_asset_state AS SELECT h.target_id,h.serial_number,DATEDIFF(CURRENT_DATE,h.install_date) age_days,
 CASE WHEN g.target_id IS NULL THEN NULL WHEN g.last_heartbeat_at IS NULL THEN 'unknown'
 WHEN g.last_heartbeat_at BETWEEN NOW(3)-INTERVAL 5 MINUTE AND NOW(3) THEN 'online' ELSE 'offline' END connection_status
 FROM HARDWARE_ASSET h LEFT JOIN GATEWAY_HUB g USING(target_id);

-- Time to closure, left null for open tickets.
CREATE OR REPLACE VIEW v_ticket_timing AS SELECT t.*,TIMESTAMPDIFF(SECOND,opened_at,closed_at)/3600 resolution_hours FROM MAINTENANCE_TICKET t;

-- Signed grid transfer per register observation.
CREATE OR REPLACE VIEW v_grid_flow AS SELECT e.building_id,r.*,r.import_kwh-r.export_kwh net_kwh,m.is_primary_billing FROM METER_READING r JOIN UTILITY_METER m ON m.target_id=r.meter_id JOIN ELECTRICAL_PANEL e ON e.target_id=m.panel_id;

-- Time connected to the charging point.
CREATE OR REPLACE VIEW v_charge_timing AS SELECT e.*,TIMESTAMPDIFF(SECOND,started_at,ended_at)/60 duration_minutes FROM EV_CHARGING_SESSION e;

-- Fraction of an import or net-energy budget used. Missing measurements remain null.
CREATE OR REPLACE VIEW v_goal_state AS
SELECT g.goal_id,g.building_id,g.metric_type,g.target_value,
 SUM(CASE g.metric_type WHEN 'import_kwh' THEN r.import_kwh WHEN 'net_kwh' THEN r.net_kwh END) actual_kwh,
 ROUND(100*SUM(CASE g.metric_type WHEN 'import_kwh' THEN r.import_kwh WHEN 'net_kwh' THEN r.net_kwh END)/NULLIF(g.target_value,0),2) progress_pct
FROM ENERGY_GOAL g LEFT JOIN v_grid_flow r ON g.building_id=r.building_id AND r.is_primary_billing=1 AND r.reading_timestamp>=g.period_start AND r.reading_timestamp<g.period_end+INTERVAL 1 DAY
GROUP BY g.goal_id,g.building_id,g.metric_type,g.target_value;

-- Sample battery state shared by simultaneous sensor readings.
CREATE OR REPLACE VIEW v_sensor_observations AS SELECT r.*,s.battery_percent FROM SENSOR_READING r JOIN SENSOR_SAMPLE s USING(sensor_id,sampled_at);

-- Exposes session validity without returning authentication material.
CREATE OR REPLACE VIEW v_session_state AS SELECT s.session_id,s.user_id,
 (u.account_status='active' AND s.issued_at<=NOW(3) AND s.revoked_at IS NULL AND (s.expires_at IS NULL OR s.expires_at>NOW(3))) is_valid
 FROM USER_SESSION s JOIN USER u USING(user_id);

CREATE FUNCTION web_actor() RETURNS BIGINT UNSIGNED NO SQL RETURN IF(SUBSTRING_INDEX(USER(),'@',1)='shems_web',@actor,NULL);
-- Map each demo database login to its active site assignments and organization memberships.
CREATE OR REPLACE VIEW v_my_permissions AS
SELECT DISTINCT u.user_id,b.building_id,p.permission_code
FROM `USER` u JOIN USER_BUILDING_ROLE b ON b.user_id=u.user_id
JOIN ROLE_PERMISSION rp ON rp.role_id=b.role_id JOIN PERMISSION p USING(permission_id)
LEFT JOIN BUILDING_ORGANIZATION o ON o.target_id=b.building_id
WHERE u.user_id=CASE SUBSTRING_INDEX(USER(),'@',1) WHEN 'shems_app' THEN 1 WHEN 'shems_tech' THEN 51 ELSE web_actor() END
AND u.account_status='active' AND b.assigned_at<=NOW(3) AND (b.expires_at IS NULL OR b.expires_at>NOW(3))
AND (o.org_id IS NULL OR EXISTS(SELECT 1 FROM USER_ORG_MEMBERSHIP m WHERE m.org_id=o.org_id AND m.user_id=u.user_id AND m.joined_at<=NOW(3)));

-- Restrict register readings to the caller's authorized sites.
CREATE OR REPLACE VIEW v_my_grid AS
SELECT r.* FROM v_grid_flow r JOIN v_my_permissions p USING(building_id) WHERE p.permission_code='energy.read';

-- Restrict invoice access to site managers.
CREATE OR REPLACE VIEW v_my_bills AS
SELECT b.* FROM v_monthly_bill_summary b JOIN v_my_permissions p USING(building_id) WHERE p.permission_code='sites.manage';

-- Maintenance queue for gateway faults within the caller's authorized sites.
CREATE OR REPLACE VIEW v_my_hub_tickets AS
SELECT s.building_id,t.* FROM v_ticket_timing t JOIN GATEWAY_HUB g ON g.target_id=t.asset_id
JOIN SPACE s ON s.target_id=g.space_id JOIN v_my_permissions p ON p.building_id=s.building_id WHERE p.permission_code='tickets.update';
