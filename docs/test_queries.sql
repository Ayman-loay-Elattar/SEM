-- Functional smoke tests, independent of the submission reports.
USE smart_home_energy_management;
-- Check simultaneous measurements and the shared sample.
SELECT * FROM v_sensor_observations WHERE sensor_id=501 AND sampled_at='2025-01-15 12:00:00';
-- Join hardware to its manufacturer and count installed units.
SELECT m.manufacturer_name,COUNT(*) AS units FROM HARDWARE_ASSET h
JOIN EQUIPMENT_MODEL e USING(model_id) JOIN MANUFACTURER m USING(manufacturer_id)
GROUP BY m.manufacturer_id,m.manufacturer_name;
-- Confirm null-safe anti-join for accounts without sessions.
SELECT user_id,account_status FROM `USER` u WHERE NOT EXISTS
(SELECT 1 FROM USER_SESSION s WHERE s.user_id=u.user_id);
-- Validate both aliases and drill into an unpaid account.
SELECT device_id,recorded_at FROM device_activity ORDER BY recorded_at DESC LIMIT 5;
SELECT bill_id,total_due,paid_total,balance_due,payment_status,is_overdue FROM account_bill_summary
WHERE balance_due>0 ORDER BY due_date,bill_id LIMIT 5;
-- Check comparable amounts with a subquery.
SELECT bill_id,total_due FROM v_monthly_bill_summary
WHERE total_due>(SELECT AVG(total_due) FROM v_monthly_bill_summary) ORDER BY total_due DESC LIMIT 5;
