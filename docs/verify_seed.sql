-- Run on fresh seed. An empty result means every check passed.
USE smart_home_energy_management;
SELECT * FROM (
SELECT 'fk_alert_acknowledgment_alert_id' AS test, COUNT(*) AS failures FROM `ALERT_ACKNOWLEDGMENT` c WHERE c.`alert_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `ALERT` p WHERE c.`alert_id`=p.`alert_id`)
UNION ALL
SELECT 'fk_alert_acknowledgment_acknowledged_by_user_id' AS test, COUNT(*) AS failures FROM `ALERT_ACKNOWLEDGMENT` c WHERE c.`acknowledged_by_user_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `USER` p WHERE c.`acknowledged_by_user_id`=p.`user_id`)
UNION ALL
SELECT 'fk_audit_log_entry_performed_by_user_id' AS test, COUNT(*) AS failures FROM `AUDIT_LOG_ENTRY` c WHERE c.`performed_by_user_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `USER` p WHERE c.`performed_by_user_id`=p.`user_id`)
UNION ALL
SELECT 'fk_automation_rule_created_by_user_id' AS test, COUNT(*) AS failures FROM `AUTOMATION_RULE` c WHERE c.`created_by_user_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `USER` p WHERE c.`created_by_user_id`=p.`user_id`)
UNION ALL
SELECT 'fk_building_target_id' AS test, COUNT(*) AS failures FROM `BUILDING` c WHERE c.`target_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `MONITORED_ENTITY` p WHERE c.`target_id`=p.`target_id`)
UNION ALL
SELECT 'fk_dashboard_owner_user_id' AS test, COUNT(*) AS failures FROM `DASHBOARD` c WHERE c.`owner_user_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `USER` p WHERE c.`owner_user_id`=p.`user_id`)
UNION ALL
SELECT 'fk_demand_response_program_provider_id' AS test, COUNT(*) AS failures FROM `DEMAND_RESPONSE_PROGRAM` c WHERE c.`provider_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `UTILITY_PROVIDER` p WHERE c.`provider_id`=p.`provider_id`)
UNION ALL
SELECT 'fk_equipment_model_manufacturer_id' AS test, COUNT(*) AS failures FROM `EQUIPMENT_MODEL` c WHERE c.`manufacturer_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `MANUFACTURER` p WHERE c.`manufacturer_id`=p.`manufacturer_id`)
UNION ALL
SELECT 'fk_escalation_step_escalation_policy_id' AS test, COUNT(*) AS failures FROM `ESCALATION_STEP` c WHERE c.`escalation_policy_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `ESCALATION_POLICY` p WHERE c.`escalation_policy_id`=p.`escalation_policy_id`)
UNION ALL
SELECT 'fk_escalation_step_notify_role_id' AS test, COUNT(*) AS failures FROM `ESCALATION_STEP` c WHERE c.`notify_role_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `ROLE` p WHERE c.`notify_role_id`=p.`role_id`)
UNION ALL
SELECT 'fk_fault_alert_alert_id' AS test, COUNT(*) AS failures FROM `FAULT_ALERT` c WHERE c.`alert_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `ALERT` p WHERE c.`alert_id`=p.`alert_id`)
UNION ALL
SELECT 'fk_fault_alert_target_id' AS test, COUNT(*) AS failures FROM `FAULT_ALERT` c WHERE c.`target_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `MONITORED_ENTITY` p WHERE c.`target_id`=p.`target_id`)
UNION ALL
SELECT 'fk_notification_channel_user_id' AS test, COUNT(*) AS failures FROM `NOTIFICATION_CHANNEL` c WHERE c.`user_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `USER` p WHERE c.`user_id`=p.`user_id`)
UNION ALL
SELECT 'fk_role_permission_role_id' AS test, COUNT(*) AS failures FROM `ROLE_PERMISSION` c WHERE c.`role_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `ROLE` p WHERE c.`role_id`=p.`role_id`)
UNION ALL
SELECT 'fk_role_permission_permission_id' AS test, COUNT(*) AS failures FROM `ROLE_PERMISSION` c WHERE c.`permission_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `PERMISSION` p WHERE c.`permission_id`=p.`permission_id`)
UNION ALL
SELECT 'fk_saved_report_definition_created_by_user_id' AS test, COUNT(*) AS failures FROM `SAVED_REPORT_DEFINITION` c WHERE c.`created_by_user_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `USER` p WHERE c.`created_by_user_id`=p.`user_id`)
UNION ALL
SELECT 'fk_tariff_plan_provider_id' AS test, COUNT(*) AS failures FROM `TARIFF_PLAN` c WHERE c.`provider_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `UTILITY_PROVIDER` p WHERE c.`provider_id`=p.`provider_id`)
UNION ALL
SELECT 'fk_threshold_policy_target_id' AS test, COUNT(*) AS failures FROM `THRESHOLD_POLICY` c WHERE c.`target_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `MONITORED_ENTITY` p WHERE c.`target_id`=p.`target_id`)
UNION ALL
SELECT 'fk_user_org_membership_user_id' AS test, COUNT(*) AS failures FROM `USER_ORG_MEMBERSHIP` c WHERE c.`user_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `USER` p WHERE c.`user_id`=p.`user_id`)
UNION ALL
SELECT 'fk_user_org_membership_org_id' AS test, COUNT(*) AS failures FROM `USER_ORG_MEMBERSHIP` c WHERE c.`org_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `ORGANIZATION` p WHERE c.`org_id`=p.`org_id`)
UNION ALL
SELECT 'fk_user_org_membership_role_id' AS test, COUNT(*) AS failures FROM `USER_ORG_MEMBERSHIP` c WHERE c.`role_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `ROLE` p WHERE c.`role_id`=p.`role_id`)
UNION ALL
SELECT 'fk_user_phone_user_id' AS test, COUNT(*) AS failures FROM `USER_PHONE` c WHERE c.`user_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `USER` p WHERE c.`user_id`=p.`user_id`)
UNION ALL
SELECT 'fk_user_session_user_id' AS test, COUNT(*) AS failures FROM `USER_SESSION` c WHERE c.`user_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `USER` p WHERE c.`user_id`=p.`user_id`)
UNION ALL
SELECT 'fk_alert_delivery_log_owner' AS test, COUNT(*) AS failures FROM `ALERT_DELIVERY_LOG` c WHERE c.`channel_user_id` IS NOT NULL AND c.`channel_seq` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `NOTIFICATION_CHANNEL` p WHERE c.`channel_user_id`=p.`user_id` AND c.`channel_seq`=p.`channel_seq`)
UNION ALL
SELECT 'fk_alert_delivery_log_alert_id' AS test, COUNT(*) AS failures FROM `ALERT_DELIVERY_LOG` c WHERE c.`alert_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `ALERT` p WHERE c.`alert_id`=p.`alert_id`)
UNION ALL
SELECT 'fk_building_organization_target_id' AS test, COUNT(*) AS failures FROM `BUILDING_ORGANIZATION` c WHERE c.`target_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `BUILDING` p WHERE c.`target_id`=p.`target_id`)
UNION ALL
SELECT 'fk_building_organization_org_id' AS test, COUNT(*) AS failures FROM `BUILDING_ORGANIZATION` c WHERE c.`org_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `ORGANIZATION` p WHERE c.`org_id`=p.`org_id`)
UNION ALL
SELECT 'fk_commercial_building_target_id' AS test, COUNT(*) AS failures FROM `COMMERCIAL_BUILDING` c WHERE c.`target_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `BUILDING` p WHERE c.`target_id`=p.`target_id`)
UNION ALL
SELECT 'fk_dashboard_building_dashboard_id' AS test, COUNT(*) AS failures FROM `DASHBOARD_BUILDING` c WHERE c.`dashboard_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `DASHBOARD` p WHERE c.`dashboard_id`=p.`dashboard_id`)
UNION ALL
SELECT 'fk_dashboard_building_building_id' AS test, COUNT(*) AS failures FROM `DASHBOARD_BUILDING` c WHERE c.`building_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `BUILDING` p WHERE c.`building_id`=p.`target_id`)
UNION ALL
SELECT 'fk_dashboard_widget_dashboard_id' AS test, COUNT(*) AS failures FROM `DASHBOARD_WIDGET` c WHERE c.`dashboard_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `DASHBOARD` p WHERE c.`dashboard_id`=p.`dashboard_id`)
UNION ALL
SELECT 'fk_demand_response_event_dr_program_id' AS test, COUNT(*) AS failures FROM `DEMAND_RESPONSE_EVENT` c WHERE c.`dr_program_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `DEMAND_RESPONSE_PROGRAM` p WHERE c.`dr_program_id`=p.`dr_program_id`)
UNION ALL
SELECT 'fk_dr_enrollment_building_id' AS test, COUNT(*) AS failures FROM `DR_ENROLLMENT` c WHERE c.`building_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `BUILDING` p WHERE c.`building_id`=p.`target_id`)
UNION ALL
SELECT 'fk_dr_enrollment_dr_program_id' AS test, COUNT(*) AS failures FROM `DR_ENROLLMENT` c WHERE c.`dr_program_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `DEMAND_RESPONSE_PROGRAM` p WHERE c.`dr_program_id`=p.`dr_program_id`)
UNION ALL
SELECT 'fk_energy_goal_building_id' AS test, COUNT(*) AS failures FROM `ENERGY_GOAL` c WHERE c.`building_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `BUILDING` p WHERE c.`building_id`=p.`target_id`)
UNION ALL
SELECT 'fk_firmware_release_model_id' AS test, COUNT(*) AS failures FROM `FIRMWARE_RELEASE` c WHERE c.`model_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `EQUIPMENT_MODEL` p WHERE c.`model_id`=p.`model_id`)
UNION ALL
SELECT 'fk_floor_building_id' AS test, COUNT(*) AS failures FROM `FLOOR` c WHERE c.`building_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `BUILDING` p WHERE c.`building_id`=p.`target_id`)
UNION ALL
SELECT 'fk_hardware_asset_target_id' AS test, COUNT(*) AS failures FROM `HARDWARE_ASSET` c WHERE c.`target_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `MONITORED_ENTITY` p WHERE c.`target_id`=p.`target_id`)
UNION ALL
SELECT 'fk_hardware_asset_model_id' AS test, COUNT(*) AS failures FROM `HARDWARE_ASSET` c WHERE c.`model_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `EQUIPMENT_MODEL` p WHERE c.`model_id`=p.`model_id`)
UNION ALL
SELECT 'fk_report_building_scope_report_def_id' AS test, COUNT(*) AS failures FROM `REPORT_BUILDING_SCOPE` c WHERE c.`report_def_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `SAVED_REPORT_DEFINITION` p WHERE c.`report_def_id`=p.`report_def_id`)
UNION ALL
SELECT 'fk_report_building_scope_building_id' AS test, COUNT(*) AS failures FROM `REPORT_BUILDING_SCOPE` c WHERE c.`building_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `BUILDING` p WHERE c.`building_id`=p.`target_id`)
UNION ALL
SELECT 'fk_report_schedule_report_def_id' AS test, COUNT(*) AS failures FROM `REPORT_SCHEDULE` c WHERE c.`report_def_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `SAVED_REPORT_DEFINITION` p WHERE c.`report_def_id`=p.`report_def_id`)
UNION ALL
SELECT 'fk_residential_building_target_id' AS test, COUNT(*) AS failures FROM `RESIDENTIAL_BUILDING` c WHERE c.`target_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `BUILDING` p WHERE c.`target_id`=p.`target_id`)
UNION ALL
SELECT 'fk_rule_action_rule_id' AS test, COUNT(*) AS failures FROM `RULE_ACTION` c WHERE c.`rule_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `AUTOMATION_RULE` p WHERE c.`rule_id`=p.`rule_id`)
UNION ALL
SELECT 'fk_rule_condition_rule_id' AS test, COUNT(*) AS failures FROM `RULE_CONDITION` c WHERE c.`rule_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `AUTOMATION_RULE` p WHERE c.`rule_id`=p.`rule_id`)
UNION ALL
SELECT 'fk_rule_condition_target_id' AS test, COUNT(*) AS failures FROM `RULE_CONDITION` c WHERE c.`target_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `MONITORED_ENTITY` p WHERE c.`target_id`=p.`target_id`)
UNION ALL
SELECT 'fk_rule_trigger_rule_id' AS test, COUNT(*) AS failures FROM `RULE_TRIGGER` c WHERE c.`rule_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `AUTOMATION_RULE` p WHERE c.`rule_id`=p.`rule_id`)
UNION ALL
SELECT 'fk_schedule_override_building_id' AS test, COUNT(*) AS failures FROM `SCHEDULE_OVERRIDE` c WHERE c.`building_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `BUILDING` p WHERE c.`building_id`=p.`target_id`)
UNION ALL
SELECT 'fk_smart_device_model_model_id' AS test, COUNT(*) AS failures FROM `SMART_DEVICE_MODEL` c WHERE c.`model_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `EQUIPMENT_MODEL` p WHERE c.`model_id`=p.`model_id`)
UNION ALL
SELECT 'fk_tariff_tier_tariff_id' AS test, COUNT(*) AS failures FROM `TARIFF_TIER` c WHERE c.`tariff_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `TARIFF_PLAN` p WHERE c.`tariff_id`=p.`tariff_id`)
UNION ALL
SELECT 'fk_threshold_alert_alert_id' AS test, COUNT(*) AS failures FROM `THRESHOLD_ALERT` c WHERE c.`alert_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `ALERT` p WHERE c.`alert_id`=p.`alert_id`)
UNION ALL
SELECT 'fk_threshold_alert_policy_id' AS test, COUNT(*) AS failures FROM `THRESHOLD_ALERT` c WHERE c.`policy_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `THRESHOLD_POLICY` p WHERE c.`policy_id`=p.`policy_id`)
UNION ALL
SELECT 'fk_threshold_policy_escalation_policy_policy_id' AS test, COUNT(*) AS failures FROM `THRESHOLD_POLICY_ESCALATION_POLICY` c WHERE c.`policy_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `THRESHOLD_POLICY` p WHERE c.`policy_id`=p.`policy_id`)
UNION ALL
SELECT 'fk_threshold_policy_escalation_policy_escalation_policy_id' AS test, COUNT(*) AS failures FROM `THRESHOLD_POLICY_ESCALATION_POLICY` c WHERE c.`escalation_policy_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `ESCALATION_POLICY` p WHERE c.`escalation_policy_id`=p.`escalation_policy_id`)
UNION ALL
SELECT 'fk_time_of_use_window_tariff_id' AS test, COUNT(*) AS failures FROM `TIME_OF_USE_WINDOW` c WHERE c.`tariff_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `TARIFF_PLAN` p WHERE c.`tariff_id`=p.`tariff_id`)
UNION ALL
SELECT 'fk_user_building_role_user_id' AS test, COUNT(*) AS failures FROM `USER_BUILDING_ROLE` c WHERE c.`user_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `USER` p WHERE c.`user_id`=p.`user_id`)
UNION ALL
SELECT 'fk_user_building_role_building_id' AS test, COUNT(*) AS failures FROM `USER_BUILDING_ROLE` c WHERE c.`building_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `BUILDING` p WHERE c.`building_id`=p.`target_id`)
UNION ALL
SELECT 'fk_user_building_role_role_id' AS test, COUNT(*) AS failures FROM `USER_BUILDING_ROLE` c WHERE c.`role_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `ROLE` p WHERE c.`role_id`=p.`role_id`)
UNION ALL
SELECT 'fk_utility_account_building_id' AS test, COUNT(*) AS failures FROM `UTILITY_ACCOUNT` c WHERE c.`building_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `BUILDING` p WHERE c.`building_id`=p.`target_id`)
UNION ALL
SELECT 'fk_dr_event_participation_building_id' AS test, COUNT(*) AS failures FROM `DR_EVENT_PARTICIPATION` c WHERE c.`building_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `BUILDING` p WHERE c.`building_id`=p.`target_id`)
UNION ALL
SELECT 'fk_dr_event_participation_dr_event_id' AS test, COUNT(*) AS failures FROM `DR_EVENT_PARTICIPATION` c WHERE c.`dr_event_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `DEMAND_RESPONSE_EVENT` p WHERE c.`dr_event_id`=p.`dr_event_id`)
UNION ALL
SELECT 'fk_electrical_panel_target_id' AS test, COUNT(*) AS failures FROM `ELECTRICAL_PANEL` c WHERE c.`target_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `HARDWARE_ASSET` p WHERE c.`target_id`=p.`target_id`)
UNION ALL
SELECT 'fk_electrical_panel_building_id' AS test, COUNT(*) AS failures FROM `ELECTRICAL_PANEL` c WHERE c.`building_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `BUILDING` p WHERE c.`building_id`=p.`target_id`)
UNION ALL
SELECT 'derived_release' AS test,COUNT(*) AS failures FROM FIRMWARE_UPDATE_JOB j JOIN HARDWARE_ASSET h ON h.target_id=j.asset_id LEFT JOIN FIRMWARE_RELEASE f ON f.model_id=h.model_id AND f.version_number=j.firmware_version_number WHERE f.model_id IS NULL
UNION ALL
SELECT 'fk_firmware_update_job_asset_id' AS test, COUNT(*) AS failures FROM `FIRMWARE_UPDATE_JOB` c WHERE c.`asset_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `HARDWARE_ASSET` p WHERE c.`asset_id`=p.`target_id`)
UNION ALL
SELECT 'fk_maintenance_ticket_asset_id' AS test, COUNT(*) AS failures FROM `MAINTENANCE_TICKET` c WHERE c.`asset_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `HARDWARE_ASSET` p WHERE c.`asset_id`=p.`target_id`)
UNION ALL
SELECT 'fk_monthly_bill_utility_account_id' AS test, COUNT(*) AS failures FROM `MONTHLY_BILL` c WHERE c.`utility_account_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `UTILITY_ACCOUNT` p WHERE c.`utility_account_id`=p.`utility_account_id`)
UNION ALL
SELECT 'fk_override_suspended_rule_override_id' AS test, COUNT(*) AS failures FROM `OVERRIDE_SUSPENDED_RULE` c WHERE c.`override_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `SCHEDULE_OVERRIDE` p WHERE c.`override_id`=p.`override_id`)
UNION ALL
SELECT 'fk_override_suspended_rule_rule_id' AS test, COUNT(*) AS failures FROM `OVERRIDE_SUSPENDED_RULE` c WHERE c.`rule_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `AUTOMATION_RULE` p WHERE c.`rule_id`=p.`rule_id`)
UNION ALL
SELECT 'fk_report_schedule_recipient_report_schedule_id' AS test, COUNT(*) AS failures FROM `REPORT_SCHEDULE_RECIPIENT` c WHERE c.`report_schedule_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `REPORT_SCHEDULE` p WHERE c.`report_schedule_id`=p.`report_schedule_id`)
UNION ALL
SELECT 'fk_report_schedule_recipient_recipient_user_id' AS test, COUNT(*) AS failures FROM `REPORT_SCHEDULE_RECIPIENT` c WHERE c.`recipient_user_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `USER` p WHERE c.`recipient_user_id`=p.`user_id`)
UNION ALL
SELECT 'fk_smart_device_model_command_model_id' AS test, COUNT(*) AS failures FROM `SMART_DEVICE_MODEL_COMMAND` c WHERE c.`model_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `SMART_DEVICE_MODEL` p WHERE c.`model_id`=p.`model_id`)
UNION ALL
SELECT 'fk_space_owner' AS test, COUNT(*) AS failures FROM `SPACE` c WHERE c.`building_id` IS NOT NULL AND c.`floor_number` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `FLOOR` p WHERE c.`building_id`=p.`building_id` AND c.`floor_number`=p.`floor_number`)
UNION ALL
SELECT 'fk_space_target_id' AS test, COUNT(*) AS failures FROM `SPACE` c WHERE c.`target_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `MONITORED_ENTITY` p WHERE c.`target_id`=p.`target_id`)
UNION ALL
SELECT 'fk_tariff_subscription_utility_account_id' AS test, COUNT(*) AS failures FROM `TARIFF_SUBSCRIPTION` c WHERE c.`utility_account_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `UTILITY_ACCOUNT` p WHERE c.`utility_account_id`=p.`utility_account_id`)
UNION ALL
SELECT 'fk_tariff_subscription_tariff_id' AS test, COUNT(*) AS failures FROM `TARIFF_SUBSCRIPTION` c WHERE c.`tariff_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `TARIFF_PLAN` p WHERE c.`tariff_id`=p.`tariff_id`)
UNION ALL
SELECT 'fk_warranty_asset_id' AS test, COUNT(*) AS failures FROM `WARRANTY` c WHERE c.`asset_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `HARDWARE_ASSET` p WHERE c.`asset_id`=p.`target_id`)
UNION ALL
SELECT 'fk_bill_line_item_bill_id' AS test, COUNT(*) AS failures FROM `BILL_LINE_ITEM` c WHERE c.`bill_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `MONTHLY_BILL` p WHERE c.`bill_id`=p.`bill_id`)
UNION ALL
SELECT 'fk_bill_tax_application_bill_id' AS test, COUNT(*) AS failures FROM `BILL_TAX_APPLICATION` c WHERE c.`bill_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `MONTHLY_BILL` p WHERE c.`bill_id`=p.`bill_id`)
UNION ALL
SELECT 'fk_bill_tax_application_tax_rule_id' AS test, COUNT(*) AS failures FROM `BILL_TAX_APPLICATION` c WHERE c.`tax_rule_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `TAX_OR_FEE_RULE` p WHERE c.`tax_rule_id`=p.`tax_rule_id`)
UNION ALL
SELECT 'fk_circuit_target_id' AS test, COUNT(*) AS failures FROM `CIRCUIT` c WHERE c.`target_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `MONITORED_ENTITY` p WHERE c.`target_id`=p.`target_id`)
UNION ALL
SELECT 'fk_circuit_panel_id' AS test, COUNT(*) AS failures FROM `CIRCUIT` c WHERE c.`panel_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `ELECTRICAL_PANEL` p WHERE c.`panel_id`=p.`target_id`)
UNION ALL
SELECT 'fk_environmental_sensor_target_id' AS test, COUNT(*) AS failures FROM `ENVIRONMENTAL_SENSOR` c WHERE c.`target_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `HARDWARE_ASSET` p WHERE c.`target_id`=p.`target_id`)
UNION ALL
SELECT 'fk_environmental_sensor_space_id' AS test, COUNT(*) AS failures FROM `ENVIRONMENTAL_SENSOR` c WHERE c.`space_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `SPACE` p WHERE c.`space_id`=p.`target_id`)
UNION ALL
SELECT 'fk_gateway_hub_target_id' AS test, COUNT(*) AS failures FROM `GATEWAY_HUB` c WHERE c.`target_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `HARDWARE_ASSET` p WHERE c.`target_id`=p.`target_id`)
UNION ALL
SELECT 'fk_gateway_hub_space_id' AS test, COUNT(*) AS failures FROM `GATEWAY_HUB` c WHERE c.`space_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `SPACE` p WHERE c.`space_id`=p.`target_id`)
UNION ALL
SELECT 'fk_inverter_target_id' AS test, COUNT(*) AS failures FROM `INVERTER` c WHERE c.`target_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `HARDWARE_ASSET` p WHERE c.`target_id`=p.`target_id`)
UNION ALL
SELECT 'fk_inverter_panel_id' AS test, COUNT(*) AS failures FROM `INVERTER` c WHERE c.`panel_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `ELECTRICAL_PANEL` p WHERE c.`panel_id`=p.`target_id`)
UNION ALL
SELECT 'fk_maintenance_log_ticket_id' AS test, COUNT(*) AS failures FROM `MAINTENANCE_LOG` c WHERE c.`ticket_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `MAINTENANCE_TICKET` p WHERE c.`ticket_id`=p.`ticket_id`)
UNION ALL
SELECT 'fk_maintenance_log_logged_by_user_id' AS test, COUNT(*) AS failures FROM `MAINTENANCE_LOG` c WHERE c.`logged_by_user_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `USER` p WHERE c.`logged_by_user_id`=p.`user_id`)
UNION ALL
SELECT 'fk_maintenance_ticket_alert_ticket_id' AS test, COUNT(*) AS failures FROM `MAINTENANCE_TICKET_ALERT` c WHERE c.`ticket_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `MAINTENANCE_TICKET` p WHERE c.`ticket_id`=p.`ticket_id`)
UNION ALL
SELECT 'fk_maintenance_ticket_alert_alert_id' AS test, COUNT(*) AS failures FROM `MAINTENANCE_TICKET_ALERT` c WHERE c.`alert_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `ALERT` p WHERE c.`alert_id`=p.`alert_id`)
UNION ALL
SELECT 'fk_maintenance_ticket_user_ticket_id' AS test, COUNT(*) AS failures FROM `MAINTENANCE_TICKET_USER` c WHERE c.`ticket_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `MAINTENANCE_TICKET` p WHERE c.`ticket_id`=p.`ticket_id`)
UNION ALL
SELECT 'fk_maintenance_ticket_user_assignee_user_id' AS test, COUNT(*) AS failures FROM `MAINTENANCE_TICKET_USER` c WHERE c.`assignee_user_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `USER` p WHERE c.`assignee_user_id`=p.`user_id`)
UNION ALL
SELECT 'fk_payment_bill_allocation_payment_id' AS test, COUNT(*) AS failures FROM `PAYMENT_BILL_ALLOCATION` c WHERE c.`payment_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `PAYMENT` p WHERE c.`payment_id`=p.`payment_id`)
UNION ALL
SELECT 'fk_payment_bill_allocation_bill_id' AS test, COUNT(*) AS failures FROM `PAYMENT_BILL_ALLOCATION` c WHERE c.`bill_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `MONTHLY_BILL` p WHERE c.`bill_id`=p.`bill_id`)
UNION ALL
SELECT 'fk_smart_device_target_id' AS test, COUNT(*) AS failures FROM `SMART_DEVICE` c WHERE c.`target_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `HARDWARE_ASSET` p WHERE c.`target_id`=p.`target_id`)
UNION ALL
SELECT 'fk_smart_device_space_id' AS test, COUNT(*) AS failures FROM `SMART_DEVICE` c WHERE c.`space_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `SPACE` p WHERE c.`space_id`=p.`target_id`)
UNION ALL
SELECT 'fk_utility_meter_target_id' AS test, COUNT(*) AS failures FROM `UTILITY_METER` c WHERE c.`target_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `HARDWARE_ASSET` p WHERE c.`target_id`=p.`target_id`)
UNION ALL
SELECT 'fk_utility_meter_panel_id' AS test, COUNT(*) AS failures FROM `UTILITY_METER` c WHERE c.`panel_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `ELECTRICAL_PANEL` p WHERE c.`panel_id`=p.`target_id`)
UNION ALL
SELECT 'fk_battery_storage_target_id' AS test, COUNT(*) AS failures FROM `BATTERY_STORAGE` c WHERE c.`target_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `HARDWARE_ASSET` p WHERE c.`target_id`=p.`target_id`)
UNION ALL
SELECT 'fk_battery_storage_inverter_id' AS test, COUNT(*) AS failures FROM `BATTERY_STORAGE` c WHERE c.`inverter_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `INVERTER` p WHERE c.`inverter_id`=p.`target_id`)
UNION ALL
SELECT 'fk_calibration_record_meter_id' AS test, COUNT(*) AS failures FROM `CALIBRATION_RECORD` c WHERE c.`meter_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `UTILITY_METER` p WHERE c.`meter_id`=p.`target_id`)
UNION ALL
SELECT 'fk_control_command_device_id' AS test, COUNT(*) AS failures FROM `CONTROL_COMMAND` c WHERE c.`device_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `SMART_DEVICE` p WHERE c.`device_id`=p.`target_id`)
UNION ALL
SELECT 'fk_device_group_member_group_id' AS test, COUNT(*) AS failures FROM `DEVICE_GROUP_MEMBER` c WHERE c.`group_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `DEVICE_GROUP` p WHERE c.`group_id`=p.`group_id`)
UNION ALL
SELECT 'fk_device_group_member_device_id' AS test, COUNT(*) AS failures FROM `DEVICE_GROUP_MEMBER` c WHERE c.`device_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `SMART_DEVICE` p WHERE c.`device_id`=p.`target_id`)
UNION ALL
SELECT 'fk_device_reading_device_id' AS test, COUNT(*) AS failures FROM `DEVICE_READING` c WHERE c.`device_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `SMART_DEVICE` p WHERE c.`device_id`=p.`target_id`)
UNION ALL
SELECT 'fk_environmental_sensor_metric_target_id' AS test, COUNT(*) AS failures FROM `ENVIRONMENTAL_SENSOR_METRIC` c WHERE c.`target_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `ENVIRONMENTAL_SENSOR` p WHERE c.`target_id`=p.`target_id`)
UNION ALL
SELECT 'fk_ev_charger_target_id' AS test, COUNT(*) AS failures FROM `EV_CHARGER` c WHERE c.`target_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `SMART_DEVICE` p WHERE c.`target_id`=p.`target_id`)
UNION ALL
SELECT 'fk_generation_reading_inverter_id' AS test, COUNT(*) AS failures FROM `GENERATION_READING` c WHERE c.`inverter_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `INVERTER` p WHERE c.`inverter_id`=p.`target_id`)
UNION ALL
SELECT 'fk_hvac_device_target_id' AS test, COUNT(*) AS failures FROM `HVAC_DEVICE` c WHERE c.`target_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `SMART_DEVICE` p WHERE c.`target_id`=p.`target_id`)
UNION ALL
SELECT 'fk_meter_reading_meter_id' AS test, COUNT(*) AS failures FROM `METER_READING` c WHERE c.`meter_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `UTILITY_METER` p WHERE c.`meter_id`=p.`target_id`)
UNION ALL
SELECT 'fk_rule_action_device_owner' AS test, COUNT(*) AS failures FROM `RULE_ACTION_DEVICE` c WHERE c.`rule_id` IS NOT NULL AND c.`action_seq` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `RULE_ACTION` p WHERE c.`rule_id`=p.`rule_id` AND c.`action_seq`=p.`action_seq`)
UNION ALL
SELECT 'fk_rule_action_device_device_id' AS test, COUNT(*) AS failures FROM `RULE_ACTION_DEVICE` c WHERE c.`device_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `SMART_DEVICE` p WHERE c.`device_id`=p.`target_id`)
UNION ALL
SELECT 'fk_scene_device_setting_scene_id' AS test, COUNT(*) AS failures FROM `SCENE_DEVICE_SETTING` c WHERE c.`scene_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `SCENE` p WHERE c.`scene_id`=p.`scene_id`)
UNION ALL
SELECT 'fk_scene_device_setting_device_id' AS test, COUNT(*) AS failures FROM `SCENE_DEVICE_SETTING` c WHERE c.`device_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `SMART_DEVICE` p WHERE c.`device_id`=p.`target_id`)
UNION ALL
SELECT 'fk_sample_sensor' AS test, COUNT(*) AS failures FROM `SENSOR_SAMPLE` c WHERE c.`sensor_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `ENVIRONMENTAL_SENSOR` p WHERE c.`sensor_id`=p.`target_id`)
UNION ALL
SELECT 'fk_reading_sample' AS test, COUNT(*) AS failures FROM `SENSOR_READING` c WHERE c.`sensor_id` IS NOT NULL AND c.`sampled_at` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `SENSOR_SAMPLE` p WHERE c.`sensor_id`=p.`sensor_id` AND c.`sampled_at`=p.`sampled_at`)
UNION ALL
SELECT 'fk_reading_metric' AS test, COUNT(*) AS failures FROM `SENSOR_READING` c WHERE c.`sensor_id` IS NOT NULL AND c.`metric_type` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `ENVIRONMENTAL_SENSOR_METRIC` p WHERE c.`sensor_id`=p.`target_id` AND c.`metric_type`=p.`measured_metric`)
UNION ALL
SELECT 'fk_smart_appliance_target_id' AS test, COUNT(*) AS failures FROM `SMART_APPLIANCE` c WHERE c.`target_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `SMART_DEVICE` p WHERE c.`target_id`=p.`target_id`)
UNION ALL
SELECT 'fk_smart_device_circuit_target_id' AS test, COUNT(*) AS failures FROM `SMART_DEVICE_CIRCUIT` c WHERE c.`target_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `SMART_DEVICE` p WHERE c.`target_id`=p.`target_id`)
UNION ALL
SELECT 'fk_smart_device_circuit_circuit_id' AS test, COUNT(*) AS failures FROM `SMART_DEVICE_CIRCUIT` c WHERE c.`circuit_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `CIRCUIT` p WHERE c.`circuit_id`=p.`target_id`)
UNION ALL
SELECT 'fk_smart_device_gateway_hub_target_id' AS test, COUNT(*) AS failures FROM `SMART_DEVICE_GATEWAY_HUB` c WHERE c.`target_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `SMART_DEVICE` p WHERE c.`target_id`=p.`target_id`)
UNION ALL
SELECT 'fk_smart_device_gateway_hub_gateway_id' AS test, COUNT(*) AS failures FROM `SMART_DEVICE_GATEWAY_HUB` c WHERE c.`gateway_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `GATEWAY_HUB` p WHERE c.`gateway_id`=p.`target_id`)
UNION ALL
SELECT 'fk_solar_array_inverter_id' AS test, COUNT(*) AS failures FROM `SOLAR_ARRAY` c WHERE c.`inverter_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `INVERTER` p WHERE c.`inverter_id`=p.`target_id`)
UNION ALL
SELECT 'fk_utility_meter_utility_account_target_id' AS test, COUNT(*) AS failures FROM `UTILITY_METER_UTILITY_ACCOUNT` c WHERE c.`target_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `UTILITY_METER` p WHERE c.`target_id`=p.`target_id`)
UNION ALL
SELECT 'fk_utility_meter_utility_account_utility_account_id' AS test, COUNT(*) AS failures FROM `UTILITY_METER_UTILITY_ACCOUNT` c WHERE c.`utility_account_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `UTILITY_ACCOUNT` p WHERE c.`utility_account_id`=p.`utility_account_id`)
UNION ALL
SELECT 'fk_dr_command_command_id' AS test, COUNT(*) AS failures FROM `DR_COMMAND` c WHERE c.`command_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `CONTROL_COMMAND` p WHERE c.`command_id`=p.`command_id`)
UNION ALL
SELECT 'fk_dr_command_dr_event_id' AS test, COUNT(*) AS failures FROM `DR_COMMAND` c WHERE c.`dr_event_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `DEMAND_RESPONSE_EVENT` p WHERE c.`dr_event_id`=p.`dr_event_id`)
UNION ALL
SELECT 'fk_ev_charging_session_charger_id' AS test, COUNT(*) AS failures FROM `EV_CHARGING_SESSION` c WHERE c.`charger_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `EV_CHARGER` p WHERE c.`charger_id`=p.`target_id`)
UNION ALL
SELECT 'fk_manual_command_command_id' AS test, COUNT(*) AS failures FROM `MANUAL_COMMAND` c WHERE c.`command_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `CONTROL_COMMAND` p WHERE c.`command_id`=p.`command_id`)
UNION ALL
SELECT 'fk_manual_command_issued_by_user_id' AS test, COUNT(*) AS failures FROM `MANUAL_COMMAND` c WHERE c.`issued_by_user_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `USER` p WHERE c.`issued_by_user_id`=p.`user_id`)
UNION ALL
SELECT 'fk_rule_command_command_id' AS test, COUNT(*) AS failures FROM `RULE_COMMAND` c WHERE c.`command_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `CONTROL_COMMAND` p WHERE c.`command_id`=p.`command_id`)
UNION ALL
SELECT 'fk_rule_command_rule_id' AS test, COUNT(*) AS failures FROM `RULE_COMMAND` c WHERE c.`rule_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `AUTOMATION_RULE` p WHERE c.`rule_id`=p.`rule_id`)
UNION ALL
SELECT 'fk_scene_command_command_id' AS test, COUNT(*) AS failures FROM `SCENE_COMMAND` c WHERE c.`command_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `CONTROL_COMMAND` p WHERE c.`command_id`=p.`command_id`)
UNION ALL
SELECT 'fk_scene_command_scene_id' AS test, COUNT(*) AS failures FROM `SCENE_COMMAND` c WHERE c.`scene_id` IS NOT NULL AND NOT EXISTS (SELECT 1 FROM `SCENE` p WHERE c.`scene_id`=p.`scene_id`)
UNION ALL
SELECT 'ALERT', ABS(CAST(COUNT(*) AS SIGNED)-200) FROM `ALERT`
UNION ALL
SELECT 'DEVICE_GROUP', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `DEVICE_GROUP`
UNION ALL
SELECT 'ESCALATION_POLICY', ABS(CAST(COUNT(*) AS SIGNED)-1) FROM `ESCALATION_POLICY`
UNION ALL
SELECT 'MANUFACTURER', ABS(CAST(COUNT(*) AS SIGNED)-4) FROM `MANUFACTURER`
UNION ALL
SELECT 'MONITORED_ENTITY', ABS(CAST(COUNT(*) AS SIGNED)-720) FROM `MONITORED_ENTITY`
UNION ALL
SELECT 'ORGANIZATION', ABS(CAST(COUNT(*) AS SIGNED)-10) FROM `ORGANIZATION`
UNION ALL
SELECT 'PAYMENT', ABS(CAST(COUNT(*) AS SIGNED)-570) FROM `PAYMENT`
UNION ALL
SELECT 'PERMISSION', ABS(CAST(COUNT(*) AS SIGNED)-3) FROM `PERMISSION`
UNION ALL
SELECT 'ROLE', ABS(CAST(COUNT(*) AS SIGNED)-3) FROM `ROLE`
UNION ALL
SELECT 'SCENE', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `SCENE`
UNION ALL
SELECT 'TAX_OR_FEE_RULE', ABS(CAST(COUNT(*) AS SIGNED)-1) FROM `TAX_OR_FEE_RULE`
UNION ALL
SELECT 'USER', ABS(CAST(COUNT(*) AS SIGNED)-100) FROM `USER`
UNION ALL
SELECT 'UTILITY_PROVIDER', ABS(CAST(COUNT(*) AS SIGNED)-3) FROM `UTILITY_PROVIDER`
UNION ALL
SELECT 'ALERT_ACKNOWLEDGMENT', ABS(CAST(COUNT(*) AS SIGNED)-200) FROM `ALERT_ACKNOWLEDGMENT`
UNION ALL
SELECT 'AUDIT_LOG_ENTRY', ABS(CAST(COUNT(*) AS SIGNED)-2316) FROM `AUDIT_LOG_ENTRY`
UNION ALL
SELECT 'AUTOMATION_RULE', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `AUTOMATION_RULE`
UNION ALL
SELECT 'BUILDING', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `BUILDING`
UNION ALL
SELECT 'DASHBOARD', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `DASHBOARD`
UNION ALL
SELECT 'DEMAND_RESPONSE_PROGRAM', ABS(CAST(COUNT(*) AS SIGNED)-3) FROM `DEMAND_RESPONSE_PROGRAM`
UNION ALL
SELECT 'EQUIPMENT_MODEL', ABS(CAST(COUNT(*) AS SIGNED)-12) FROM `EQUIPMENT_MODEL`
UNION ALL
SELECT 'ESCALATION_STEP', ABS(CAST(COUNT(*) AS SIGNED)-2) FROM `ESCALATION_STEP`
UNION ALL
SELECT 'FAULT_ALERT', ABS(CAST(COUNT(*) AS SIGNED)-100) FROM `FAULT_ALERT`
UNION ALL
SELECT 'NOTIFICATION_CHANNEL', ABS(CAST(COUNT(*) AS SIGNED)-100) FROM `NOTIFICATION_CHANNEL`
UNION ALL
SELECT 'ROLE_PERMISSION', ABS(CAST(COUNT(*) AS SIGNED)-6) FROM `ROLE_PERMISSION`
UNION ALL
SELECT 'SAVED_REPORT_DEFINITION', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `SAVED_REPORT_DEFINITION`
UNION ALL
SELECT 'TARIFF_PLAN', ABS(CAST(COUNT(*) AS SIGNED)-6) FROM `TARIFF_PLAN`
UNION ALL
SELECT 'THRESHOLD_POLICY', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `THRESHOLD_POLICY`
UNION ALL
SELECT 'USER_ORG_MEMBERSHIP', ABS(CAST(COUNT(*) AS SIGNED)-98) FROM `USER_ORG_MEMBERSHIP`
UNION ALL
SELECT 'USER_PHONE', ABS(CAST(COUNT(*) AS SIGNED)-100) FROM `USER_PHONE`
UNION ALL
SELECT 'USER_SESSION', ABS(CAST(COUNT(*) AS SIGNED)-996) FROM `USER_SESSION`
UNION ALL
SELECT 'ALERT_DELIVERY_LOG', ABS(CAST(COUNT(*) AS SIGNED)-200) FROM `ALERT_DELIVERY_LOG`
UNION ALL
SELECT 'BUILDING_ORGANIZATION', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `BUILDING_ORGANIZATION`
UNION ALL
SELECT 'COMMERCIAL_BUILDING', ABS(CAST(COUNT(*) AS SIGNED)-10) FROM `COMMERCIAL_BUILDING`
UNION ALL
SELECT 'DASHBOARD_BUILDING', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `DASHBOARD_BUILDING`
UNION ALL
SELECT 'DASHBOARD_WIDGET', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `DASHBOARD_WIDGET`
UNION ALL
SELECT 'DEMAND_RESPONSE_EVENT', ABS(CAST(COUNT(*) AS SIGNED)-12) FROM `DEMAND_RESPONSE_EVENT`
UNION ALL
SELECT 'DR_ENROLLMENT', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `DR_ENROLLMENT`
UNION ALL
SELECT 'ENERGY_GOAL', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `ENERGY_GOAL`
UNION ALL
SELECT 'FIRMWARE_RELEASE', ABS(CAST(COUNT(*) AS SIGNED)-12) FROM `FIRMWARE_RELEASE`
UNION ALL
SELECT 'FLOOR', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `FLOOR`
UNION ALL
SELECT 'HARDWARE_ASSET', ABS(CAST(COUNT(*) AS SIGNED)-460) FROM `HARDWARE_ASSET`
UNION ALL
SELECT 'REPORT_BUILDING_SCOPE', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `REPORT_BUILDING_SCOPE`
UNION ALL
SELECT 'REPORT_SCHEDULE', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `REPORT_SCHEDULE`
UNION ALL
SELECT 'RESIDENTIAL_BUILDING', ABS(CAST(COUNT(*) AS SIGNED)-40) FROM `RESIDENTIAL_BUILDING`
UNION ALL
SELECT 'RULE_ACTION', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `RULE_ACTION`
UNION ALL
SELECT 'RULE_CONDITION', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `RULE_CONDITION`
UNION ALL
SELECT 'RULE_TRIGGER', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `RULE_TRIGGER`
UNION ALL
SELECT 'SCHEDULE_OVERRIDE', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `SCHEDULE_OVERRIDE`
UNION ALL
SELECT 'SMART_DEVICE_MODEL', ABS(CAST(COUNT(*) AS SIGNED)-6) FROM `SMART_DEVICE_MODEL`
UNION ALL
SELECT 'TARIFF_TIER', ABS(CAST(COUNT(*) AS SIGNED)-6) FROM `TARIFF_TIER`
UNION ALL
SELECT 'THRESHOLD_ALERT', ABS(CAST(COUNT(*) AS SIGNED)-100) FROM `THRESHOLD_ALERT`
UNION ALL
SELECT 'THRESHOLD_POLICY_ESCALATION_POLICY', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `THRESHOLD_POLICY_ESCALATION_POLICY`
UNION ALL
SELECT 'TIME_OF_USE_WINDOW', ABS(CAST(COUNT(*) AS SIGNED)-9) FROM `TIME_OF_USE_WINDOW`
UNION ALL
SELECT 'USER_BUILDING_ROLE', ABS(CAST(COUNT(*) AS SIGNED)-150) FROM `USER_BUILDING_ROLE`
UNION ALL
SELECT 'UTILITY_ACCOUNT', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `UTILITY_ACCOUNT`
UNION ALL
SELECT 'DR_EVENT_PARTICIPATION', ABS(CAST(COUNT(*) AS SIGNED)-171) FROM `DR_EVENT_PARTICIPATION`
UNION ALL
SELECT 'ELECTRICAL_PANEL', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `ELECTRICAL_PANEL`
UNION ALL
SELECT 'FIRMWARE_UPDATE_JOB', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `FIRMWARE_UPDATE_JOB`
UNION ALL
SELECT 'MAINTENANCE_TICKET', ABS(CAST(COUNT(*) AS SIGNED)-100) FROM `MAINTENANCE_TICKET`
UNION ALL
SELECT 'MONTHLY_BILL', ABS(CAST(COUNT(*) AS SIGNED)-600) FROM `MONTHLY_BILL`
UNION ALL
SELECT 'OVERRIDE_SUSPENDED_RULE', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `OVERRIDE_SUSPENDED_RULE`
UNION ALL
SELECT 'REPORT_SCHEDULE_RECIPIENT', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `REPORT_SCHEDULE_RECIPIENT`
UNION ALL
SELECT 'SMART_DEVICE_MODEL_COMMAND', ABS(CAST(COUNT(*) AS SIGNED)-12) FROM `SMART_DEVICE_MODEL_COMMAND`
UNION ALL
SELECT 'SPACE', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `SPACE`
UNION ALL
SELECT 'TARIFF_SUBSCRIPTION', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `TARIFF_SUBSCRIPTION`
UNION ALL
SELECT 'WARRANTY', ABS(CAST(COUNT(*) AS SIGNED)-157) FROM `WARRANTY`
UNION ALL
SELECT 'BILL_LINE_ITEM', ABS(CAST(COUNT(*) AS SIGNED)-1698) FROM `BILL_LINE_ITEM`
UNION ALL
SELECT 'BILL_TAX_APPLICATION', ABS(CAST(COUNT(*) AS SIGNED)-600) FROM `BILL_TAX_APPLICATION`
UNION ALL
SELECT 'CIRCUIT', ABS(CAST(COUNT(*) AS SIGNED)-160) FROM `CIRCUIT`
UNION ALL
SELECT 'ENVIRONMENTAL_SENSOR', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `ENVIRONMENTAL_SENSOR`
UNION ALL
SELECT 'GATEWAY_HUB', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `GATEWAY_HUB`
UNION ALL
SELECT 'INVERTER', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `INVERTER`
UNION ALL
SELECT 'MAINTENANCE_LOG', ABS(CAST(COUNT(*) AS SIGNED)-100) FROM `MAINTENANCE_LOG`
UNION ALL
SELECT 'MAINTENANCE_TICKET_ALERT', ABS(CAST(COUNT(*) AS SIGNED)-100) FROM `MAINTENANCE_TICKET_ALERT`
UNION ALL
SELECT 'MAINTENANCE_TICKET_USER', ABS(CAST(COUNT(*) AS SIGNED)-100) FROM `MAINTENANCE_TICKET_USER`
UNION ALL
SELECT 'PAYMENT_BILL_ALLOCATION', ABS(CAST(COUNT(*) AS SIGNED)-541) FROM `PAYMENT_BILL_ALLOCATION`
UNION ALL
SELECT 'SMART_DEVICE', ABS(CAST(COUNT(*) AS SIGNED)-160) FROM `SMART_DEVICE`
UNION ALL
SELECT 'UTILITY_METER', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `UTILITY_METER`
UNION ALL
SELECT 'BATTERY_STORAGE', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `BATTERY_STORAGE`
UNION ALL
SELECT 'CALIBRATION_RECORD', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `CALIBRATION_RECORD`
UNION ALL
SELECT 'CONTROL_COMMAND', ABS(CAST(COUNT(*) AS SIGNED)-600) FROM `CONTROL_COMMAND`
UNION ALL
SELECT 'DEVICE_GROUP_MEMBER', ABS(CAST(COUNT(*) AS SIGNED)-160) FROM `DEVICE_GROUP_MEMBER`
UNION ALL
SELECT 'DEVICE_READING', ABS(CAST(COUNT(*) AS SIGNED)-2678) FROM `DEVICE_READING`
UNION ALL
SELECT 'ENVIRONMENTAL_SENSOR_METRIC', ABS(CAST(COUNT(*) AS SIGNED)-100) FROM `ENVIRONMENTAL_SENSOR_METRIC`
UNION ALL
SELECT 'EV_CHARGER', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `EV_CHARGER`
UNION ALL
SELECT 'GENERATION_READING', ABS(CAST(COUNT(*) AS SIGNED)-600) FROM `GENERATION_READING`
UNION ALL
SELECT 'HVAC_DEVICE', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `HVAC_DEVICE`
UNION ALL
SELECT 'METER_READING', ABS(CAST(COUNT(*) AS SIGNED)-1200) FROM `METER_READING`
UNION ALL
SELECT 'RULE_ACTION_DEVICE', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `RULE_ACTION_DEVICE`
UNION ALL
SELECT 'SCENE_DEVICE_SETTING', ABS(CAST(COUNT(*) AS SIGNED)-160) FROM `SCENE_DEVICE_SETTING`
UNION ALL
SELECT 'SENSOR_SAMPLE', ABS(CAST(COUNT(*) AS SIGNED)-600) FROM `SENSOR_SAMPLE`
UNION ALL
SELECT 'SENSOR_READING', ABS(CAST(COUNT(*) AS SIGNED)-1200) FROM `SENSOR_READING`
UNION ALL
SELECT 'SMART_APPLIANCE', ABS(CAST(COUNT(*) AS SIGNED)-60) FROM `SMART_APPLIANCE`
UNION ALL
SELECT 'SMART_DEVICE_CIRCUIT', ABS(CAST(COUNT(*) AS SIGNED)-160) FROM `SMART_DEVICE_CIRCUIT`
UNION ALL
SELECT 'SMART_DEVICE_GATEWAY_HUB', ABS(CAST(COUNT(*) AS SIGNED)-160) FROM `SMART_DEVICE_GATEWAY_HUB`
UNION ALL
SELECT 'SOLAR_ARRAY', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `SOLAR_ARRAY`
UNION ALL
SELECT 'UTILITY_METER_UTILITY_ACCOUNT', ABS(CAST(COUNT(*) AS SIGNED)-50) FROM `UTILITY_METER_UTILITY_ACCOUNT`
UNION ALL
SELECT 'DR_COMMAND', ABS(CAST(COUNT(*) AS SIGNED)-171) FROM `DR_COMMAND`
UNION ALL
SELECT 'EV_CHARGING_SESSION', ABS(CAST(COUNT(*) AS SIGNED)-600) FROM `EV_CHARGING_SESSION`
UNION ALL
SELECT 'MANUAL_COMMAND', ABS(CAST(COUNT(*) AS SIGNED)-115) FROM `MANUAL_COMMAND`
UNION ALL
SELECT 'RULE_COMMAND', ABS(CAST(COUNT(*) AS SIGNED)-157) FROM `RULE_COMMAND`
UNION ALL
SELECT 'SCENE_COMMAND', ABS(CAST(COUNT(*) AS SIGNED)-157) FROM `SCENE_COMMAND`
UNION ALL
SELECT 'v_device_reading_detail', COUNT(*)=0 FROM v_device_reading_detail
UNION ALL
SELECT 'v_hourly_building_device_energy', COUNT(*)=0 FROM v_hourly_building_device_energy
UNION ALL
SELECT 'v_device_energy_by_building', COUNT(*)=0 FROM v_device_energy_by_building
UNION ALL
SELECT 'v_bill_amounts', COUNT(*)=0 FROM v_bill_amounts
UNION ALL
SELECT 'v_monthly_bill_summary', COUNT(*)=0 FROM v_monthly_bill_summary
UNION ALL
SELECT 'device_activity', COUNT(*)=0 FROM device_activity
UNION ALL
SELECT 'account_bill_summary', COUNT(*)=0 FROM account_bill_summary
UNION ALL
SELECT 'v_building_floors', COUNT(*)=0 FROM v_building_floors
UNION ALL
SELECT 'v_alert_state', COUNT(*)=0 FROM v_alert_state
UNION ALL
SELECT 'v_tariff_bands', COUNT(*)=0 FROM v_tariff_bands
UNION ALL
SELECT 'v_bill_lines', COUNT(*)=0 FROM v_bill_lines
UNION ALL
SELECT 'v_command_timing', COUNT(*)=0 FROM v_command_timing
UNION ALL
SELECT 'v_event_timing', COUNT(*)=0 FROM v_event_timing
UNION ALL
SELECT 'v_warranty_state', COUNT(*)=0 FROM v_warranty_state
UNION ALL
SELECT 'v_asset_state', COUNT(*)=0 FROM v_asset_state
UNION ALL
SELECT 'v_ticket_timing', COUNT(*)=0 FROM v_ticket_timing
UNION ALL
SELECT 'v_grid_flow', COUNT(*)=0 FROM v_grid_flow
UNION ALL
SELECT 'v_charge_timing', COUNT(*)=0 FROM v_charge_timing
UNION ALL
SELECT 'v_goal_state', COUNT(*)=0 FROM v_goal_state
UNION ALL
SELECT 'v_sensor_observations', COUNT(*)=0 FROM v_sensor_observations
UNION ALL
SELECT 'v_session_state', COUNT(*)=0 FROM v_session_state
UNION ALL
SELECT 'billing',COUNT(*) FROM v_monthly_bill_summary WHERE balance_due<0 OR total_due<>ROUND(total_due,2) OR tax_total<>ROUND(subtotal*0.05,2)
UNION ALL
SELECT 'payments', COUNT(*) FROM PAYMENT p LEFT JOIN (SELECT payment_id,SUM(allocated_amount) total FROM PAYMENT_BILL_ALLOCATION GROUP BY payment_id) a USING(payment_id) WHERE COALESCE(a.total,0)<>IF(p.payment_status='completed',p.amount_paid,0)
UNION ALL
SELECT 'usage', COUNT(*) FROM MONTHLY_BILL b JOIN UTILITY_METER_UTILITY_ACCOUNT m USING(utility_account_id) WHERE (SELECT SUM(quantity) FROM BILL_LINE_ITEM l WHERE l.bill_id=b.bill_id AND charge_category='energy')<>(SELECT SUM(import_kwh) FROM METER_READING r WHERE r.meter_id=m.target_id AND DATE(r.reading_timestamp) BETWEEN b.period_start_date AND b.period_end_date)
UNION ALL
SELECT 'MONITORED_ENTITY subtype', COUNT(*) FROM MONITORED_ENTITY p WHERE (EXISTS(SELECT 1 FROM BUILDING s WHERE s.target_id=p.target_id)+EXISTS(SELECT 1 FROM HARDWARE_ASSET s WHERE s.target_id=p.target_id)+EXISTS(SELECT 1 FROM SPACE s WHERE s.target_id=p.target_id)+EXISTS(SELECT 1 FROM CIRCUIT s WHERE s.target_id=p.target_id))<>1
UNION ALL
SELECT 'BUILDING subtype', COUNT(*) FROM BUILDING p WHERE (EXISTS(SELECT 1 FROM COMMERCIAL_BUILDING s WHERE s.target_id=p.target_id)+EXISTS(SELECT 1 FROM RESIDENTIAL_BUILDING s WHERE s.target_id=p.target_id))<>1
UNION ALL
SELECT 'HARDWARE_ASSET subtype', COUNT(*) FROM HARDWARE_ASSET p WHERE (EXISTS(SELECT 1 FROM ELECTRICAL_PANEL s WHERE s.target_id=p.target_id)+EXISTS(SELECT 1 FROM GATEWAY_HUB s WHERE s.target_id=p.target_id)+EXISTS(SELECT 1 FROM SMART_DEVICE s WHERE s.target_id=p.target_id)+EXISTS(SELECT 1 FROM UTILITY_METER s WHERE s.target_id=p.target_id)+EXISTS(SELECT 1 FROM ENVIRONMENTAL_SENSOR s WHERE s.target_id=p.target_id)+EXISTS(SELECT 1 FROM INVERTER s WHERE s.target_id=p.target_id)+EXISTS(SELECT 1 FROM BATTERY_STORAGE s WHERE s.target_id=p.target_id))<>1
UNION ALL
SELECT 'ALERT subtype', COUNT(*) FROM ALERT p WHERE (EXISTS(SELECT 1 FROM THRESHOLD_ALERT s WHERE s.alert_id=p.alert_id)+EXISTS(SELECT 1 FROM FAULT_ALERT s WHERE s.alert_id=p.alert_id))<>1
UNION ALL
SELECT 'CONTROL_COMMAND subtype', COUNT(*) FROM CONTROL_COMMAND p WHERE (EXISTS(SELECT 1 FROM MANUAL_COMMAND s WHERE s.command_id=p.command_id)+EXISTS(SELECT 1 FROM RULE_COMMAND s WHERE s.command_id=p.command_id)+EXISTS(SELECT 1 FROM SCENE_COMMAND s WHERE s.command_id=p.command_id)+EXISTS(SELECT 1 FROM DR_COMMAND s WHERE s.command_id=p.command_id))<>1
) checks_run WHERE failures <> 0;
