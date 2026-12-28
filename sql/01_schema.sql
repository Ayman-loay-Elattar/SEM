-- Smart Home Energy Management System (SHEMS), MySQL 8.0
DROP DATABASE IF EXISTS smart_home_energy_management;
CREATE DATABASE smart_home_energy_management CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE smart_home_energy_management;
SET NAMES utf8mb4;

CREATE TABLE `ALERT` (
  `alert_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `alert_code` VARCHAR(120) NOT NULL,
  `severity` VARCHAR(120) NOT NULL,
  `triggered_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `resolved_at` DATETIME(3) NULL,
  PRIMARY KEY (`alert_id`),
  KEY `ix_alert_search_severity` (`severity`),
  KEY `ix_alert_search_triggered_at` (`triggered_at`),
  KEY `ix_alert_search_resolved_at` (`resolved_at`),
  CHECK (`resolved_at` IS NULL OR `resolved_at` >= `triggered_at`)
) ENGINE=InnoDB;

CREATE TABLE `DEVICE_GROUP` (
  `group_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `group_name` VARCHAR(120) NOT NULL,
  `group_type` VARCHAR(120) NOT NULL,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`group_id`)
) ENGINE=InnoDB;

CREATE TABLE `ESCALATION_POLICY` (
  `escalation_policy_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `policy_name` VARCHAR(255) NOT NULL,
  `repeat_interval_min` INT NOT NULL,
  PRIMARY KEY (`escalation_policy_id`)
) ENGINE=InnoDB;

CREATE TABLE `MANUFACTURER` (
  `manufacturer_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `manufacturer_name` VARCHAR(255) NOT NULL,
  `support_email` VARCHAR(254) NULL,
  `support_url` VARCHAR(500) NULL,
  `country_of_origin` VARCHAR(255) NOT NULL,
  PRIMARY KEY (`manufacturer_id`)
) ENGINE=InnoDB;

CREATE TABLE `MONITORED_ENTITY` (
  `target_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(120) NOT NULL,
  PRIMARY KEY (`target_id`)
) ENGINE=InnoDB;

CREATE TABLE `ORGANIZATION` (
  `org_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `org_name` VARCHAR(120) NOT NULL,
  `tax_id` VARCHAR(64) NULL,
  `industry_type` VARCHAR(120) NULL,
  `billing_email` VARCHAR(254) NULL,
  `website` VARCHAR(500) NULL,
  PRIMARY KEY (`org_id`),
  UNIQUE KEY `uq_organization_tax_id` (`tax_id`)
) ENGINE=InnoDB;

CREATE TABLE `PAYMENT` (
  `payment_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `payment_date` DATE NOT NULL,
  `amount_paid` DECIMAL(14,2) NOT NULL,
  `payment_method` VARCHAR(120) NOT NULL,
  `transaction_ref` VARCHAR(128) NOT NULL,
  `payment_status` VARCHAR(120) NOT NULL,
  CHECK (payment_status IN ('completed','pending','failed','cancelled','refunded')),
  PRIMARY KEY (`payment_id`),
  UNIQUE KEY `uq_payment_transaction_ref` (`transaction_ref`),
  KEY `ix_payment_search_payment_date` (`payment_date`),
  KEY `ix_payment_search_payment_status` (`payment_status`),
  CHECK (`amount_paid` >= 0)
) ENGINE=InnoDB;

CREATE TABLE `PERMISSION` (
  `permission_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `permission_code` VARCHAR(120) NOT NULL,
  `resource_scope` VARCHAR(120) NOT NULL,
  `action_type` VARCHAR(120) NOT NULL,
  PRIMARY KEY (`permission_id`),
  UNIQUE KEY `uq_permission_permission_code` (`permission_code`)
) ENGINE=InnoDB;

CREATE TABLE `ROLE` (
  `role_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `role_name` VARCHAR(120) NOT NULL,
  `description` TEXT NULL,
  `is_system_default` BOOLEAN NOT NULL,
  CHECK (`is_system_default` IN (0,1)),
  PRIMARY KEY (`role_id`)
) ENGINE=InnoDB;

CREATE TABLE `SCENE` (
  `scene_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `scene_name` VARCHAR(255) NOT NULL,
  `icon_code` VARCHAR(120) NULL,
  `description` TEXT NULL,
  PRIMARY KEY (`scene_id`)
) ENGINE=InnoDB;

CREATE TABLE `TAX_OR_FEE_RULE` (
  `tax_rule_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `fee_name` VARCHAR(120) NOT NULL,
  `calculation_type` VARCHAR(120) NOT NULL,
  `rate_or_amount` DECIMAL(14,4) NOT NULL,
  `jurisdiction` VARCHAR(120) NOT NULL,
  CHECK (rate_or_amount>=0 AND calculation_type IN ('percentage','fixed')),
  PRIMARY KEY (`tax_rule_id`)
) ENGINE=InnoDB;

CREATE TABLE `USER` (
  `user_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `full_name` VARCHAR(120) NOT NULL,
  `email` VARCHAR(254) NOT NULL,
  `password_hash` VARCHAR(255) NOT NULL,
  `account_status` VARCHAR(120) NOT NULL DEFAULT 'active',
  `preferred_language` VARCHAR(10) NULL DEFAULT 'en',
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  CHECK (account_status IN ('active','pending','suspended','disabled','closed')),
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `uq_user_email` (`email`),
  KEY `ix_user_search_account_status` (`account_status`),
  KEY `ix_user_search_created_at` (`created_at`)
) ENGINE=InnoDB;

CREATE TABLE `UTILITY_PROVIDER` (
  `provider_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `provider_name` VARCHAR(120) NOT NULL,
  `service_region` VARCHAR(255) NOT NULL,
  `support_phone` VARCHAR(128) NULL,
  `website` VARCHAR(500) NULL,
  PRIMARY KEY (`provider_id`)
) ENGINE=InnoDB;

CREATE TABLE `ALERT_ACKNOWLEDGMENT` (
  `ack_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `ack_type` VARCHAR(120) NOT NULL,
  `comment` TEXT NULL,
  `acknowledged_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `snooze_until` DATETIME(3) NULL,
  `alert_id` BIGINT UNSIGNED NOT NULL,
  `acknowledged_by_user_id` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`ack_id`),
  CONSTRAINT `fk_alert_acknowledgment_alert_id` FOREIGN KEY (`alert_id`) REFERENCES `ALERT` (`alert_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_alert_acknowledgment_acknowledged_by_user_id` FOREIGN KEY (`acknowledged_by_user_id`) REFERENCES `USER` (`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_alert_acknowledgment_alert_id` (`alert_id`),
  KEY `ix_alert_acknowledgment_acknowledged_by_user_id` (`acknowledged_by_user_id`)
) ENGINE=InnoDB;

CREATE TABLE `AUDIT_LOG_ENTRY` (
  `audit_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `action_verb` VARCHAR(120) NOT NULL,
  `target_entity_type` VARCHAR(120) NOT NULL,
  `target_entity_id` BIGINT UNSIGNED NOT NULL,
  `occurred_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `change_payload` JSON NOT NULL,
  `performed_by_user_id` BIGINT UNSIGNED NULL,
  PRIMARY KEY (`audit_id`),
  CONSTRAINT `fk_audit_log_entry_performed_by_user_id` FOREIGN KEY (`performed_by_user_id`) REFERENCES `USER` (`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_audit_log_entry_performed_by_user_id` (`performed_by_user_id`),
  KEY `ix_audit_log_entry_search_occurred_at` (`occurred_at`)
) ENGINE=InnoDB;

CREATE TABLE `AUTOMATION_RULE` (
  `rule_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `rule_name` VARCHAR(255) NOT NULL,
  `description` TEXT NULL,
  `is_enabled` BOOLEAN NOT NULL,
  `priority_order` INT NOT NULL,
  `logic_operator` VARCHAR(120) NOT NULL,
  `cooldown_seconds` INT NOT NULL,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `created_by_user_id` BIGINT UNSIGNED NOT NULL,
  CHECK (`is_enabled` IN (0,1)),
  CHECK (logic_operator IN ('AND','OR') AND cooldown_seconds>=0 AND priority_order>=0),
  PRIMARY KEY (`rule_id`),
  CONSTRAINT `fk_automation_rule_created_by_user_id` FOREIGN KEY (`created_by_user_id`) REFERENCES `USER` (`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_automation_rule_created_by_user_id` (`created_by_user_id`)
) ENGINE=InnoDB;

CREATE TABLE `BUILDING` (
  `target_id` BIGINT UNSIGNED NOT NULL,
  `street_address` VARCHAR(120) NOT NULL,
  `city` VARCHAR(120) NOT NULL,
  `postal_code` VARCHAR(128) NOT NULL,
  `country` VARCHAR(10) NOT NULL,
  `latitude` DECIMAL(14,4) NOT NULL,
  `longitude` DECIMAL(14,4) NOT NULL,
  `time_zone` VARCHAR(120) NOT NULL,
  `gross_area_sqm` DECIMAL(14,4) NOT NULL,
  `year_built` INT NOT NULL,
  PRIMARY KEY (`target_id`),
  CONSTRAINT `fk_building_target_id` FOREIGN KEY (`target_id`) REFERENCES `MONITORED_ENTITY` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_building_search_city` (`city`),
  KEY `ix_building_search_country` (`country`),
  CHECK (`latitude` BETWEEN -90 AND 90),
  CHECK (`longitude` BETWEEN -180 AND 180),
  CHECK (`gross_area_sqm` > 0)
) ENGINE=InnoDB;

CREATE TABLE `DASHBOARD` (
  `dashboard_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `dashboard_name` VARCHAR(255) NOT NULL,
  `is_shared` BOOLEAN NOT NULL,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `owner_user_id` BIGINT UNSIGNED NOT NULL,
  CHECK (`is_shared` IN (0,1)),
  PRIMARY KEY (`dashboard_id`),
  CONSTRAINT `fk_dashboard_owner_user_id` FOREIGN KEY (`owner_user_id`) REFERENCES `USER` (`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_dashboard_owner_user_id` (`owner_user_id`)
) ENGINE=InnoDB;

CREATE TABLE `DEMAND_RESPONSE_PROGRAM` (
  `dr_program_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `program_name` VARCHAR(120) NOT NULL,
  `incentive_rate_per_kwh` DECIMAL(14,4) NOT NULL,
  `max_events_per_year` INT NOT NULL,
  `notice_lead_time_min` INT NOT NULL,
  `provider_id` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`dr_program_id`),
  CONSTRAINT `fk_demand_response_program_provider_id` FOREIGN KEY (`provider_id`) REFERENCES `UTILITY_PROVIDER` (`provider_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_demand_response_program_provider_id` (`provider_id`)
) ENGINE=InnoDB;

CREATE TABLE `EQUIPMENT_MODEL` (
  `model_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `model_number` VARCHAR(120) NOT NULL,
  `spec_sheet_url` VARCHAR(500) NOT NULL,
  `manufacturer_id` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`model_id`),
  CONSTRAINT `fk_equipment_model_manufacturer_id` FOREIGN KEY (`manufacturer_id`) REFERENCES `MANUFACTURER` (`manufacturer_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_equipment_model_manufacturer_id` (`manufacturer_id`)
) ENGINE=InnoDB;

CREATE TABLE `ESCALATION_STEP` (
  `escalation_policy_id` BIGINT UNSIGNED NOT NULL,
  `step_number` INT NOT NULL,
  `wait_minutes` INT NOT NULL,
  `notify_method` VARCHAR(120) NOT NULL,
  `notify_role_id` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`escalation_policy_id`, `step_number`),
  CONSTRAINT `fk_escalation_step_escalation_policy_id` FOREIGN KEY (`escalation_policy_id`) REFERENCES `ESCALATION_POLICY` (`escalation_policy_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_escalation_step_notify_role_id` FOREIGN KEY (`notify_role_id`) REFERENCES `ROLE` (`role_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_escalation_step_notify_role_id` (`notify_role_id`)
) ENGINE=InnoDB;

CREATE TABLE `FAULT_ALERT` (
  `alert_id` BIGINT UNSIGNED NOT NULL,
  `fault_code` VARCHAR(120) NOT NULL,
  `diagnostics_payload` JSON NOT NULL,
  `target_id` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`alert_id`),
  CONSTRAINT `fk_fault_alert_alert_id` FOREIGN KEY (`alert_id`) REFERENCES `ALERT` (`alert_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_fault_alert_target_id` FOREIGN KEY (`target_id`) REFERENCES `MONITORED_ENTITY` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_fault_alert_target_id` (`target_id`)
) ENGINE=InnoDB;

CREATE TABLE `NOTIFICATION_CHANNEL` (
  `user_id` BIGINT UNSIGNED NOT NULL,
  `channel_seq` INT NOT NULL,
  `channel_type` VARCHAR(120) NOT NULL,
  `destination_address` VARCHAR(128) NOT NULL,
  `is_verified` BOOLEAN NOT NULL,
  `quiet_hours_start` TIME NULL,
  `quiet_hours_end` TIME NULL,
  CHECK (`is_verified` IN (0,1)),
  PRIMARY KEY (`user_id`, `channel_seq`),
  CONSTRAINT `fk_notification_channel_user_id` FOREIGN KEY (`user_id`) REFERENCES `USER` (`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE `ROLE_PERMISSION` (
  `role_id` BIGINT UNSIGNED NOT NULL,
  `permission_id` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`role_id`, `permission_id`),
  CONSTRAINT `fk_role_permission_role_id` FOREIGN KEY (`role_id`) REFERENCES `ROLE` (`role_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_role_permission_permission_id` FOREIGN KEY (`permission_id`) REFERENCES `PERMISSION` (`permission_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE `SAVED_REPORT_DEFINITION` (
  `report_def_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `report_name` VARCHAR(255) NOT NULL,
  `report_type` VARCHAR(120) NOT NULL,
  `filter_criteria_json` JSON NOT NULL,
  `time_granularity` VARCHAR(120) NOT NULL,
  `top_n_limit` INT NOT NULL,
  `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `created_by_user_id` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`report_def_id`),
  CONSTRAINT `fk_saved_report_definition_created_by_user_id` FOREIGN KEY (`created_by_user_id`) REFERENCES `USER` (`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_saved_report_definition_created_by_user_id` (`created_by_user_id`)
) ENGINE=InnoDB;

CREATE TABLE `TARIFF_PLAN` (
  `tariff_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tariff_name` VARCHAR(120) NOT NULL,
  `tariff_type` VARCHAR(120) NOT NULL,
  `currency_code` VARCHAR(10) NOT NULL,
  `fixed_monthly_charge` DECIMAL(14,4) NOT NULL,
  `effective_from` DATE NOT NULL,
  `effective_to` DATE NULL,
  `provider_id` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`tariff_id`),
  CONSTRAINT `fk_tariff_plan_provider_id` FOREIGN KEY (`provider_id`) REFERENCES `UTILITY_PROVIDER` (`provider_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_tariff_plan_provider_id` (`provider_id`),
  CHECK (`fixed_monthly_charge` >= 0),
  CHECK (`effective_to` IS NULL OR `effective_to` >= `effective_from`)
) ENGINE=InnoDB;

CREATE TABLE `THRESHOLD_POLICY` (
  `policy_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `policy_name` VARCHAR(255) NOT NULL,
  `metric_type` VARCHAR(120) NOT NULL,
  `upper_limit` DECIMAL(14,4) NULL,
  `lower_limit` DECIMAL(14,4) NULL,
  `evaluation_window_min` INT NOT NULL,
  `severity_level` VARCHAR(120) NOT NULL,
  `is_active` BOOLEAN NOT NULL,
  `target_id` BIGINT UNSIGNED NOT NULL,
  CHECK (`is_active` IN (0,1)),
  CHECK ((upper_limit IS NOT NULL OR lower_limit IS NOT NULL) AND (upper_limit IS NULL OR lower_limit IS NULL OR upper_limit>lower_limit)),
  PRIMARY KEY (`policy_id`),
  CONSTRAINT `fk_threshold_policy_target_id` FOREIGN KEY (`target_id`) REFERENCES `MONITORED_ENTITY` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_threshold_policy_target_id` (`target_id`),
  KEY `ix_threshold_policy_search_severity_level` (`severity_level`),
  KEY `ix_threshold_policy_search_is_active` (`is_active`),
  CHECK (`evaluation_window_min` > 0)
) ENGINE=InnoDB;

CREATE TABLE `USER_ORG_MEMBERSHIP` (
  `user_id` BIGINT UNSIGNED NOT NULL,
  `org_id` BIGINT UNSIGNED NOT NULL,
  `role_id` BIGINT UNSIGNED NOT NULL,
  `joined_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `job_title` VARCHAR(255) NOT NULL,
  PRIMARY KEY (`user_id`, `org_id`, `role_id`, `joined_at`),
  CONSTRAINT `fk_user_org_membership_user_id` FOREIGN KEY (`user_id`) REFERENCES `USER` (`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_user_org_membership_org_id` FOREIGN KEY (`org_id`) REFERENCES `ORGANIZATION` (`org_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_user_org_membership_role_id` FOREIGN KEY (`role_id`) REFERENCES `ROLE` (`role_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE `USER_PHONE` (
  `user_id` BIGINT UNSIGNED NOT NULL,
  `phone_number` VARCHAR(128) NOT NULL,
  PRIMARY KEY (`user_id`, `phone_number`),
  CONSTRAINT `fk_user_phone_user_id` FOREIGN KEY (`user_id`) REFERENCES `USER` (`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE `USER_SESSION` (
  `session_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `token_hash` CHAR(64) NOT NULL,
  `ip_address` VARCHAR(128) NOT NULL,
  `user_agent` TEXT NOT NULL,
  `issued_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `expires_at` DATETIME(3) NULL,
  `revoked_at` DATETIME(3) NULL,
  `user_id` BIGINT UNSIGNED NOT NULL,
  CHECK ((expires_at IS NULL OR expires_at>issued_at) AND (revoked_at IS NULL OR revoked_at>=issued_at)),
  PRIMARY KEY (`session_id`),
  CONSTRAINT `fk_user_session_user_id` FOREIGN KEY (`user_id`) REFERENCES `USER` (`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  UNIQUE KEY `uq_user_session_token_hash` (`token_hash`),
  KEY `ix_user_session_user_id` (`user_id`),
  KEY `ix_user_session_search_expires_at` (`expires_at`)
) ENGINE=InnoDB;

CREATE TABLE `ALERT_DELIVERY_LOG` (
  `alert_id` BIGINT UNSIGNED NOT NULL,
  `delivery_seq` INT NOT NULL,
  `sent_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `delivery_status` VARCHAR(120) NOT NULL,
  `error_message` VARCHAR(255) NULL,
  `channel_user_id` BIGINT UNSIGNED NOT NULL,
  `channel_seq` INT NOT NULL,
  PRIMARY KEY (`alert_id`, `delivery_seq`),
  CONSTRAINT `fk_alert_delivery_log_owner` FOREIGN KEY (`channel_user_id`, `channel_seq`) REFERENCES `NOTIFICATION_CHANNEL` (`user_id`, `channel_seq`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_alert_delivery_log_owner` (`channel_user_id`, `channel_seq`),
  CONSTRAINT `fk_alert_delivery_log_alert_id` FOREIGN KEY (`alert_id`) REFERENCES `ALERT` (`alert_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE `BUILDING_ORGANIZATION` (
  `target_id` BIGINT UNSIGNED NOT NULL,
  `org_id` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`target_id`),
  CONSTRAINT `fk_building_organization_target_id` FOREIGN KEY (`target_id`) REFERENCES `BUILDING` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_building_organization_org_id` FOREIGN KEY (`org_id`) REFERENCES `ORGANIZATION` (`org_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_building_organization_org_id` (`org_id`)
) ENGINE=InnoDB;

CREATE TABLE `COMMERCIAL_BUILDING` (
  `target_id` BIGINT UNSIGNED NOT NULL,
  `commercial_category` VARCHAR(120) NOT NULL,
  `operating_hours_start` TIME NOT NULL,
  `operating_hours_end` TIME NOT NULL,
  `target_energy_star_score` DECIMAL(14,4) NOT NULL,
  PRIMARY KEY (`target_id`),
  CONSTRAINT `fk_commercial_building_target_id` FOREIGN KEY (`target_id`) REFERENCES `BUILDING` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CHECK (`target_energy_star_score` BETWEEN 0 AND 100)
) ENGINE=InnoDB;

CREATE TABLE `DASHBOARD_BUILDING` (
  `dashboard_id` BIGINT UNSIGNED NOT NULL,
  `building_id` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`dashboard_id`),
  CONSTRAINT `fk_dashboard_building_dashboard_id` FOREIGN KEY (`dashboard_id`) REFERENCES `DASHBOARD` (`dashboard_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_dashboard_building_building_id` FOREIGN KEY (`building_id`) REFERENCES `BUILDING` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_dashboard_building_building_id` (`building_id`)
) ENGINE=InnoDB;

CREATE TABLE `DASHBOARD_WIDGET` (
  `dashboard_id` BIGINT UNSIGNED NOT NULL,
  `widget_seq` INT NOT NULL,
  `widget_title` VARCHAR(255) NOT NULL,
  `chart_type` VARCHAR(120) NOT NULL,
  `metric_query` TEXT NOT NULL,
  `refresh_interval_sec` INT NOT NULL,
  `grid_position` TEXT NULL,
  PRIMARY KEY (`dashboard_id`, `widget_seq`),
  CONSTRAINT `fk_dashboard_widget_dashboard_id` FOREIGN KEY (`dashboard_id`) REFERENCES `DASHBOARD` (`dashboard_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE `DEMAND_RESPONSE_EVENT` (
  `dr_event_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `event_start` DATETIME(3) NOT NULL,
  `event_end` DATETIME(3) NOT NULL,
  `requested_reduction_kw` DECIMAL(14,4) NOT NULL,
  `event_status` VARCHAR(120) NOT NULL,
  `dr_program_id` BIGINT UNSIGNED NOT NULL,
  CHECK (event_end>event_start AND requested_reduction_kw>0),
  PRIMARY KEY (`dr_event_id`),
  CONSTRAINT `fk_demand_response_event_dr_program_id` FOREIGN KEY (`dr_program_id`) REFERENCES `DEMAND_RESPONSE_PROGRAM` (`dr_program_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_demand_response_event_dr_program_id` (`dr_program_id`)
) ENGINE=InnoDB;

CREATE TABLE `DR_ENROLLMENT` (
  `building_id` BIGINT UNSIGNED NOT NULL,
  `dr_program_id` BIGINT UNSIGNED NOT NULL,
  `enrolled_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `committed_reduction_kw` DECIMAL(14,4) NOT NULL,
  `opt_in_status` BOOLEAN NOT NULL,
  CHECK (`opt_in_status` IN (0,1)),
  PRIMARY KEY (`building_id`, `dr_program_id`, `enrolled_at`),
  CONSTRAINT `fk_dr_enrollment_building_id` FOREIGN KEY (`building_id`) REFERENCES `BUILDING` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_dr_enrollment_dr_program_id` FOREIGN KEY (`dr_program_id`) REFERENCES `DEMAND_RESPONSE_PROGRAM` (`dr_program_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE `ENERGY_GOAL` (
  `goal_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `goal_name` VARCHAR(255) NOT NULL,
  `metric_type` VARCHAR(120) NOT NULL,
  `target_value` DECIMAL(14,4) NOT NULL,
  `period_start` DATE NOT NULL,
  `period_end` DATE NOT NULL,
  `building_id` BIGINT UNSIGNED NOT NULL,
  CHECK (period_end >= period_start),
  CHECK (target_value>0),
  PRIMARY KEY (`goal_id`),
  CONSTRAINT `fk_energy_goal_building_id` FOREIGN KEY (`building_id`) REFERENCES `BUILDING` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_energy_goal_building_id` (`building_id`)
) ENGINE=InnoDB;

CREATE TABLE `FIRMWARE_RELEASE` (
  `model_id` BIGINT UNSIGNED NOT NULL,
  `version_number` VARCHAR(120) NOT NULL,
  `release_date` DATE NOT NULL,
  `checksum_sha256` CHAR(64) NOT NULL,
  `release_notes` TEXT NOT NULL,
  `is_mandatory` BOOLEAN NOT NULL,
  CHECK (`is_mandatory` IN (0,1)),
  PRIMARY KEY (`model_id`, `version_number`),
  CONSTRAINT `fk_firmware_release_model_id` FOREIGN KEY (`model_id`) REFERENCES `EQUIPMENT_MODEL` (`model_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE `FLOOR` (
  `building_id` BIGINT UNSIGNED NOT NULL,
  `floor_number` INT NOT NULL,
  `floor_label` VARCHAR(120) NOT NULL,
  `area_sqm` DECIMAL(14,4) NOT NULL,
  CHECK (area_sqm>0),
  PRIMARY KEY (`building_id`, `floor_number`),
  CONSTRAINT `fk_floor_building_id` FOREIGN KEY (`building_id`) REFERENCES `BUILDING` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE `HARDWARE_ASSET` (
  `target_id` BIGINT UNSIGNED NOT NULL,
  `serial_number` VARCHAR(128) NOT NULL,
  `install_date` DATE NOT NULL,
  `operational_state` VARCHAR(120) NOT NULL,
  `model_id` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`target_id`),
  CONSTRAINT `fk_hardware_asset_target_id` FOREIGN KEY (`target_id`) REFERENCES `MONITORED_ENTITY` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_hardware_asset_model_id` FOREIGN KEY (`model_id`) REFERENCES `EQUIPMENT_MODEL` (`model_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  UNIQUE KEY `uq_hardware_asset_serial_number` (`serial_number`),
  KEY `ix_hardware_asset_model_id` (`model_id`)
) ENGINE=InnoDB;

CREATE TABLE `REPORT_BUILDING_SCOPE` (
  `report_def_id` BIGINT UNSIGNED NOT NULL,
  `building_id` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`report_def_id`, `building_id`),
  CONSTRAINT `fk_report_building_scope_report_def_id` FOREIGN KEY (`report_def_id`) REFERENCES `SAVED_REPORT_DEFINITION` (`report_def_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_report_building_scope_building_id` FOREIGN KEY (`building_id`) REFERENCES `BUILDING` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE `REPORT_SCHEDULE` (
  `report_schedule_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `cron_expression` VARCHAR(255) NULL,
  `output_format` VARCHAR(120) NOT NULL,
  `is_active` BOOLEAN NOT NULL,
  `last_run_at` DATETIME(3) NULL,
  `report_def_id` BIGINT UNSIGNED NOT NULL,
  CHECK (`is_active` IN (0,1)),
  PRIMARY KEY (`report_schedule_id`),
  CONSTRAINT `fk_report_schedule_report_def_id` FOREIGN KEY (`report_def_id`) REFERENCES `SAVED_REPORT_DEFINITION` (`report_def_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_report_schedule_report_def_id` (`report_def_id`)
) ENGINE=InnoDB;

CREATE TABLE `RESIDENTIAL_BUILDING` (
  `target_id` BIGINT UNSIGNED NOT NULL,
  `dwelling_type` VARCHAR(120) NOT NULL,
  `occupant_count` INT NOT NULL,
  PRIMARY KEY (`target_id`),
  CONSTRAINT `fk_residential_building_target_id` FOREIGN KEY (`target_id`) REFERENCES `BUILDING` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CHECK (`occupant_count` >= 0)
) ENGINE=InnoDB;

CREATE TABLE `RULE_ACTION` (
  `rule_id` BIGINT UNSIGNED NOT NULL,
  `action_seq` INT NOT NULL,
  `command_name` VARCHAR(120) NOT NULL,
  `command_parameters` JSON NOT NULL,
  `delay_seconds` INT NOT NULL,
  CHECK (delay_seconds>=0),
  PRIMARY KEY (`rule_id`, `action_seq`),
  CONSTRAINT `fk_rule_action_rule_id` FOREIGN KEY (`rule_id`) REFERENCES `AUTOMATION_RULE` (`rule_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE `RULE_CONDITION` (
  `rule_id` BIGINT UNSIGNED NOT NULL,
  `condition_seq` INT NOT NULL,
  `metric_name` VARCHAR(120) NOT NULL,
  `comparison_operator` VARCHAR(120) NOT NULL,
  `threshold_value` DECIMAL(14,4) NOT NULL,
  `unit` VARCHAR(120) NOT NULL,
  `target_id` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`rule_id`, `condition_seq`),
  CONSTRAINT `fk_rule_condition_rule_id` FOREIGN KEY (`rule_id`) REFERENCES `AUTOMATION_RULE` (`rule_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_rule_condition_target_id` FOREIGN KEY (`target_id`) REFERENCES `MONITORED_ENTITY` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_rule_condition_target_id` (`target_id`)
) ENGINE=InnoDB;

CREATE TABLE `RULE_TRIGGER` (
  `rule_id` BIGINT UNSIGNED NOT NULL,
  `trigger_seq` INT NOT NULL,
  `trigger_type` VARCHAR(120) NOT NULL,
  `cron_expression` VARCHAR(255) NULL,
  `event_source_type` VARCHAR(120) NULL,
  CHECK ((trigger_type='schedule' AND NULLIF(TRIM(cron_expression),'') IS NOT NULL AND event_source_type IS NULL) OR (trigger_type='event' AND NULLIF(TRIM(event_source_type),'') IS NOT NULL AND cron_expression IS NULL)),
  PRIMARY KEY (`rule_id`, `trigger_seq`),
  CONSTRAINT `fk_rule_trigger_rule_id` FOREIGN KEY (`rule_id`) REFERENCES `AUTOMATION_RULE` (`rule_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE `SCHEDULE_OVERRIDE` (
  `override_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `reason` VARCHAR(255) NOT NULL,
  `start_at` DATETIME(3) NOT NULL,
  `end_at` DATETIME(3) NULL,
  `override_mode` VARCHAR(120) NOT NULL,
  `building_id` BIGINT UNSIGNED NOT NULL,
  CHECK (end_at IS NULL OR end_at>start_at),
  PRIMARY KEY (`override_id`),
  CONSTRAINT `fk_schedule_override_building_id` FOREIGN KEY (`building_id`) REFERENCES `BUILDING` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_schedule_override_building_id` (`building_id`)
) ENGINE=InnoDB;

CREATE TABLE `SMART_DEVICE_MODEL` (
  `model_id` BIGINT UNSIGNED NOT NULL,
  `rated_power_watts` DECIMAL(14,4) NOT NULL,
  `standby_power_watts` DECIMAL(14,4) NOT NULL,
  `communication_protocol` VARCHAR(120) NOT NULL,
  PRIMARY KEY (`model_id`),
  CONSTRAINT `fk_smart_device_model_model_id` FOREIGN KEY (`model_id`) REFERENCES `EQUIPMENT_MODEL` (`model_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CHECK (`rated_power_watts` >= 0 AND `standby_power_watts` >= 0)
) ENGINE=InnoDB;

CREATE TABLE `TARIFF_TIER` (
  `tariff_id` BIGINT UNSIGNED NOT NULL,
  `tier_number` INT NOT NULL,
  `max_kwh` DECIMAL(14,4) NULL,
  `rate_per_kwh` DECIMAL(14,4) NOT NULL,
  PRIMARY KEY (`tariff_id`, `tier_number`),
  CONSTRAINT `fk_tariff_tier_tariff_id` FOREIGN KEY (`tariff_id`) REFERENCES `TARIFF_PLAN` (`tariff_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CHECK (`tier_number` > 0 AND `rate_per_kwh` >= 0),
  CHECK (`max_kwh` IS NULL OR `max_kwh` > 0)
) ENGINE=InnoDB;

CREATE TABLE `THRESHOLD_ALERT` (
  `alert_id` BIGINT UNSIGNED NOT NULL,
  `observed_value` DECIMAL(14,4) NOT NULL,
  `breached_limit_value` DECIMAL(14,4) NOT NULL,
  `policy_id` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`alert_id`),
  CONSTRAINT `fk_threshold_alert_alert_id` FOREIGN KEY (`alert_id`) REFERENCES `ALERT` (`alert_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_threshold_alert_policy_id` FOREIGN KEY (`policy_id`) REFERENCES `THRESHOLD_POLICY` (`policy_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_threshold_alert_policy_id` (`policy_id`)
) ENGINE=InnoDB;

CREATE TABLE `THRESHOLD_POLICY_ESCALATION_POLICY` (
  `policy_id` BIGINT UNSIGNED NOT NULL,
  `escalation_policy_id` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`policy_id`),
  CONSTRAINT `fk_threshold_policy_escalation_policy_policy_id` FOREIGN KEY (`policy_id`) REFERENCES `THRESHOLD_POLICY` (`policy_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_threshold_policy_escalation_policy_escalation_policy_id` FOREIGN KEY (`escalation_policy_id`) REFERENCES `ESCALATION_POLICY` (`escalation_policy_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_threshold_policy_escalation_policy_escalation_policy_id` (`escalation_policy_id`)
) ENGINE=InnoDB;

CREATE TABLE `TIME_OF_USE_WINDOW` (
  `tariff_id` BIGINT UNSIGNED NOT NULL,
  `window_code` VARCHAR(120) NOT NULL,
  `season_name` VARCHAR(120) NOT NULL,
  `day_type` VARCHAR(120) NOT NULL,
  `start_time` TIME NOT NULL,
  `end_time` TIME NOT NULL,
  `rate_per_kwh` DECIMAL(14,4) NOT NULL,
  `demand_charge_per_kw` DECIMAL(14,4) NOT NULL,
  CHECK (start_time>=0 AND end_time>start_time AND end_time<='24:00:00' AND rate_per_kwh>=0 AND demand_charge_per_kw>=0),
  PRIMARY KEY (`tariff_id`, `window_code`),
  CONSTRAINT `fk_time_of_use_window_tariff_id` FOREIGN KEY (`tariff_id`) REFERENCES `TARIFF_PLAN` (`tariff_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE `USER_BUILDING_ROLE` (
  `user_id` BIGINT UNSIGNED NOT NULL,
  `building_id` BIGINT UNSIGNED NOT NULL,
  `role_id` BIGINT UNSIGNED NOT NULL,
  `assigned_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `expires_at` DATETIME(3) NULL,
  CHECK (expires_at IS NULL OR expires_at>assigned_at),
  PRIMARY KEY (`user_id`, `building_id`, `role_id`, `assigned_at`),
  CONSTRAINT `fk_user_building_role_user_id` FOREIGN KEY (`user_id`) REFERENCES `USER` (`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_user_building_role_building_id` FOREIGN KEY (`building_id`) REFERENCES `BUILDING` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_user_building_role_role_id` FOREIGN KEY (`role_id`) REFERENCES `ROLE` (`role_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE `UTILITY_ACCOUNT` (
  `utility_account_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `account_number` VARCHAR(128) NOT NULL,
  `customer_name` VARCHAR(120) NOT NULL,
  `customer_type` VARCHAR(120) NOT NULL,
  `contract_start_date` DATE NOT NULL,
  `contract_end_date` DATE NULL,
  `account_status` VARCHAR(120) NOT NULL,
  `building_id` BIGINT UNSIGNED NOT NULL,
  CHECK (account_status IN ('active','pending','suspended','closed')),
  CHECK (contract_end_date IS NULL OR contract_end_date >= contract_start_date),
  PRIMARY KEY (`utility_account_id`),
  CONSTRAINT `fk_utility_account_building_id` FOREIGN KEY (`building_id`) REFERENCES `BUILDING` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  UNIQUE KEY `uq_utility_account_account_number` (`account_number`),
  KEY `ix_utility_account_building_id` (`building_id`),
  KEY `ix_utility_account_search_account_status` (`account_status`)
) ENGINE=InnoDB;

CREATE TABLE `DR_EVENT_PARTICIPATION` (
  `building_id` BIGINT UNSIGNED NOT NULL,
  `dr_event_id` BIGINT UNSIGNED NOT NULL,
  `response_status` VARCHAR(120) NOT NULL,
  `actual_reduction_kw` DECIMAL(14,4) NOT NULL,
  PRIMARY KEY (`building_id`, `dr_event_id`),
  CONSTRAINT `fk_dr_event_participation_building_id` FOREIGN KEY (`building_id`) REFERENCES `BUILDING` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_dr_event_participation_dr_event_id` FOREIGN KEY (`dr_event_id`) REFERENCES `DEMAND_RESPONSE_EVENT` (`dr_event_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE `ELECTRICAL_PANEL` (
  `target_id` BIGINT UNSIGNED NOT NULL,
  `rated_amperage` INT NOT NULL,
  `voltage_rating` DECIMAL(14,4) NOT NULL,
  `phase_type` VARCHAR(120) NOT NULL,
  `location_note` TEXT NULL,
  `building_id` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`target_id`),
  CONSTRAINT `fk_electrical_panel_target_id` FOREIGN KEY (`target_id`) REFERENCES `HARDWARE_ASSET` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_electrical_panel_building_id` FOREIGN KEY (`building_id`) REFERENCES `BUILDING` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_electrical_panel_building_id` (`building_id`),
  CHECK (`rated_amperage` > 0 AND `voltage_rating` > 0)
) ENGINE=InnoDB;

CREATE TABLE `FIRMWARE_UPDATE_JOB` (
  `update_job_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `scheduled_at` DATETIME(3) NOT NULL,
  `started_at` DATETIME(3) NULL,
  `completed_at` DATETIME(3) NULL,
  `job_status` VARCHAR(120) NOT NULL,
  `failure_reason` VARCHAR(255) NULL,
  `firmware_version_number` VARCHAR(120) NOT NULL,
  `asset_id` BIGINT UNSIGNED NOT NULL,
  CHECK (completed_at IS NULL OR (started_at IS NOT NULL AND completed_at>=started_at)),
  PRIMARY KEY (`update_job_id`),
  CONSTRAINT `fk_firmware_update_job_asset_id` FOREIGN KEY (`asset_id`) REFERENCES `HARDWARE_ASSET` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_firmware_update_job_asset_id` (`asset_id`)
) ENGINE=InnoDB;

CREATE TABLE `MAINTENANCE_TICKET` (
  `ticket_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `ticket_number` VARCHAR(255) NOT NULL,
  `issue_summary` TEXT NOT NULL,
  `priority` VARCHAR(120) NOT NULL,
  `ticket_status` VARCHAR(120) NOT NULL,
  `opened_at` DATETIME(3) NOT NULL,
  `closed_at` DATETIME(3) NULL,
  `asset_id` BIGINT UNSIGNED NOT NULL,
  CHECK (closed_at IS NULL OR closed_at>=opened_at),
  PRIMARY KEY (`ticket_id`),
  CONSTRAINT `fk_maintenance_ticket_asset_id` FOREIGN KEY (`asset_id`) REFERENCES `HARDWARE_ASSET` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  UNIQUE KEY `uq_maintenance_ticket_ticket_number` (`ticket_number`),
  KEY `ix_maintenance_ticket_asset_id` (`asset_id`),
  KEY `ix_maintenance_ticket_search_ticket_status` (`ticket_status`),
  KEY `ix_maintenance_ticket_search_opened_at` (`opened_at`)
) ENGINE=InnoDB;

CREATE TABLE `MONTHLY_BILL` (
  `bill_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `period_start_date` DATE NOT NULL,
  `period_end_date` DATE NOT NULL,
  `issue_date` DATE NOT NULL,
  `due_date` DATE NOT NULL,
  `utility_account_id` BIGINT UNSIGNED NOT NULL,
  CHECK (issue_date>=period_end_date),
  UNIQUE KEY `uq_cycle` (`utility_account_id`, `period_start_date`),
  PRIMARY KEY (`bill_id`),
  CONSTRAINT `fk_monthly_bill_utility_account_id` FOREIGN KEY (`utility_account_id`) REFERENCES `UTILITY_ACCOUNT` (`utility_account_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_monthly_bill_search_due_date` (`due_date`),
  KEY `ix_monthly_bill_search_period_start_date` (`period_start_date`),
  CHECK (`period_end_date` >= `period_start_date`),
  CHECK (`due_date` >= `issue_date`)
) ENGINE=InnoDB;

CREATE TABLE `OVERRIDE_SUSPENDED_RULE` (
  `override_id` BIGINT UNSIGNED NOT NULL,
  `rule_id` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`override_id`, `rule_id`),
  CONSTRAINT `fk_override_suspended_rule_override_id` FOREIGN KEY (`override_id`) REFERENCES `SCHEDULE_OVERRIDE` (`override_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_override_suspended_rule_rule_id` FOREIGN KEY (`rule_id`) REFERENCES `AUTOMATION_RULE` (`rule_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE `REPORT_SCHEDULE_RECIPIENT` (
  `report_schedule_id` BIGINT UNSIGNED NOT NULL,
  `recipient_user_id` BIGINT UNSIGNED NOT NULL,
  `subscribed_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`report_schedule_id`, `recipient_user_id`),
  CONSTRAINT `fk_report_schedule_recipient_report_schedule_id` FOREIGN KEY (`report_schedule_id`) REFERENCES `REPORT_SCHEDULE` (`report_schedule_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_report_schedule_recipient_recipient_user_id` FOREIGN KEY (`recipient_user_id`) REFERENCES `USER` (`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE `SMART_DEVICE_MODEL_COMMAND` (
  `model_id` BIGINT UNSIGNED NOT NULL,
  `supported_command` VARCHAR(120) NOT NULL,
  PRIMARY KEY (`model_id`, `supported_command`),
  CONSTRAINT `fk_smart_device_model_command_model_id` FOREIGN KEY (`model_id`) REFERENCES `SMART_DEVICE_MODEL` (`model_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE `SPACE` (
  `target_id` BIGINT UNSIGNED NOT NULL,
  `space_code` VARCHAR(120) NOT NULL,
  `space_type` VARCHAR(120) NOT NULL,
  `area_sqm` DECIMAL(14,4) NOT NULL,
  `occupancy_capacity` INT NULL,
  `target_temp_c` DECIMAL(14,4) NULL,
  `building_id` BIGINT UNSIGNED NOT NULL,
  `floor_number` INT NOT NULL,
  CHECK (area_sqm>0 AND (occupancy_capacity IS NULL OR occupancy_capacity>=0)),
  PRIMARY KEY (`target_id`),
  CONSTRAINT `fk_space_owner` FOREIGN KEY (`building_id`, `floor_number`) REFERENCES `FLOOR` (`building_id`, `floor_number`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_space_owner` (`building_id`, `floor_number`),
  CONSTRAINT `fk_space_target_id` FOREIGN KEY (`target_id`) REFERENCES `MONITORED_ENTITY` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE `TARIFF_SUBSCRIPTION` (
  `utility_account_id` BIGINT UNSIGNED NOT NULL,
  `effective_from` DATE NOT NULL,
  `effective_to` DATE NULL,
  `tariff_id` BIGINT UNSIGNED NOT NULL,
  CHECK (effective_to IS NULL OR effective_to>=effective_from),
  PRIMARY KEY (`utility_account_id`, `effective_from`),
  CONSTRAINT `fk_tariff_subscription_utility_account_id` FOREIGN KEY (`utility_account_id`) REFERENCES `UTILITY_ACCOUNT` (`utility_account_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_tariff_subscription_tariff_id` FOREIGN KEY (`tariff_id`) REFERENCES `TARIFF_PLAN` (`tariff_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_tariff_subscription_tariff_id` (`tariff_id`)
) ENGINE=InnoDB;

CREATE TABLE `WARRANTY` (
  `warranty_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `provider_name` VARCHAR(120) NOT NULL,
  `policy_number` VARCHAR(128) NOT NULL,
  `start_date` DATE NOT NULL,
  `end_date` DATE NOT NULL,
  `coverage_terms` TEXT NULL,
  `asset_id` BIGINT UNSIGNED NOT NULL,
  CHECK (end_date>=start_date),
  PRIMARY KEY (`warranty_id`),
  CONSTRAINT `fk_warranty_asset_id` FOREIGN KEY (`asset_id`) REFERENCES `HARDWARE_ASSET` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_warranty_asset_id` (`asset_id`)
) ENGINE=InnoDB;

CREATE TABLE `BILL_LINE_ITEM` (
  `bill_id` BIGINT UNSIGNED NOT NULL,
  `line_number` INT NOT NULL,
  `charge_category` VARCHAR(120) NOT NULL,
  `description` TEXT NULL,
  `quantity` DECIMAL(14,4) NOT NULL,
  `unit_rate` DECIMAL(14,4) NOT NULL,
  PRIMARY KEY (`bill_id`, `line_number`),
  CONSTRAINT `fk_bill_line_item_bill_id` FOREIGN KEY (`bill_id`) REFERENCES `MONTHLY_BILL` (`bill_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CHECK (`quantity` >= 0 AND `unit_rate` >= 0)
) ENGINE=InnoDB;

CREATE TABLE `BILL_TAX_APPLICATION` (
  `bill_id` BIGINT UNSIGNED NOT NULL,
  `tax_rule_id` BIGINT UNSIGNED NOT NULL,
  `applied_rate` DECIMAL(14,4) NOT NULL,
  `calculated_tax` DECIMAL(14,2) NOT NULL,
  CHECK (calculated_tax >= 0),
  CHECK (applied_rate >= 0),
  PRIMARY KEY (`bill_id`, `tax_rule_id`),
  CONSTRAINT `fk_bill_tax_application_bill_id` FOREIGN KEY (`bill_id`) REFERENCES `MONTHLY_BILL` (`bill_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_bill_tax_application_tax_rule_id` FOREIGN KEY (`tax_rule_id`) REFERENCES `TAX_OR_FEE_RULE` (`tax_rule_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE `CIRCUIT` (
  `target_id` BIGINT UNSIGNED NOT NULL,
  `breaker_slot` INT NOT NULL,
  `breaker_amps` INT NOT NULL,
  `circuit_type` VARCHAR(120) NOT NULL,
  `is_critical_load` BOOLEAN NOT NULL,
  `panel_id` BIGINT UNSIGNED NOT NULL,
  CHECK (`is_critical_load` IN (0,1)),
  PRIMARY KEY (`target_id`),
  CONSTRAINT `fk_circuit_target_id` FOREIGN KEY (`target_id`) REFERENCES `MONITORED_ENTITY` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_circuit_panel_id` FOREIGN KEY (`panel_id`) REFERENCES `ELECTRICAL_PANEL` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_circuit_panel_id` (`panel_id`),
  CHECK (`breaker_amps` > 0)
) ENGINE=InnoDB;

CREATE TABLE `ENVIRONMENTAL_SENSOR` (
  `target_id` BIGINT UNSIGNED NOT NULL,
  `calibration_date` DATE NOT NULL,
  `space_id` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`target_id`),
  CONSTRAINT `fk_environmental_sensor_target_id` FOREIGN KEY (`target_id`) REFERENCES `HARDWARE_ASSET` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_environmental_sensor_space_id` FOREIGN KEY (`space_id`) REFERENCES `SPACE` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_environmental_sensor_space_id` (`space_id`)
) ENGINE=InnoDB;

CREATE TABLE `GATEWAY_HUB` (
  `target_id` BIGINT UNSIGNED NOT NULL,
  `mac_address` VARCHAR(128) NOT NULL,
  `local_ip` VARCHAR(255) NULL,
  `last_heartbeat_at` DATETIME(3) NULL,
  `space_id` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`target_id`),
  CONSTRAINT `fk_gateway_hub_target_id` FOREIGN KEY (`target_id`) REFERENCES `HARDWARE_ASSET` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_gateway_hub_space_id` FOREIGN KEY (`space_id`) REFERENCES `SPACE` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  UNIQUE KEY `uq_gateway_hub_mac_address` (`mac_address`),
  KEY `ix_gateway_hub_space_id` (`space_id`)
) ENGINE=InnoDB;

CREATE TABLE `INVERTER` (
  `target_id` BIGINT UNSIGNED NOT NULL,
  `rated_output_kw` DECIMAL(14,4) NOT NULL,
  `efficiency_pct` DECIMAL(14,4) NOT NULL,
  `panel_id` BIGINT UNSIGNED NOT NULL,
  CHECK (rated_output_kw>0 AND efficiency_pct BETWEEN 0 AND 100),
  PRIMARY KEY (`target_id`),
  CONSTRAINT `fk_inverter_target_id` FOREIGN KEY (`target_id`) REFERENCES `HARDWARE_ASSET` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_inverter_panel_id` FOREIGN KEY (`panel_id`) REFERENCES `ELECTRICAL_PANEL` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_inverter_panel_id` (`panel_id`)
) ENGINE=InnoDB;

CREATE TABLE `MAINTENANCE_LOG` (
  `ticket_id` BIGINT UNSIGNED NOT NULL,
  `log_seq` INT NOT NULL,
  `work_performed` TEXT NOT NULL,
  `logged_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `labor_minutes` INT NOT NULL,
  `parts_cost` DECIMAL(14,4) NULL,
  `logged_by_user_id` BIGINT UNSIGNED NOT NULL,
  CHECK (labor_minutes>=0 AND (parts_cost IS NULL OR parts_cost>=0)),
  PRIMARY KEY (`ticket_id`, `log_seq`),
  CONSTRAINT `fk_maintenance_log_ticket_id` FOREIGN KEY (`ticket_id`) REFERENCES `MAINTENANCE_TICKET` (`ticket_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_maintenance_log_logged_by_user_id` FOREIGN KEY (`logged_by_user_id`) REFERENCES `USER` (`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_maintenance_log_logged_by_user_id` (`logged_by_user_id`)
) ENGINE=InnoDB;

CREATE TABLE `MAINTENANCE_TICKET_ALERT` (
  `ticket_id` BIGINT UNSIGNED NOT NULL,
  `alert_id` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`ticket_id`),
  CONSTRAINT `fk_maintenance_ticket_alert_ticket_id` FOREIGN KEY (`ticket_id`) REFERENCES `MAINTENANCE_TICKET` (`ticket_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_maintenance_ticket_alert_alert_id` FOREIGN KEY (`alert_id`) REFERENCES `ALERT` (`alert_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_maintenance_ticket_alert_alert_id` (`alert_id`)
) ENGINE=InnoDB;

CREATE TABLE `MAINTENANCE_TICKET_USER` (
  `ticket_id` BIGINT UNSIGNED NOT NULL,
  `assignee_user_id` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`ticket_id`),
  CONSTRAINT `fk_maintenance_ticket_user_ticket_id` FOREIGN KEY (`ticket_id`) REFERENCES `MAINTENANCE_TICKET` (`ticket_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_maintenance_ticket_user_assignee_user_id` FOREIGN KEY (`assignee_user_id`) REFERENCES `USER` (`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_maintenance_ticket_user_assignee_user_id` (`assignee_user_id`)
) ENGINE=InnoDB;

CREATE TABLE `PAYMENT_BILL_ALLOCATION` (
  `payment_id` BIGINT UNSIGNED NOT NULL,
  `bill_id` BIGINT UNSIGNED NOT NULL,
  `allocated_amount` DECIMAL(14,2) NOT NULL,
  PRIMARY KEY (`payment_id`, `bill_id`),
  CONSTRAINT `fk_payment_bill_allocation_payment_id` FOREIGN KEY (`payment_id`) REFERENCES `PAYMENT` (`payment_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_payment_bill_allocation_bill_id` FOREIGN KEY (`bill_id`) REFERENCES `MONTHLY_BILL` (`bill_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CHECK (`allocated_amount` > 0)
) ENGINE=InnoDB;

CREATE TABLE `SMART_DEVICE` (
  `target_id` BIGINT UNSIGNED NOT NULL,
  `is_controllable` BOOLEAN NOT NULL,
  `space_id` BIGINT UNSIGNED NOT NULL,
  CHECK (`is_controllable` IN (0,1)),
  PRIMARY KEY (`target_id`),
  CONSTRAINT `fk_smart_device_target_id` FOREIGN KEY (`target_id`) REFERENCES `HARDWARE_ASSET` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_smart_device_space_id` FOREIGN KEY (`space_id`) REFERENCES `SPACE` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_smart_device_space_id` (`space_id`)
) ENGINE=InnoDB;

CREATE TABLE `UTILITY_METER` (
  `target_id` BIGINT UNSIGNED NOT NULL,
  `meter_type` VARCHAR(120) NOT NULL,
  `directionality` VARCHAR(255) NOT NULL,
  `unit_of_measure` VARCHAR(120) NOT NULL,
  `is_primary_billing` BOOLEAN NOT NULL,
  `panel_id` BIGINT UNSIGNED NOT NULL,
  CHECK (`is_primary_billing` IN (0,1)),
  PRIMARY KEY (`target_id`),
  CONSTRAINT `fk_utility_meter_target_id` FOREIGN KEY (`target_id`) REFERENCES `HARDWARE_ASSET` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_utility_meter_panel_id` FOREIGN KEY (`panel_id`) REFERENCES `ELECTRICAL_PANEL` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_utility_meter_panel_id` (`panel_id`)
) ENGINE=InnoDB;

CREATE TABLE `BATTERY_STORAGE` (
  `target_id` BIGINT UNSIGNED NOT NULL,
  `capacity_kwh` DECIMAL(14,4) NOT NULL,
  `max_charge_kw` DECIMAL(14,4) NOT NULL,
  `max_discharge_kw` DECIMAL(14,4) NOT NULL,
  `min_reserve_pct` DECIMAL(14,4) NOT NULL,
  `inverter_id` BIGINT UNSIGNED NOT NULL,
  CHECK (capacity_kwh>0 AND max_charge_kw>0 AND max_discharge_kw>0),
  PRIMARY KEY (`target_id`),
  CONSTRAINT `fk_battery_storage_target_id` FOREIGN KEY (`target_id`) REFERENCES `HARDWARE_ASSET` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_battery_storage_inverter_id` FOREIGN KEY (`inverter_id`) REFERENCES `INVERTER` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_battery_storage_inverter_id` (`inverter_id`),
  CHECK (`min_reserve_pct` BETWEEN 0 AND 100)
) ENGINE=InnoDB;

CREATE TABLE `CALIBRATION_RECORD` (
  `meter_id` BIGINT UNSIGNED NOT NULL,
  `calibration_date` DATE NOT NULL,
  `certificate_number` VARCHAR(255) NOT NULL,
  `drift_percent` DECIMAL(14,4) NOT NULL,
  `technician_name` VARCHAR(255) NOT NULL,
  `next_due_date` DATE NOT NULL,
  CHECK (next_due_date>calibration_date),
  PRIMARY KEY (`meter_id`, `calibration_date`),
  CONSTRAINT `fk_calibration_record_meter_id` FOREIGN KEY (`meter_id`) REFERENCES `UTILITY_METER` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE `CONTROL_COMMAND` (
  `command_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `command_type` VARCHAR(120) NOT NULL,
  `payload` JSON NOT NULL,
  `issued_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `executed_at` DATETIME(3) NULL,
  `execution_status` VARCHAR(120) NOT NULL,
  `device_id` BIGINT UNSIGNED NOT NULL,
  CHECK (executed_at IS NULL OR executed_at>=issued_at),
  PRIMARY KEY (`command_id`),
  CONSTRAINT `fk_control_command_device_id` FOREIGN KEY (`device_id`) REFERENCES `SMART_DEVICE` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_control_command_device_id` (`device_id`),
  KEY `ix_control_command_search_execution_status` (`execution_status`),
  KEY `ix_control_command_search_issued_at` (`issued_at`)
) ENGINE=InnoDB;

CREATE TABLE `DEVICE_GROUP_MEMBER` (
  `group_id` BIGINT UNSIGNED NOT NULL,
  `device_id` BIGINT UNSIGNED NOT NULL,
  `added_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`group_id`, `device_id`),
  CONSTRAINT `fk_device_group_member_group_id` FOREIGN KEY (`group_id`) REFERENCES `DEVICE_GROUP` (`group_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_device_group_member_device_id` FOREIGN KEY (`device_id`) REFERENCES `SMART_DEVICE` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE `DEVICE_READING` (
  `device_id` BIGINT UNSIGNED NOT NULL,
  `recorded_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `power_watts` DECIMAL(14,4) NOT NULL,
  `energy_kwh` DECIMAL(14,4) NOT NULL,
  `voltage_volts` DECIMAL(14,4) NOT NULL,
  `current_amps` DECIMAL(14,4) NOT NULL,
  `power_factor` DECIMAL(14,4) NOT NULL,
  `device_status_snapshot` VARCHAR(120) NOT NULL,
  CHECK (power_watts>=0 AND voltage_volts>=0 AND current_amps>=0),
  KEY `ix_device_date` (`recorded_at`),
  PRIMARY KEY (`device_id`, `recorded_at`),
  CONSTRAINT `fk_device_reading_device_id` FOREIGN KEY (`device_id`) REFERENCES `SMART_DEVICE` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CHECK (`energy_kwh` IS NULL OR `energy_kwh` >= 0),
  CHECK (`power_factor` IS NULL OR `power_factor` BETWEEN 0 AND 1)
) ENGINE=InnoDB;

CREATE TABLE `ENVIRONMENTAL_SENSOR_METRIC` (
  `target_id` BIGINT UNSIGNED NOT NULL,
  `measured_metric` VARCHAR(120) NOT NULL,
  PRIMARY KEY (`target_id`, `measured_metric`),
  CONSTRAINT `fk_environmental_sensor_metric_target_id` FOREIGN KEY (`target_id`) REFERENCES `ENVIRONMENTAL_SENSOR` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE `EV_CHARGER` (
  `target_id` BIGINT UNSIGNED NOT NULL,
  `connector_type` VARCHAR(120) NOT NULL,
  `max_charge_kw` DECIMAL(14,4) NOT NULL,
  `supports_v2g` BOOLEAN NOT NULL,
  CHECK (`supports_v2g` IN (0,1)),
  PRIMARY KEY (`target_id`),
  CONSTRAINT `fk_ev_charger_target_id` FOREIGN KEY (`target_id`) REFERENCES `SMART_DEVICE` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CHECK (`max_charge_kw` > 0)
) ENGINE=InnoDB;

CREATE TABLE `GENERATION_READING` (
  `inverter_id` BIGINT UNSIGNED NOT NULL,
  `measured_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `solar_energy_kwh` DECIMAL(14,4) NOT NULL,
  `solar_output_kw` DECIMAL(14,4) NOT NULL,
  `battery_flow_kw` DECIMAL(14,4) NOT NULL,
  `battery_soc_pct` DECIMAL(14,4) NOT NULL,
  `inverter_temp_c` DECIMAL(14,4) NOT NULL,
  CHECK (solar_energy_kwh>=0),
  PRIMARY KEY (`inverter_id`, `measured_at`),
  CONSTRAINT `fk_generation_reading_inverter_id` FOREIGN KEY (`inverter_id`) REFERENCES `INVERTER` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CHECK (`solar_output_kw` >= 0),
  CHECK (`battery_soc_pct` BETWEEN 0 AND 100)
) ENGINE=InnoDB;

CREATE TABLE `HVAC_DEVICE` (
  `target_id` BIGINT UNSIGNED NOT NULL,
  `btu_rating` INT NOT NULL,
  `min_temp_c` DECIMAL(14,4) NOT NULL,
  `max_temp_c` DECIMAL(14,4) NOT NULL,
  CHECK (min_temp_c<=max_temp_c AND btu_rating>0),
  PRIMARY KEY (`target_id`),
  CONSTRAINT `fk_hvac_device_target_id` FOREIGN KEY (`target_id`) REFERENCES `SMART_DEVICE` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE `METER_READING` (
  `meter_id` BIGINT UNSIGNED NOT NULL,
  `reading_timestamp` DATETIME(3) NOT NULL,
  `import_kwh` DECIMAL(14,4) NOT NULL,
  `export_kwh` DECIMAL(14,4) NOT NULL,
  `peak_demand_kw` DECIMAL(14,4) NOT NULL,
  `reading_source` VARCHAR(120) NOT NULL,
  KEY `ix_meter_date` (`reading_timestamp`),
  PRIMARY KEY (`meter_id`, `reading_timestamp`),
  CONSTRAINT `fk_meter_reading_meter_id` FOREIGN KEY (`meter_id`) REFERENCES `UTILITY_METER` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CHECK (`import_kwh` >= 0 AND `export_kwh` >= 0 AND `peak_demand_kw` >= 0)
) ENGINE=InnoDB;

CREATE TABLE `RULE_ACTION_DEVICE` (
  `rule_id` BIGINT UNSIGNED NOT NULL,
  `action_seq` INT NOT NULL,
  `device_id` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`rule_id`, `action_seq`, `device_id`),
  CONSTRAINT `fk_rule_action_device_owner` FOREIGN KEY (`rule_id`, `action_seq`) REFERENCES `RULE_ACTION` (`rule_id`, `action_seq`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_rule_action_device_device_id` FOREIGN KEY (`device_id`) REFERENCES `SMART_DEVICE` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE `SCENE_DEVICE_SETTING` (
  `scene_id` BIGINT UNSIGNED NOT NULL,
  `device_id` BIGINT UNSIGNED NOT NULL,
  `target_state` VARCHAR(120) NOT NULL,
  `target_value` DECIMAL(14,4) NULL,
  PRIMARY KEY (`scene_id`, `device_id`),
  CONSTRAINT `fk_scene_device_setting_scene_id` FOREIGN KEY (`scene_id`) REFERENCES `SCENE` (`scene_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_scene_device_setting_device_id` FOREIGN KEY (`device_id`) REFERENCES `SMART_DEVICE` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE `SENSOR_SAMPLE` (
  `sensor_id` BIGINT UNSIGNED NOT NULL,
  `sampled_at` DATETIME(3) NOT NULL,
  `battery_percent` DECIMAL(7,4) NOT NULL,
  PRIMARY KEY (`sensor_id`, `sampled_at`),
  CONSTRAINT `fk_sample_sensor` FOREIGN KEY (`sensor_id`) REFERENCES `ENVIRONMENTAL_SENSOR` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CHECK (battery_percent BETWEEN 0 AND 100)
) ENGINE=InnoDB;

CREATE TABLE `SENSOR_READING` (
  `sensor_id` BIGINT UNSIGNED NOT NULL,
  `sampled_at` DATETIME(3) NOT NULL,
  `metric_type` VARCHAR(120) NOT NULL,
  `measured_value` DECIMAL(14,4) NOT NULL,
  PRIMARY KEY (`sensor_id`, `sampled_at`, `metric_type`),
  CONSTRAINT `fk_reading_sample` FOREIGN KEY (`sensor_id`, `sampled_at`) REFERENCES `SENSOR_SAMPLE` (`sensor_id`, `sampled_at`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_reading_metric` FOREIGN KEY (`sensor_id`, `metric_type`) REFERENCES `ENVIRONMENTAL_SENSOR_METRIC` (`target_id`, `measured_metric`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE `SMART_APPLIANCE` (
  `target_id` BIGINT UNSIGNED NOT NULL,
  `load_priority` INT NOT NULL,
  `supports_dimming` BOOLEAN NOT NULL,
  `cycle_duration_min` INT NOT NULL,
  CHECK (`supports_dimming` IN (0,1)),
  PRIMARY KEY (`target_id`),
  CONSTRAINT `fk_smart_appliance_target_id` FOREIGN KEY (`target_id`) REFERENCES `SMART_DEVICE` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE `SMART_DEVICE_CIRCUIT` (
  `target_id` BIGINT UNSIGNED NOT NULL,
  `circuit_id` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`target_id`),
  CONSTRAINT `fk_smart_device_circuit_target_id` FOREIGN KEY (`target_id`) REFERENCES `SMART_DEVICE` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_smart_device_circuit_circuit_id` FOREIGN KEY (`circuit_id`) REFERENCES `CIRCUIT` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_smart_device_circuit_circuit_id` (`circuit_id`)
) ENGINE=InnoDB;

CREATE TABLE `SMART_DEVICE_GATEWAY_HUB` (
  `target_id` BIGINT UNSIGNED NOT NULL,
  `gateway_id` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`target_id`),
  CONSTRAINT `fk_smart_device_gateway_hub_target_id` FOREIGN KEY (`target_id`) REFERENCES `SMART_DEVICE` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_smart_device_gateway_hub_gateway_id` FOREIGN KEY (`gateway_id`) REFERENCES `GATEWAY_HUB` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_smart_device_gateway_hub_gateway_id` (`gateway_id`)
) ENGINE=InnoDB;

CREATE TABLE `SOLAR_ARRAY` (
  `array_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `array_name` VARCHAR(255) NOT NULL,
  `rated_capacity_kw` DECIMAL(14,4) NOT NULL,
  `panel_count` INT NOT NULL,
  `tilt_degrees` DECIMAL(14,4) NOT NULL,
  `azimuth_degrees` DECIMAL(14,4) NOT NULL,
  `commission_date` DATE NOT NULL,
  `inverter_id` BIGINT UNSIGNED NOT NULL,
  CHECK (panel_count>0 AND rated_capacity_kw>0 AND tilt_degrees BETWEEN 0 AND 90 AND azimuth_degrees BETWEEN 0 AND 360),
  PRIMARY KEY (`array_id`),
  CONSTRAINT `fk_solar_array_inverter_id` FOREIGN KEY (`inverter_id`) REFERENCES `INVERTER` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_solar_array_inverter_id` (`inverter_id`)
) ENGINE=InnoDB;

CREATE TABLE `UTILITY_METER_UTILITY_ACCOUNT` (
  `target_id` BIGINT UNSIGNED NOT NULL,
  `utility_account_id` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`target_id`),
  CONSTRAINT `fk_utility_meter_utility_account_target_id` FOREIGN KEY (`target_id`) REFERENCES `UTILITY_METER` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_utility_meter_utility_account_utility_account_id` FOREIGN KEY (`utility_account_id`) REFERENCES `UTILITY_ACCOUNT` (`utility_account_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_utility_meter_utility_account_utility_account_id` (`utility_account_id`)
) ENGINE=InnoDB;

CREATE TABLE `DR_COMMAND` (
  `command_id` BIGINT UNSIGNED NOT NULL,
  `dr_event_id` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`command_id`),
  CONSTRAINT `fk_dr_command_command_id` FOREIGN KEY (`command_id`) REFERENCES `CONTROL_COMMAND` (`command_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_dr_command_dr_event_id` FOREIGN KEY (`dr_event_id`) REFERENCES `DEMAND_RESPONSE_EVENT` (`dr_event_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_dr_command_dr_event_id` (`dr_event_id`)
) ENGINE=InnoDB;

CREATE TABLE `EV_CHARGING_SESSION` (
  `charging_session_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `started_at` DATETIME(3) NOT NULL,
  `ended_at` DATETIME(3) NULL,
  `target_soc_pct` DECIMAL(14,4) NOT NULL,
  `energy_delivered_kwh` DECIMAL(14,4) NOT NULL,
  `charger_id` BIGINT UNSIGNED NOT NULL,
  CHECK (energy_delivered_kwh >= 0),
  PRIMARY KEY (`charging_session_id`),
  CONSTRAINT `fk_ev_charging_session_charger_id` FOREIGN KEY (`charger_id`) REFERENCES `EV_CHARGER` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_ev_charging_session_charger_id` (`charger_id`),
  CHECK (`ended_at` IS NULL OR `ended_at` >= `started_at`),
  CHECK (`target_soc_pct` BETWEEN 0 AND 100)
) ENGINE=InnoDB;

CREATE TABLE `MANUAL_COMMAND` (
  `command_id` BIGINT UNSIGNED NOT NULL,
  `issued_by_user_id` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`command_id`),
  CONSTRAINT `fk_manual_command_command_id` FOREIGN KEY (`command_id`) REFERENCES `CONTROL_COMMAND` (`command_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_manual_command_issued_by_user_id` FOREIGN KEY (`issued_by_user_id`) REFERENCES `USER` (`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_manual_command_issued_by_user_id` (`issued_by_user_id`)
) ENGINE=InnoDB;

CREATE TABLE `RULE_COMMAND` (
  `command_id` BIGINT UNSIGNED NOT NULL,
  `rule_id` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`command_id`),
  CONSTRAINT `fk_rule_command_command_id` FOREIGN KEY (`command_id`) REFERENCES `CONTROL_COMMAND` (`command_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_rule_command_rule_id` FOREIGN KEY (`rule_id`) REFERENCES `AUTOMATION_RULE` (`rule_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_rule_command_rule_id` (`rule_id`)
) ENGINE=InnoDB;

CREATE TABLE `SCENE_COMMAND` (
  `command_id` BIGINT UNSIGNED NOT NULL,
  `scene_id` BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (`command_id`),
  CONSTRAINT `fk_scene_command_command_id` FOREIGN KEY (`command_id`) REFERENCES `CONTROL_COMMAND` (`command_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_scene_command_scene_id` FOREIGN KEY (`scene_id`) REFERENCES `SCENE` (`scene_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY `ix_scene_command_scene_id` (`scene_id`)
) ENGINE=InnoDB;
