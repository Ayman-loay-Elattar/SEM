# Data dictionary

Each entry describes one row. All foreign keys restrict deletion and cascade key updates. Composite keys apply to the listed columns together. The SQL definitions below preserve nullability, defaults and constraints.

## ALERT

Tracks an incident from detection to resolution.

| Column | MySQL definition | Purpose |
|---|---|---|
| `alert_id` | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Unique key for this alert |
| `alert_code` | `VARCHAR(120) NOT NULL` | Machine-readable reason for the incident |
| `severity` | `VARCHAR(120) NOT NULL` | Urgency used for incident triage |
| `triggered_at` | `DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Time this record was triggered |
| `resolved_at` | `DATETIME(3) NULL` | Time this record was resolved |

~~~sql
PRIMARY KEY (`alert_id`)
KEY `ix_alert_search_severity` (`severity`)
KEY `ix_alert_search_triggered_at` (`triggered_at`)
KEY `ix_alert_search_resolved_at` (`resolved_at`)
CHECK (`resolved_at` IS NULL OR `resolved_at` >= `triggered_at`)
~~~

## DEVICE_GROUP

Groups loads that operators control together.

| Column | MySQL definition | Purpose |
|---|---|---|
| `group_id` | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Unique key for this device group |
| `group_name` | `VARCHAR(120) NOT NULL` | Display label for the group |
| `group_type` | `VARCHAR(120) NOT NULL` | Basis for grouping the member devices |
| `created_at` | `DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Time this record was created |

~~~sql
PRIMARY KEY (`group_id`)
~~~

## ESCALATION_POLICY

Defines how often unresolved incidents are escalated.

| Column | MySQL definition | Purpose |
|---|---|---|
| `escalation_policy_id` | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Unique key for this escalation policy |
| `policy_name` | `VARCHAR(255) NOT NULL` | Display label for the policy |
| `repeat_interval_min` | `INT NOT NULL` | Minutes between repeat notifications |

~~~sql
PRIMARY KEY (`escalation_policy_id`)
~~~

## MANUFACTURER

Lists equipment makers and support contacts.

| Column | MySQL definition | Purpose |
|---|---|---|
| `manufacturer_id` | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Unique key for this manufacturer |
| `manufacturer_name` | `VARCHAR(255) NOT NULL` | Display label for the manufacturer |
| `support_email` | `VARCHAR(254) NULL` | Mailbox for technical assistance |
| `support_url` | `VARCHAR(500) NULL` | Link to technical assistance |
| `country_of_origin` | `VARCHAR(255) NOT NULL` | Country where the manufacturer is based |

~~~sql
PRIMARY KEY (`manufacturer_id`)
~~~

## MONITORED_ENTITY

Gives buildings, rooms, circuits and assets a shared identity for monitoring.

| Column | MySQL definition | Purpose |
|---|---|---|
| `target_id` | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Unique key for this monitored entity |
| `name` | `VARCHAR(120) NOT NULL` | Display label shared by all monitored entity types |

~~~sql
PRIMARY KEY (`target_id`)
~~~

## ORGANIZATION

Represents organizations responsible for sites and billing.

| Column | MySQL definition | Purpose |
|---|---|---|
| `org_id` | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Unique key for this organization |
| `org_name` | `VARCHAR(120) NOT NULL` | Name used in the organization directory |
| `tax_id` | `VARCHAR(64) NULL` | Tax registration number used for billing |
| `industry_type` | `VARCHAR(120) NULL` | Line of business of the managing organization |
| `billing_email` | `VARCHAR(254) NULL` | Mailbox for invoices and payment notices |
| `website` | `VARCHAR(500) NULL` | Public information page for the organization or provider |

~~~sql
PRIMARY KEY (`org_id`)
UNIQUE KEY `uq_organization_tax_id` (`tax_id`)
~~~

## PAYMENT

Records a payment attempt and its settlement outcome.

| Column | MySQL definition | Purpose |
|---|---|---|
| `payment_id` | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Unique key for this payment |
| `payment_date` | `DATE NOT NULL` | Day the transaction was initiated |
| `amount_paid` | `DECIMAL(14,2) NOT NULL` | Amount submitted, credited only on completion |
| `payment_method` | `VARCHAR(120) NOT NULL` | Instrument used to submit the payment |
| `transaction_ref` | `VARCHAR(128) NOT NULL` | Unique payment processor reference |
| `payment_status` | `VARCHAR(120) NOT NULL` | Settlement outcome used to recognize payments |

~~~sql
CHECK (payment_status IN ('completed','pending','failed','cancelled','refunded'))
PRIMARY KEY (`payment_id`)
UNIQUE KEY `uq_payment_transaction_ref` (`transaction_ref`)
KEY `ix_payment_search_payment_date` (`payment_date`)
KEY `ix_payment_search_payment_status` (`payment_status`)
CHECK (`amount_paid` >= 0)
~~~

## PERMISSION

Defines one operation on a protected resource.

| Column | MySQL definition | Purpose |
|---|---|---|
| `permission_id` | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Unique key for this permission |
| `permission_code` | `VARCHAR(120) NOT NULL` | Stable identifier checked when authorizing an operation |
| `resource_scope` | `VARCHAR(120) NOT NULL` | Resource category the permission covers |
| `action_type` | `VARCHAR(120) NOT NULL` | Operation that the permission authorizes |

~~~sql
PRIMARY KEY (`permission_id`)
UNIQUE KEY `uq_permission_permission_code` (`permission_code`)
~~~

## ROLE

Bundles access rights for assignment to users.

| Column | MySQL definition | Purpose |
|---|---|---|
| `role_id` | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Unique key for this role |
| `role_name` | `VARCHAR(120) NOT NULL` | Display label for the role |
| `description` | `TEXT NULL` | Explains the role to the user |
| `is_system_default` | `BOOLEAN NOT NULL` | Whether assigned by default |

~~~sql
CHECK (`is_system_default` IN (0,1))
PRIMARY KEY (`role_id`)
~~~

## SCENE

Names a reusable combination of device settings.

| Column | MySQL definition | Purpose |
|---|---|---|
| `scene_id` | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Unique key for this scene |
| `scene_name` | `VARCHAR(255) NOT NULL` | Display label for the scene |
| `icon_code` | `VARCHAR(120) NULL` | Symbol used to represent the scene |
| `description` | `TEXT NULL` | Explains the scene to the user |

~~~sql
PRIMARY KEY (`scene_id`)
~~~

## TAX_OR_FEE_RULE

Defines a jurisdiction's tax or fee calculation.

| Column | MySQL definition | Purpose |
|---|---|---|
| `tax_rule_id` | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Unique key for this tax or fee rule |
| `fee_name` | `VARCHAR(120) NOT NULL` | Display label for the fee |
| `calculation_type` | `VARCHAR(120) NOT NULL` | Determines whether to use a flat fee or a proportional rate |
| `rate_or_amount` | `DECIMAL(14,4) NOT NULL` | Fraction of taxable charges or fixed fee in currency units |
| `jurisdiction` | `VARCHAR(120) NOT NULL` | Territory in which the rule applies |

~~~sql
CHECK (rate_or_amount>=0 AND calculation_type IN ('percentage','fixed'))
PRIMARY KEY (`tax_rule_id`)
~~~

## USER

Holds the sign-in identity and preferences of a person.

| Column | MySQL definition | Purpose |
|---|---|---|
| `user_id` | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Unique key for this user |
| `full_name` | `VARCHAR(120) NOT NULL` | Full personal name on the user profile |
| `email` | `VARCHAR(254) NOT NULL` | Unique address used for sign-in and correspondence |
| `password_hash` | `VARCHAR(255) NOT NULL` | Stored password verifier, hidden from reporting users |
| `account_status` | `VARCHAR(120) NOT NULL DEFAULT 'active'` | Lifecycle state controlling account availability |
| `preferred_language` | `VARCHAR(10) NULL DEFAULT 'en'` | Locale for messages and reports |
| `created_at` | `DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Time this record was created |

~~~sql
CHECK (account_status IN ('active','pending','suspended','disabled','closed'))
PRIMARY KEY (`user_id`)
UNIQUE KEY `uq_user_email` (`email`)
KEY `ix_user_search_account_status` (`account_status`)
KEY `ix_user_search_created_at` (`created_at`)
~~~

## UTILITY_PROVIDER

Identifies utilities offering tariffs and demand response.

| Column | MySQL definition | Purpose |
|---|---|---|
| `provider_id` | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Unique key for this utility provider |
| `provider_name` | `VARCHAR(120) NOT NULL` | Display label for the provider |
| `service_region` | `VARCHAR(255) NOT NULL` | Geographic area served by the utility |
| `support_phone` | `VARCHAR(128) NULL` | Telephone contact for utility customers |
| `website` | `VARCHAR(500) NULL` | Public information page for the organization or provider |

~~~sql
PRIMARY KEY (`provider_id`)
~~~

## ALERT_ACKNOWLEDGMENT

Records who acknowledged or snoozed an incident.

| Column | MySQL definition | Purpose |
|---|---|---|
| `ack_id` | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Unique key for this alert acknowledgment |
| `ack_type` | `VARCHAR(120) NOT NULL` | How the recipient responded to the incident |
| `comment` | `TEXT NULL` | Optional note from the person acknowledging the incident |
| `acknowledged_at` | `DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Time this record was acknowledged |
| `snooze_until` | `DATETIME(3) NULL` | Earliest time to resume notifications |
| `alert_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related alert via ALERT.alert_id |
| `acknowledged_by_user_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related user via USER.user_id |

~~~sql
PRIMARY KEY (`ack_id`)
CONSTRAINT `fk_alert_acknowledgment_alert_id` FOREIGN KEY (`alert_id`) REFERENCES `ALERT` (`alert_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_alert_acknowledgment_acknowledged_by_user_id` FOREIGN KEY (`acknowledged_by_user_id`) REFERENCES `USER` (`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_alert_acknowledgment_alert_id` (`alert_id`)
KEY `ix_alert_acknowledgment_acknowledged_by_user_id` (`acknowledged_by_user_id`)
~~~

## AUDIT_LOG_ENTRY

Captures who changed a resource and when.

| Column | MySQL definition | Purpose |
|---|---|---|
| `audit_id` | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Unique key for this audit log entry |
| `action_verb` | `VARCHAR(120) NOT NULL` | Operation recorded in the audit trail |
| `target_entity_type` | `VARCHAR(120) NOT NULL` | Table or resource category containing the audited record |
| `target_entity_id` | `BIGINT UNSIGNED NOT NULL` | Audited record key interpreted using target_entity_type |
| `occurred_at` | `DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Time this record was logged by the system |
| `change_payload` | `JSON NOT NULL` | JSON details of the recorded operation |
| `performed_by_user_id` | `BIGINT UNSIGNED NULL` | Identifies the related user via USER.user_id |

~~~sql
PRIMARY KEY (`audit_id`)
CONSTRAINT `fk_audit_log_entry_performed_by_user_id` FOREIGN KEY (`performed_by_user_id`) REFERENCES `USER` (`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_audit_log_entry_performed_by_user_id` (`performed_by_user_id`)
KEY `ix_audit_log_entry_search_occurred_at` (`occurred_at`)
~~~

## AUTOMATION_RULE

Defines when automated actions can run and in what order.

| Column | MySQL definition | Purpose |
|---|---|---|
| `rule_id` | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Unique key for this automation rule |
| `rule_name` | `VARCHAR(255) NOT NULL` | Display label for the rule |
| `description` | `TEXT NULL` | Explains the automation rule to the user |
| `is_enabled` | `BOOLEAN NOT NULL` | Whether triggers may initiate evaluation |
| `priority_order` | `INT NOT NULL` | Order in which competing rules are evaluated |
| `logic_operator` | `VARCHAR(120) NOT NULL` | How multiple conditions combine, such as AND or OR |
| `cooldown_seconds` | `INT NOT NULL` | Minimum seconds between rule executions |
| `created_at` | `DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Time this record was created |
| `created_by_user_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related user via USER.user_id |

~~~sql
CHECK (`is_enabled` IN (0,1))
CHECK (logic_operator IN ('AND','OR') AND cooldown_seconds>=0 AND priority_order>=0)
PRIMARY KEY (`rule_id`)
CONSTRAINT `fk_automation_rule_created_by_user_id` FOREIGN KEY (`created_by_user_id`) REFERENCES `USER` (`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_automation_rule_created_by_user_id` (`created_by_user_id`)
~~~

## BUILDING

Locates a monitored property and describes its size.

| Column | MySQL definition | Purpose |
|---|---|---|
| `target_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related monitored entity via MONITORED_ENTITY.target_id |
| `street_address` | `VARCHAR(120) NOT NULL` | Street and unit details for locating the site |
| `city` | `VARCHAR(120) NOT NULL` | Municipality used to group sites geographically |
| `postal_code` | `VARCHAR(128) NOT NULL` | Mail delivery code for the property |
| `country` | `VARCHAR(10) NOT NULL` | Country code of the installation |
| `latitude` | `DECIMAL(14,4) NOT NULL` | North-south coordinate in decimal degrees |
| `longitude` | `DECIMAL(14,4) NOT NULL` | East-west coordinate in decimal degrees |
| `time_zone` | `VARCHAR(120) NOT NULL` | Local clock used for scheduling and rate windows |
| `gross_area_sqm` | `DECIMAL(14,4) NOT NULL` | Total building floor area in square metres |
| `year_built` | `INT NOT NULL` | Construction year used to compare property age |

~~~sql
PRIMARY KEY (`target_id`)
CONSTRAINT `fk_building_target_id` FOREIGN KEY (`target_id`) REFERENCES `MONITORED_ENTITY` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_building_search_city` (`city`)
KEY `ix_building_search_country` (`country`)
CHECK (`latitude` BETWEEN -90 AND 90)
CHECK (`longitude` BETWEEN -180 AND 180)
CHECK (`gross_area_sqm` > 0)
~~~

## DASHBOARD

Stores a user's collection of monitoring widgets.

| Column | MySQL definition | Purpose |
|---|---|---|
| `dashboard_id` | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Unique key for this dashboard |
| `dashboard_name` | `VARCHAR(255) NOT NULL` | Display label for the dashboard |
| `is_shared` | `BOOLEAN NOT NULL` | Whether people besides the owner can use the dashboard |
| `created_at` | `DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Time this record was created |
| `owner_user_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related user via USER.user_id |

~~~sql
CHECK (`is_shared` IN (0,1))
PRIMARY KEY (`dashboard_id`)
CONSTRAINT `fk_dashboard_owner_user_id` FOREIGN KEY (`owner_user_id`) REFERENCES `USER` (`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_dashboard_owner_user_id` (`owner_user_id`)
~~~

## DEMAND_RESPONSE_PROGRAM

Describes a utility's incentive for reducing demand.

| Column | MySQL definition | Purpose |
|---|---|---|
| `dr_program_id` | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Unique key for this demand response program |
| `program_name` | `VARCHAR(120) NOT NULL` | Display label for the program |
| `incentive_rate_per_kwh` | `DECIMAL(14,4) NOT NULL` | Reward per kilowatt-hour of verified reduction |
| `max_events_per_year` | `INT NOT NULL` | Annual cap on utility requests |
| `notice_lead_time_min` | `INT NOT NULL` | Advance notice in minutes before a reduction request |
| `provider_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related utility provider via UTILITY_PROVIDER.provider_id |

~~~sql
PRIMARY KEY (`dr_program_id`)
CONSTRAINT `fk_demand_response_program_provider_id` FOREIGN KEY (`provider_id`) REFERENCES `UTILITY_PROVIDER` (`provider_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_demand_response_program_provider_id` (`provider_id`)
~~~

## EQUIPMENT_MODEL

Identifies a manufacturer's equipment design.

| Column | MySQL definition | Purpose |
|---|---|---|
| `model_id` | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Unique key for this equipment model |
| `model_number` | `VARCHAR(120) NOT NULL` | Manufacturer's catalog reference |
| `spec_sheet_url` | `VARCHAR(500) NOT NULL` | Link to technical specifications |
| `manufacturer_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related manufacturer via MANUFACTURER.manufacturer_id |

~~~sql
PRIMARY KEY (`model_id`)
CONSTRAINT `fk_equipment_model_manufacturer_id` FOREIGN KEY (`manufacturer_id`) REFERENCES `MANUFACTURER` (`manufacturer_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_equipment_model_manufacturer_id` (`manufacturer_id`)
~~~

## ESCALATION_STEP

Orders the recipients and delays in an escalation policy.

| Column | MySQL definition | Purpose |
|---|---|---|
| `escalation_policy_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related escalation policy via ESCALATION_POLICY.escalation_policy_id |
| `step_number` | `INT NOT NULL` | Order of contact within an escalation |
| `wait_minutes` | `INT NOT NULL` | Delay before contacting this role |
| `notify_method` | `VARCHAR(120) NOT NULL` | Channel used for this escalation step |
| `notify_role_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related role via ROLE.role_id |

~~~sql
PRIMARY KEY (`escalation_policy_id`, `step_number`)
CONSTRAINT `fk_escalation_step_escalation_policy_id` FOREIGN KEY (`escalation_policy_id`) REFERENCES `ESCALATION_POLICY` (`escalation_policy_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_escalation_step_notify_role_id` FOREIGN KEY (`notify_role_id`) REFERENCES `ROLE` (`role_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_escalation_step_notify_role_id` (`notify_role_id`)
~~~

## FAULT_ALERT

Links a hardware or site fault to diagnostic evidence.

| Column | MySQL definition | Purpose |
|---|---|---|
| `alert_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related alert via ALERT.alert_id |
| `fault_code` | `VARCHAR(120) NOT NULL` | Diagnostic identifier assigned to the fault |
| `diagnostics_payload` | `JSON NOT NULL` | JSON evidence collected at fault detection |
| `target_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related monitored entity via MONITORED_ENTITY.target_id |

~~~sql
PRIMARY KEY (`alert_id`)
CONSTRAINT `fk_fault_alert_alert_id` FOREIGN KEY (`alert_id`) REFERENCES `ALERT` (`alert_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_fault_alert_target_id` FOREIGN KEY (`target_id`) REFERENCES `MONITORED_ENTITY` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_fault_alert_target_id` (`target_id`)
~~~

## NOTIFICATION_CHANNEL

Routes notifications to a verified user destination.

| Column | MySQL definition | Purpose |
|---|---|---|
| `user_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related user via USER.user_id |
| `channel_seq` | `INT NOT NULL` | Position within the parent record’s sequence |
| `channel_type` | `VARCHAR(120) NOT NULL` | Delivery medium such as email or SMS |
| `destination_address` | `VARCHAR(128) NOT NULL` | Mailbox or endpoint to receive messages |
| `is_verified` | `BOOLEAN NOT NULL` | Whether the recipient confirmed this destination |
| `quiet_hours_start` | `TIME NULL` | Local time when routine messages are muted |
| `quiet_hours_end` | `TIME NULL` | Local time when routine messages may resume |

~~~sql
CHECK (`is_verified` IN (0,1))
PRIMARY KEY (`user_id`, `channel_seq`)
CONSTRAINT `fk_notification_channel_user_id` FOREIGN KEY (`user_id`) REFERENCES `USER` (`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE
~~~

## ROLE_PERMISSION

Grants an individual permission to a role.

| Column | MySQL definition | Purpose |
|---|---|---|
| `role_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related role via ROLE.role_id |
| `permission_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related permission via PERMISSION.permission_id |

~~~sql
PRIMARY KEY (`role_id`, `permission_id`)
CONSTRAINT `fk_role_permission_role_id` FOREIGN KEY (`role_id`) REFERENCES `ROLE` (`role_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_role_permission_permission_id` FOREIGN KEY (`permission_id`) REFERENCES `PERMISSION` (`permission_id`) ON DELETE RESTRICT ON UPDATE CASCADE
~~~

## SAVED_REPORT_DEFINITION

Stores reusable reporting filters and aggregation settings.

| Column | MySQL definition | Purpose |
|---|---|---|
| `report_def_id` | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Unique key for this saved report definition |
| `report_name` | `VARCHAR(255) NOT NULL` | Display label for the report |
| `report_type` | `VARCHAR(120) NOT NULL` | Category of analysis requested |
| `filter_criteria_json` | `JSON NOT NULL` | JSON predicates limiting report results |
| `time_granularity` | `VARCHAR(120) NOT NULL` | Time bucket used to aggregate the report |
| `top_n_limit` | `INT NOT NULL` | Maximum number of ranked entries returned |
| `created_at` | `DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Time this record was created |
| `created_by_user_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related user via USER.user_id |

~~~sql
PRIMARY KEY (`report_def_id`)
CONSTRAINT `fk_saved_report_definition_created_by_user_id` FOREIGN KEY (`created_by_user_id`) REFERENCES `USER` (`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_saved_report_definition_created_by_user_id` (`created_by_user_id`)
~~~

## TARIFF_PLAN

Defines a provider's pricing method and validity period.

| Column | MySQL definition | Purpose |
|---|---|---|
| `tariff_id` | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Unique key for this tariff plan |
| `tariff_name` | `VARCHAR(120) NOT NULL` | Display label for the tariff |
| `tariff_type` | `VARCHAR(120) NOT NULL` | Pricing method used to calculate charges |
| `currency_code` | `VARCHAR(10) NOT NULL` | Currency in which tariff rates are quoted |
| `fixed_monthly_charge` | `DECIMAL(14,4) NOT NULL` | Recurring amount independent of usage |
| `effective_from` | `DATE NOT NULL` | First day the pricing arrangement applies |
| `effective_to` | `DATE NULL` | Last applicable day, open ended when absent |
| `provider_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related utility provider via UTILITY_PROVIDER.provider_id |

~~~sql
PRIMARY KEY (`tariff_id`)
CONSTRAINT `fk_tariff_plan_provider_id` FOREIGN KEY (`provider_id`) REFERENCES `UTILITY_PROVIDER` (`provider_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_tariff_plan_provider_id` (`provider_id`)
CHECK (`fixed_monthly_charge` >= 0)
CHECK (`effective_to` IS NULL OR `effective_to` >= `effective_from`)
~~~

## THRESHOLD_POLICY

Sets limits for a metric on one monitored entity.

| Column | MySQL definition | Purpose |
|---|---|---|
| `policy_id` | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Unique key for this threshold policy |
| `policy_name` | `VARCHAR(255) NOT NULL` | Display label for the policy |
| `metric_type` | `VARCHAR(120) NOT NULL` | Physical or financial quantity being tracked |
| `upper_limit` | `DECIMAL(14,4) NULL` | Maximum permitted metric reading |
| `lower_limit` | `DECIMAL(14,4) NULL` | Minimum permitted metric reading |
| `evaluation_window_min` | `INT NOT NULL` | Minutes of measurements considered for a breach |
| `severity_level` | `VARCHAR(120) NOT NULL` | Urgency assigned to a resulting alert |
| `is_active` | `BOOLEAN NOT NULL` | Whether the configuration currently takes effect |
| `target_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related monitored entity via MONITORED_ENTITY.target_id |

~~~sql
CHECK (`is_active` IN (0,1))
CHECK ((upper_limit IS NOT NULL OR lower_limit IS NOT NULL) AND (upper_limit IS NULL OR lower_limit IS NULL OR upper_limit>lower_limit))
PRIMARY KEY (`policy_id`)
CONSTRAINT `fk_threshold_policy_target_id` FOREIGN KEY (`target_id`) REFERENCES `MONITORED_ENTITY` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_threshold_policy_target_id` (`target_id`)
KEY `ix_threshold_policy_search_severity_level` (`severity_level`)
KEY `ix_threshold_policy_search_is_active` (`is_active`)
CHECK (`evaluation_window_min` > 0)
~~~

## USER_ORG_MEMBERSHIP

Assigns a user a role within an organization.

| Column | MySQL definition | Purpose |
|---|---|---|
| `user_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related user via USER.user_id |
| `org_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related organization via ORGANIZATION.org_id |
| `role_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related role via ROLE.role_id |
| `joined_at` | `DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Start of this membership term |
| `job_title` | `VARCHAR(255) NOT NULL` | Position held within the organization |

~~~sql
PRIMARY KEY (`user_id`, `org_id`, `role_id`, `joined_at`)
CONSTRAINT `fk_user_org_membership_user_id` FOREIGN KEY (`user_id`) REFERENCES `USER` (`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_user_org_membership_org_id` FOREIGN KEY (`org_id`) REFERENCES `ORGANIZATION` (`org_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_user_org_membership_role_id` FOREIGN KEY (`role_id`) REFERENCES `ROLE` (`role_id`) ON DELETE RESTRICT ON UPDATE CASCADE
~~~

## USER_PHONE

Lists phone contacts for a user.

| Column | MySQL definition | Purpose |
|---|---|---|
| `user_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related user via USER.user_id |
| `phone_number` | `VARCHAR(128) NOT NULL` | Contact number associated with a user |

~~~sql
PRIMARY KEY (`user_id`, `phone_number`)
CONSTRAINT `fk_user_phone_user_id` FOREIGN KEY (`user_id`) REFERENCES `USER` (`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE
~~~

## USER_SESSION

Tracks login lifetime, client and revocation.

| Column | MySQL definition | Purpose |
|---|---|---|
| `session_id` | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Unique key for this user session |
| `token_hash` | `CHAR(64) NOT NULL` | Session lookup digest, hidden from reporting users |
| `ip_address` | `VARCHAR(128) NOT NULL` | Client network address at sign-in |
| `user_agent` | `TEXT NOT NULL` | Client software reported at login |
| `issued_at` | `DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Time this record was issued |
| `expires_at` | `DATETIME(3) NULL` | Time this record expires |
| `revoked_at` | `DATETIME(3) NULL` | Time this record was revoked |
| `user_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related user via USER.user_id |

~~~sql
CHECK ((expires_at IS NULL OR expires_at>issued_at) AND (revoked_at IS NULL OR revoked_at>=issued_at))
PRIMARY KEY (`session_id`)
CONSTRAINT `fk_user_session_user_id` FOREIGN KEY (`user_id`) REFERENCES `USER` (`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE
UNIQUE KEY `uq_user_session_token_hash` (`token_hash`)
KEY `ix_user_session_user_id` (`user_id`)
KEY `ix_user_session_search_expires_at` (`expires_at`)
~~~

## ALERT_DELIVERY_LOG

Records each attempt to send an alert through a channel.

| Column | MySQL definition | Purpose |
|---|---|---|
| `alert_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related alert via ALERT.alert_id |
| `delivery_seq` | `INT NOT NULL` | Position within the parent record’s sequence |
| `sent_at` | `DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Time this record was sent |
| `delivery_status` | `VARCHAR(120) NOT NULL` | Result of this notification attempt |
| `error_message` | `VARCHAR(255) NULL` | Explanation supplied when notification delivery fails |
| `channel_user_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related notification channel via NOTIFICATION_CHANNEL.user_id |
| `channel_seq` | `INT NOT NULL` | Identifies the related notification channel via NOTIFICATION_CHANNEL.channel_seq |

~~~sql
PRIMARY KEY (`alert_id`, `delivery_seq`)
CONSTRAINT `fk_alert_delivery_log_owner` FOREIGN KEY (`channel_user_id`, `channel_seq`) REFERENCES `NOTIFICATION_CHANNEL` (`user_id`, `channel_seq`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_alert_delivery_log_owner` (`channel_user_id`, `channel_seq`)
CONSTRAINT `fk_alert_delivery_log_alert_id` FOREIGN KEY (`alert_id`) REFERENCES `ALERT` (`alert_id`) ON DELETE RESTRICT ON UPDATE CASCADE
~~~

## BUILDING_ORGANIZATION

Links a property to its managing organization.

| Column | MySQL definition | Purpose |
|---|---|---|
| `target_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related building via BUILDING.target_id |
| `org_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related organization via ORGANIZATION.org_id |

~~~sql
PRIMARY KEY (`target_id`)
CONSTRAINT `fk_building_organization_target_id` FOREIGN KEY (`target_id`) REFERENCES `BUILDING` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_building_organization_org_id` FOREIGN KEY (`org_id`) REFERENCES `ORGANIZATION` (`org_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_building_organization_org_id` (`org_id`)
~~~

## COMMERCIAL_BUILDING

Describes business use, opening hours and efficiency goals.

| Column | MySQL definition | Purpose |
|---|---|---|
| `target_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related building via BUILDING.target_id |
| `commercial_category` | `VARCHAR(120) NOT NULL` | Business activity conducted at this property |
| `operating_hours_start` | `TIME NOT NULL` | Usual local opening time |
| `operating_hours_end` | `TIME NOT NULL` | Usual local closing time |
| `target_energy_star_score` | `DECIMAL(14,4) NOT NULL` | Desired building efficiency rating on a 100-point scale |

~~~sql
PRIMARY KEY (`target_id`)
CONSTRAINT `fk_commercial_building_target_id` FOREIGN KEY (`target_id`) REFERENCES `BUILDING` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CHECK (`target_energy_star_score` BETWEEN 0 AND 100)
~~~

## DASHBOARD_BUILDING

Selects properties to display on a dashboard.

| Column | MySQL definition | Purpose |
|---|---|---|
| `dashboard_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related dashboard via DASHBOARD.dashboard_id |
| `building_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related building via BUILDING.target_id |

~~~sql
PRIMARY KEY (`dashboard_id`)
CONSTRAINT `fk_dashboard_building_dashboard_id` FOREIGN KEY (`dashboard_id`) REFERENCES `DASHBOARD` (`dashboard_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_dashboard_building_building_id` FOREIGN KEY (`building_id`) REFERENCES `BUILDING` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_dashboard_building_building_id` (`building_id`)
~~~

## DASHBOARD_WIDGET

Configures one chart and its refresh schedule.

| Column | MySQL definition | Purpose |
|---|---|---|
| `dashboard_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related dashboard via DASHBOARD.dashboard_id |
| `widget_seq` | `INT NOT NULL` | Position within the parent record’s sequence |
| `widget_title` | `VARCHAR(255) NOT NULL` | Heading displayed above the chart |
| `chart_type` | `VARCHAR(120) NOT NULL` | Visual representation requested for the result set |
| `metric_query` | `TEXT NOT NULL` | Query supplying the widget's data |
| `refresh_interval_sec` | `INT NOT NULL` | Seconds between updates to the chart |
| `grid_position` | `TEXT NULL` | Placement on the dashboard |

~~~sql
PRIMARY KEY (`dashboard_id`, `widget_seq`)
CONSTRAINT `fk_dashboard_widget_dashboard_id` FOREIGN KEY (`dashboard_id`) REFERENCES `DASHBOARD` (`dashboard_id`) ON DELETE RESTRICT ON UPDATE CASCADE
~~~

## DEMAND_RESPONSE_EVENT

Specifies a utility's load reduction request and time window.

| Column | MySQL definition | Purpose |
|---|---|---|
| `dr_event_id` | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Unique key for this demand response event |
| `event_start` | `DATETIME(3) NOT NULL` | Beginning of the requested reduction interval |
| `event_end` | `DATETIME(3) NOT NULL` | End of the requested reduction interval |
| `requested_reduction_kw` | `DECIMAL(14,4) NOT NULL` | Target decrease in utility demand in kW |
| `event_status` | `VARCHAR(120) NOT NULL` | Lifecycle stage of the utility request |
| `dr_program_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related demand response program via DEMAND_RESPONSE_PROGRAM.dr_program_id |

~~~sql
CHECK (event_end>event_start AND requested_reduction_kw>0)
PRIMARY KEY (`dr_event_id`)
CONSTRAINT `fk_demand_response_event_dr_program_id` FOREIGN KEY (`dr_program_id`) REFERENCES `DEMAND_RESPONSE_PROGRAM` (`dr_program_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_demand_response_event_dr_program_id` (`dr_program_id`)
~~~

## DR_ENROLLMENT

Records a building's commitment to a demand response program.

| Column | MySQL definition | Purpose |
|---|---|---|
| `building_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related building via BUILDING.target_id |
| `dr_program_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related demand response program via DEMAND_RESPONSE_PROGRAM.dr_program_id |
| `enrolled_at` | `DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Time the site joined the program |
| `committed_reduction_kw` | `DECIMAL(14,4) NOT NULL` | Load reduction pledged by the site in kW |
| `opt_in_status` | `BOOLEAN NOT NULL` | Whether the site agreed to participate |

~~~sql
CHECK (`opt_in_status` IN (0,1))
PRIMARY KEY (`building_id`, `dr_program_id`, `enrolled_at`)
CONSTRAINT `fk_dr_enrollment_building_id` FOREIGN KEY (`building_id`) REFERENCES `BUILDING` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_dr_enrollment_dr_program_id` FOREIGN KEY (`dr_program_id`) REFERENCES `DEMAND_RESPONSE_PROGRAM` (`dr_program_id`) ON DELETE RESTRICT ON UPDATE CASCADE
~~~

## ENERGY_GOAL

Sets a performance objective for one building over a period.

| Column | MySQL definition | Purpose |
|---|---|---|
| `goal_id` | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Unique key for this energy goal |
| `goal_name` | `VARCHAR(255) NOT NULL` | Display label for the goal |
| `metric_type` | `VARCHAR(120) NOT NULL` | Physical or financial quantity being tracked |
| `target_value` | `DECIMAL(14,4) NOT NULL` | Desired numeric setting or metric result |
| `period_start` | `DATE NOT NULL` | First day included in the objective |
| `period_end` | `DATE NOT NULL` | Last day included in the objective |
| `building_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related building via BUILDING.target_id |

~~~sql
CHECK (period_end >= period_start)
CHECK (target_value>0)
PRIMARY KEY (`goal_id`)
CONSTRAINT `fk_energy_goal_building_id` FOREIGN KEY (`building_id`) REFERENCES `BUILDING` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_energy_goal_building_id` (`building_id`)
~~~

## FIRMWARE_RELEASE

Catalogs an installable software version for an equipment model.

| Column | MySQL definition | Purpose |
|---|---|---|
| `model_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related equipment model via EQUIPMENT_MODEL.model_id |
| `version_number` | `VARCHAR(120) NOT NULL` | Release identifier within a model |
| `release_date` | `DATE NOT NULL` | Day this firmware became available |
| `checksum_sha256` | `CHAR(64) NOT NULL` | Expected SHA-256 digest of the firmware image |
| `release_notes` | `TEXT NOT NULL` | Changes introduced by this version |
| `is_mandatory` | `BOOLEAN NOT NULL` | Whether this update is required |

~~~sql
CHECK (`is_mandatory` IN (0,1))
PRIMARY KEY (`model_id`, `version_number`)
CONSTRAINT `fk_firmware_release_model_id` FOREIGN KEY (`model_id`) REFERENCES `EQUIPMENT_MODEL` (`model_id`) ON DELETE RESTRICT ON UPDATE CASCADE
~~~

## FLOOR

Numbers and describes levels within a building.

| Column | MySQL definition | Purpose |
|---|---|---|
| `building_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related building via BUILDING.target_id |
| `floor_number` | `INT NOT NULL` | Level number within a building |
| `floor_label` | `VARCHAR(120) NOT NULL` | Human-readable name of the building level |
| `area_sqm` | `DECIMAL(14,4) NOT NULL` | Usable area in square metres |

~~~sql
CHECK (area_sqm>0)
PRIMARY KEY (`building_id`, `floor_number`)
CONSTRAINT `fk_floor_building_id` FOREIGN KEY (`building_id`) REFERENCES `BUILDING` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
~~~

## HARDWARE_ASSET

Tracks installed equipment by serial number and model.

| Column | MySQL definition | Purpose |
|---|---|---|
| `target_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related monitored entity via MONITORED_ENTITY.target_id |
| `serial_number` | `VARCHAR(128) NOT NULL` | Manufacturer's identifier for the installed unit |
| `install_date` | `DATE NOT NULL` | Day this physical unit was installed |
| `operational_state` | `VARCHAR(120) NOT NULL` | Current availability of the installed unit |
| `model_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related equipment model via EQUIPMENT_MODEL.model_id |

~~~sql
PRIMARY KEY (`target_id`)
CONSTRAINT `fk_hardware_asset_target_id` FOREIGN KEY (`target_id`) REFERENCES `MONITORED_ENTITY` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_hardware_asset_model_id` FOREIGN KEY (`model_id`) REFERENCES `EQUIPMENT_MODEL` (`model_id`) ON DELETE RESTRICT ON UPDATE CASCADE
UNIQUE KEY `uq_hardware_asset_serial_number` (`serial_number`)
KEY `ix_hardware_asset_model_id` (`model_id`)
~~~

## REPORT_BUILDING_SCOPE

Selects buildings included in a saved report.

| Column | MySQL definition | Purpose |
|---|---|---|
| `report_def_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related saved report definition via SAVED_REPORT_DEFINITION.report_def_id |
| `building_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related building via BUILDING.target_id |

~~~sql
PRIMARY KEY (`report_def_id`, `building_id`)
CONSTRAINT `fk_report_building_scope_report_def_id` FOREIGN KEY (`report_def_id`) REFERENCES `SAVED_REPORT_DEFINITION` (`report_def_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_report_building_scope_building_id` FOREIGN KEY (`building_id`) REFERENCES `BUILDING` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
~~~

## REPORT_SCHEDULE

Specifies when and how to export a saved report.

| Column | MySQL definition | Purpose |
|---|---|---|
| `report_schedule_id` | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Unique key for this report schedule |
| `cron_expression` | `VARCHAR(255) NULL` | Recurring execution schedule in cron notation |
| `output_format` | `VARCHAR(120) NOT NULL` | File format requested for scheduled delivery |
| `is_active` | `BOOLEAN NOT NULL` | Whether the configuration currently takes effect |
| `last_run_at` | `DATETIME(3) NULL` | Time this record last produced a report |
| `report_def_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related saved report definition via SAVED_REPORT_DEFINITION.report_def_id |

~~~sql
CHECK (`is_active` IN (0,1))
PRIMARY KEY (`report_schedule_id`)
CONSTRAINT `fk_report_schedule_report_def_id` FOREIGN KEY (`report_def_id`) REFERENCES `SAVED_REPORT_DEFINITION` (`report_def_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_report_schedule_report_def_id` (`report_def_id`)
~~~

## RESIDENTIAL_BUILDING

Describes household occupancy and dwelling type.

| Column | MySQL definition | Purpose |
|---|---|---|
| `target_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related building via BUILDING.target_id |
| `dwelling_type` | `VARCHAR(120) NOT NULL` | Residential form such as apartment or townhouse |
| `occupant_count` | `INT NOT NULL` | Number of residents in the dwelling |

~~~sql
PRIMARY KEY (`target_id`)
CONSTRAINT `fk_residential_building_target_id` FOREIGN KEY (`target_id`) REFERENCES `BUILDING` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CHECK (`occupant_count` >= 0)
~~~

## RULE_ACTION

Orders commands that run when a rule fires.

| Column | MySQL definition | Purpose |
|---|---|---|
| `rule_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related automation rule via AUTOMATION_RULE.rule_id |
| `action_seq` | `INT NOT NULL` | Position within the parent record’s sequence |
| `command_name` | `VARCHAR(120) NOT NULL` | Operation requested by this rule action |
| `command_parameters` | `JSON NOT NULL` | JSON arguments sent with the action |
| `delay_seconds` | `INT NOT NULL` | Seconds to wait before issuing the command |

~~~sql
CHECK (delay_seconds>=0)
PRIMARY KEY (`rule_id`, `action_seq`)
CONSTRAINT `fk_rule_action_rule_id` FOREIGN KEY (`rule_id`) REFERENCES `AUTOMATION_RULE` (`rule_id`) ON DELETE RESTRICT ON UPDATE CASCADE
~~~

## RULE_CONDITION

Compares a monitored metric with a rule threshold.

| Column | MySQL definition | Purpose |
|---|---|---|
| `rule_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related automation rule via AUTOMATION_RULE.rule_id |
| `condition_seq` | `INT NOT NULL` | Position within the parent record’s sequence |
| `metric_name` | `VARCHAR(120) NOT NULL` | Measurement evaluated by the condition |
| `comparison_operator` | `VARCHAR(120) NOT NULL` | Test applied between the observed value and threshold |
| `threshold_value` | `DECIMAL(14,4) NOT NULL` | Reference value used to evaluate this condition |
| `unit` | `VARCHAR(120) NOT NULL` | Measurement scale used for the comparison |
| `target_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related monitored entity via MONITORED_ENTITY.target_id |

~~~sql
PRIMARY KEY (`rule_id`, `condition_seq`)
CONSTRAINT `fk_rule_condition_rule_id` FOREIGN KEY (`rule_id`) REFERENCES `AUTOMATION_RULE` (`rule_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_rule_condition_target_id` FOREIGN KEY (`target_id`) REFERENCES `MONITORED_ENTITY` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_rule_condition_target_id` (`target_id`)
~~~

## RULE_TRIGGER

Defines a schedule or event that starts rule evaluation.

| Column | MySQL definition | Purpose |
|---|---|---|
| `rule_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related automation rule via AUTOMATION_RULE.rule_id |
| `trigger_seq` | `INT NOT NULL` | Position within the parent record’s sequence |
| `trigger_type` | `VARCHAR(120) NOT NULL` | Mechanism that initiates rule evaluation |
| `cron_expression` | `VARCHAR(255) NULL` | Recurring execution schedule in cron notation |
| `event_source_type` | `VARCHAR(120) NULL` | Kind of incoming event that initiates evaluation |

~~~sql
CHECK ((trigger_type='schedule' AND NULLIF(TRIM(cron_expression),'') IS NOT NULL AND event_source_type IS NULL) OR (trigger_type='event' AND NULLIF(TRIM(event_source_type),'') IS NOT NULL AND cron_expression IS NULL))
PRIMARY KEY (`rule_id`, `trigger_seq`)
CONSTRAINT `fk_rule_trigger_rule_id` FOREIGN KEY (`rule_id`) REFERENCES `AUTOMATION_RULE` (`rule_id`) ON DELETE RESTRICT ON UPDATE CASCADE
~~~

## SCHEDULE_OVERRIDE

Temporarily changes automation behavior at a building.

| Column | MySQL definition | Purpose |
|---|---|---|
| `override_id` | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Unique key for this schedule override |
| `reason` | `VARCHAR(255) NOT NULL` | Justification for changing normal operation |
| `start_at` | `DATETIME(3) NOT NULL` | Time this record takes effect |
| `end_at` | `DATETIME(3) NULL` | Time this record ceases to apply |
| `override_mode` | `VARCHAR(120) NOT NULL` | How normal automation is changed during the interval |
| `building_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related building via BUILDING.target_id |

~~~sql
CHECK (end_at IS NULL OR end_at>start_at)
PRIMARY KEY (`override_id`)
CONSTRAINT `fk_schedule_override_building_id` FOREIGN KEY (`building_id`) REFERENCES `BUILDING` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_schedule_override_building_id` (`building_id`)
~~~

## SMART_DEVICE_MODEL

Specifies a device design's power draw and communications.

| Column | MySQL definition | Purpose |
|---|---|---|
| `model_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related equipment model via EQUIPMENT_MODEL.model_id |
| `rated_power_watts` | `DECIMAL(14,4) NOT NULL` | Nominal power demand when operating in watts |
| `standby_power_watts` | `DECIMAL(14,4) NOT NULL` | Power consumed while idle in watts |
| `communication_protocol` | `VARCHAR(120) NOT NULL` | Network standard used to communicate with devices |

~~~sql
PRIMARY KEY (`model_id`)
CONSTRAINT `fk_smart_device_model_model_id` FOREIGN KEY (`model_id`) REFERENCES `EQUIPMENT_MODEL` (`model_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CHECK (`rated_power_watts` >= 0 AND `standby_power_watts` >= 0)
~~~

## TARIFF_TIER

Prices successive bands of electricity consumption.

| Column | MySQL definition | Purpose |
|---|---|---|
| `tariff_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related tariff plan via TARIFF_PLAN.tariff_id |
| `tier_number` | `INT NOT NULL` | Order of the consumption bracket |
| `max_kwh` | `DECIMAL(14,4) NULL` | Cumulative upper bound in kWh, NULL for an uncapped tier |
| `rate_per_kwh` | `DECIMAL(14,4) NOT NULL` | Price for each kilowatt-hour in this band |

~~~sql
PRIMARY KEY (`tariff_id`, `tier_number`)
CONSTRAINT `fk_tariff_tier_tariff_id` FOREIGN KEY (`tariff_id`) REFERENCES `TARIFF_PLAN` (`tariff_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CHECK (`tier_number` > 0 AND `rate_per_kwh` >= 0)
CHECK (`max_kwh` IS NULL OR `max_kwh` > 0)
~~~

## THRESHOLD_ALERT

Records the actual measurement and policy limit behind an alert.

| Column | MySQL definition | Purpose |
|---|---|---|
| `alert_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related alert via ALERT.alert_id |
| `observed_value` | `DECIMAL(14,4) NOT NULL` | Measurement that crossed the configured boundary |
| `breached_limit_value` | `DECIMAL(14,4) NOT NULL` | Limit in force when the alert fired |
| `policy_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related threshold policy via THRESHOLD_POLICY.policy_id |

~~~sql
PRIMARY KEY (`alert_id`)
CONSTRAINT `fk_threshold_alert_alert_id` FOREIGN KEY (`alert_id`) REFERENCES `ALERT` (`alert_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_threshold_alert_policy_id` FOREIGN KEY (`policy_id`) REFERENCES `THRESHOLD_POLICY` (`policy_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_threshold_alert_policy_id` (`policy_id`)
~~~

## THRESHOLD_POLICY_ESCALATION_POLICY

Routes policy breaches to an escalation plan.

| Column | MySQL definition | Purpose |
|---|---|---|
| `policy_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related threshold policy via THRESHOLD_POLICY.policy_id |
| `escalation_policy_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related escalation policy via ESCALATION_POLICY.escalation_policy_id |

~~~sql
PRIMARY KEY (`policy_id`)
CONSTRAINT `fk_threshold_policy_escalation_policy_policy_id` FOREIGN KEY (`policy_id`) REFERENCES `THRESHOLD_POLICY` (`policy_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_threshold_policy_escalation_policy_escalation_policy_id` FOREIGN KEY (`escalation_policy_id`) REFERENCES `ESCALATION_POLICY` (`escalation_policy_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_threshold_policy_escalation_policy_escalation_policy_id` (`escalation_policy_id`)
~~~

## TIME_OF_USE_WINDOW

Prices usage during a seasonal time band.

| Column | MySQL definition | Purpose |
|---|---|---|
| `tariff_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related tariff plan via TARIFF_PLAN.tariff_id |
| `window_code` | `VARCHAR(120) NOT NULL` | Identifier for the time band within its plan |
| `season_name` | `VARCHAR(120) NOT NULL` | Display label for the season |
| `day_type` | `VARCHAR(120) NOT NULL` | Calendar class to which this rate applies |
| `start_time` | `TIME NOT NULL` | Inclusive beginning of the rate interval |
| `end_time` | `TIME NOT NULL` | Exclusive end of the pricing interval |
| `rate_per_kwh` | `DECIMAL(14,4) NOT NULL` | Price for each kilowatt-hour in this band |
| `demand_charge_per_kw` | `DECIMAL(14,4) NOT NULL` | Price per kilowatt of peak demand |

~~~sql
CHECK (start_time>=0 AND end_time>start_time AND end_time<='24:00:00' AND rate_per_kwh>=0 AND demand_charge_per_kw>=0)
PRIMARY KEY (`tariff_id`, `window_code`)
CONSTRAINT `fk_time_of_use_window_tariff_id` FOREIGN KEY (`tariff_id`) REFERENCES `TARIFF_PLAN` (`tariff_id`) ON DELETE RESTRICT ON UPDATE CASCADE
~~~

## USER_BUILDING_ROLE

Assigns a user's site privileges for a period.

| Column | MySQL definition | Purpose |
|---|---|---|
| `user_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related user via USER.user_id |
| `building_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related building via BUILDING.target_id |
| `role_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related role via ROLE.role_id |
| `assigned_at` | `DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Time the user received the role |
| `expires_at` | `DATETIME(3) NULL` | Time this record expires |

~~~sql
CHECK (expires_at IS NULL OR expires_at>assigned_at)
PRIMARY KEY (`user_id`, `building_id`, `role_id`, `assigned_at`)
CONSTRAINT `fk_user_building_role_user_id` FOREIGN KEY (`user_id`) REFERENCES `USER` (`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_user_building_role_building_id` FOREIGN KEY (`building_id`) REFERENCES `BUILDING` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_user_building_role_role_id` FOREIGN KEY (`role_id`) REFERENCES `ROLE` (`role_id`) ON DELETE RESTRICT ON UPDATE CASCADE
~~~

## UTILITY_ACCOUNT

Identifies a customer's service contract for a building.

| Column | MySQL definition | Purpose |
|---|---|---|
| `utility_account_id` | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Unique key for this utility account |
| `account_number` | `VARCHAR(128) NOT NULL` | External utility service reference |
| `customer_name` | `VARCHAR(120) NOT NULL` | Display label for the customer |
| `customer_type` | `VARCHAR(120) NOT NULL` | Billing class such as residential or commercial |
| `contract_start_date` | `DATE NOT NULL` | First day of contracted service |
| `contract_end_date` | `DATE NULL` | Final day of service under the contract |
| `account_status` | `VARCHAR(120) NOT NULL` | Lifecycle state controlling account availability |
| `building_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related building via BUILDING.target_id |

~~~sql
CHECK (account_status IN ('active','pending','suspended','closed'))
CHECK (contract_end_date IS NULL OR contract_end_date >= contract_start_date)
PRIMARY KEY (`utility_account_id`)
CONSTRAINT `fk_utility_account_building_id` FOREIGN KEY (`building_id`) REFERENCES `BUILDING` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
UNIQUE KEY `uq_utility_account_account_number` (`account_number`)
KEY `ix_utility_account_building_id` (`building_id`)
KEY `ix_utility_account_search_account_status` (`account_status`)
~~~

## DR_EVENT_PARTICIPATION

Records a site's response to a reduction request.

| Column | MySQL definition | Purpose |
|---|---|---|
| `building_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related building via BUILDING.target_id |
| `dr_event_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related demand response event via DEMAND_RESPONSE_EVENT.dr_event_id |
| `response_status` | `VARCHAR(120) NOT NULL` | Site decision on the requested event |
| `actual_reduction_kw` | `DECIMAL(14,4) NOT NULL` | Measured decrease in demand in kW |

~~~sql
PRIMARY KEY (`building_id`, `dr_event_id`)
CONSTRAINT `fk_dr_event_participation_building_id` FOREIGN KEY (`building_id`) REFERENCES `BUILDING` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_dr_event_participation_dr_event_id` FOREIGN KEY (`dr_event_id`) REFERENCES `DEMAND_RESPONSE_EVENT` (`dr_event_id`) ON DELETE RESTRICT ON UPDATE CASCADE
~~~

## ELECTRICAL_PANEL

Describes the supply panel serving a building.

| Column | MySQL definition | Purpose |
|---|---|---|
| `target_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related hardware asset via HARDWARE_ASSET.target_id |
| `rated_amperage` | `INT NOT NULL` | Panel current capacity in amperes |
| `voltage_rating` | `DECIMAL(14,4) NOT NULL` | Nominal supply potential in volts |
| `phase_type` | `VARCHAR(120) NOT NULL` | Electrical supply configuration |
| `location_note` | `TEXT NULL` | Directions for finding the panel on site |
| `building_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related building via BUILDING.target_id |

~~~sql
PRIMARY KEY (`target_id`)
CONSTRAINT `fk_electrical_panel_target_id` FOREIGN KEY (`target_id`) REFERENCES `HARDWARE_ASSET` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_electrical_panel_building_id` FOREIGN KEY (`building_id`) REFERENCES `BUILDING` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_electrical_panel_building_id` (`building_id`)
CHECK (`rated_amperage` > 0 AND `voltage_rating` > 0)
~~~

## FIRMWARE_UPDATE_JOB

Tracks installation of a specific release on an asset. Triggers check the release using the asset model and version.

| Column | MySQL definition | Purpose |
|---|---|---|
| `update_job_id` | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Unique key for this firmware update job |
| `scheduled_at` | `DATETIME(3) NOT NULL` | Time this record was scheduled |
| `started_at` | `DATETIME(3) NULL` | Time this record was started |
| `completed_at` | `DATETIME(3) NULL` | Time this record was completed |
| `job_status` | `VARCHAR(120) NOT NULL` | Progress or outcome of the firmware installation |
| `failure_reason` | `VARCHAR(255) NULL` | Diagnostic explanation of an unsuccessful update |
| `firmware_version_number` | `VARCHAR(120) NOT NULL` | Release version within the model of this asset |
| `asset_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related hardware asset via HARDWARE_ASSET.target_id |

~~~sql
CHECK (completed_at IS NULL OR (started_at IS NOT NULL AND completed_at>=started_at))
PRIMARY KEY (`update_job_id`)
CONSTRAINT `fk_firmware_update_job_asset_id` FOREIGN KEY (`asset_id`) REFERENCES `HARDWARE_ASSET` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_firmware_update_job_asset_id` (`asset_id`)
~~~

## MAINTENANCE_TICKET

Tracks repair work from opening to closure.

| Column | MySQL definition | Purpose |
|---|---|---|
| `ticket_id` | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Unique key for this maintenance ticket |
| `ticket_number` | `VARCHAR(255) NOT NULL` | Human-readable tracking reference for support |
| `issue_summary` | `TEXT NOT NULL` | Short description of the problem to repair |
| `priority` | `VARCHAR(120) NOT NULL` | Urgency used to order repairs |
| `ticket_status` | `VARCHAR(120) NOT NULL` | Current stage of repair work |
| `opened_at` | `DATETIME(3) NOT NULL` | Time this record was opened |
| `closed_at` | `DATETIME(3) NULL` | Time this record was closed |
| `asset_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related hardware asset via HARDWARE_ASSET.target_id |

~~~sql
CHECK (closed_at IS NULL OR closed_at>=opened_at)
PRIMARY KEY (`ticket_id`)
CONSTRAINT `fk_maintenance_ticket_asset_id` FOREIGN KEY (`asset_id`) REFERENCES `HARDWARE_ASSET` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
UNIQUE KEY `uq_maintenance_ticket_ticket_number` (`ticket_number`)
KEY `ix_maintenance_ticket_asset_id` (`asset_id`)
KEY `ix_maintenance_ticket_search_ticket_status` (`ticket_status`)
KEY `ix_maintenance_ticket_search_opened_at` (`opened_at`)
~~~

## MONTHLY_BILL

Defines one account's billing cycle and due date.

| Column | MySQL definition | Purpose |
|---|---|---|
| `bill_id` | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Unique key for this monthly bill |
| `period_start_date` | `DATE NOT NULL` | First day of usage included in the invoice |
| `period_end_date` | `DATE NOT NULL` | Last day of usage included in the invoice |
| `issue_date` | `DATE NOT NULL` | Date the invoice was issued |
| `due_date` | `DATE NOT NULL` | Payment deadline for the invoice |
| `utility_account_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related utility account via UTILITY_ACCOUNT.utility_account_id |

~~~sql
CHECK (issue_date>=period_end_date)
UNIQUE KEY `uq_cycle` (`utility_account_id`, `period_start_date`)
PRIMARY KEY (`bill_id`)
CONSTRAINT `fk_monthly_bill_utility_account_id` FOREIGN KEY (`utility_account_id`) REFERENCES `UTILITY_ACCOUNT` (`utility_account_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_monthly_bill_search_due_date` (`due_date`)
KEY `ix_monthly_bill_search_period_start_date` (`period_start_date`)
CHECK (`period_end_date` >= `period_start_date`)
CHECK (`due_date` >= `issue_date`)
~~~

## OVERRIDE_SUSPENDED_RULE

Selects rules paused by a schedule override.

| Column | MySQL definition | Purpose |
|---|---|---|
| `override_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related schedule override via SCHEDULE_OVERRIDE.override_id |
| `rule_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related automation rule via AUTOMATION_RULE.rule_id |

~~~sql
PRIMARY KEY (`override_id`, `rule_id`)
CONSTRAINT `fk_override_suspended_rule_override_id` FOREIGN KEY (`override_id`) REFERENCES `SCHEDULE_OVERRIDE` (`override_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_override_suspended_rule_rule_id` FOREIGN KEY (`rule_id`) REFERENCES `AUTOMATION_RULE` (`rule_id`) ON DELETE RESTRICT ON UPDATE CASCADE
~~~

## REPORT_SCHEDULE_RECIPIENT

Lists users subscribed to a scheduled report.

| Column | MySQL definition | Purpose |
|---|---|---|
| `report_schedule_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related report schedule via REPORT_SCHEDULE.report_schedule_id |
| `recipient_user_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related user via USER.user_id |
| `subscribed_at` | `DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Time the recipient joined the mailing list |

~~~sql
PRIMARY KEY (`report_schedule_id`, `recipient_user_id`)
CONSTRAINT `fk_report_schedule_recipient_report_schedule_id` FOREIGN KEY (`report_schedule_id`) REFERENCES `REPORT_SCHEDULE` (`report_schedule_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_report_schedule_recipient_recipient_user_id` FOREIGN KEY (`recipient_user_id`) REFERENCES `USER` (`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE
~~~

## SMART_DEVICE_MODEL_COMMAND

Lists commands supported by each device design.

| Column | MySQL definition | Purpose |
|---|---|---|
| `model_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related smart device model via SMART_DEVICE_MODEL.model_id |
| `supported_command` | `VARCHAR(120) NOT NULL` | Operation accepted by this device design |

~~~sql
PRIMARY KEY (`model_id`, `supported_command`)
CONSTRAINT `fk_smart_device_model_command_model_id` FOREIGN KEY (`model_id`) REFERENCES `SMART_DEVICE_MODEL` (`model_id`) ON DELETE RESTRICT ON UPDATE CASCADE
~~~

## SPACE

Describes a monitored room within a floor.

| Column | MySQL definition | Purpose |
|---|---|---|
| `target_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related monitored entity via MONITORED_ENTITY.target_id |
| `space_code` | `VARCHAR(120) NOT NULL` | Short room identifier used on site |
| `space_type` | `VARCHAR(120) NOT NULL` | Intended use of the room |
| `area_sqm` | `DECIMAL(14,4) NOT NULL` | Usable area in square metres |
| `occupancy_capacity` | `INT NULL` | Maximum number of people the room accommodates |
| `target_temp_c` | `DECIMAL(14,4) NULL` | Desired room temperature in degrees Celsius |
| `building_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related floor via FLOOR.building_id |
| `floor_number` | `INT NOT NULL` | Identifies the related floor via FLOOR.floor_number |

~~~sql
CHECK (area_sqm>0 AND (occupancy_capacity IS NULL OR occupancy_capacity>=0))
PRIMARY KEY (`target_id`)
CONSTRAINT `fk_space_owner` FOREIGN KEY (`building_id`, `floor_number`) REFERENCES `FLOOR` (`building_id`, `floor_number`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_space_owner` (`building_id`, `floor_number`)
CONSTRAINT `fk_space_target_id` FOREIGN KEY (`target_id`) REFERENCES `MONITORED_ENTITY` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
~~~

## TARIFF_SUBSCRIPTION

Tracks which tariff applies to an account over time.

| Column | MySQL definition | Purpose |
|---|---|---|
| `utility_account_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related utility account via UTILITY_ACCOUNT.utility_account_id |
| `effective_from` | `DATE NOT NULL` | First day the pricing arrangement applies |
| `effective_to` | `DATE NULL` | Last applicable day, open ended when absent |
| `tariff_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related tariff plan via TARIFF_PLAN.tariff_id |

~~~sql
CHECK (effective_to IS NULL OR effective_to>=effective_from)
PRIMARY KEY (`utility_account_id`, `effective_from`)
CONSTRAINT `fk_tariff_subscription_utility_account_id` FOREIGN KEY (`utility_account_id`) REFERENCES `UTILITY_ACCOUNT` (`utility_account_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_tariff_subscription_tariff_id` FOREIGN KEY (`tariff_id`) REFERENCES `TARIFF_PLAN` (`tariff_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_tariff_subscription_tariff_id` (`tariff_id`)
~~~

## WARRANTY

Records repair coverage for one installed asset.

| Column | MySQL definition | Purpose |
|---|---|---|
| `warranty_id` | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Unique key for this warranty |
| `provider_name` | `VARCHAR(120) NOT NULL` | Display label for the provider |
| `policy_number` | `VARCHAR(128) NOT NULL` | Reference for a warranty claim |
| `start_date` | `DATE NOT NULL` | Day warranty protection begins |
| `end_date` | `DATE NOT NULL` | Day warranty coverage expires |
| `coverage_terms` | `TEXT NULL` | Repairs and exclusions covered by the warranty |
| `asset_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related hardware asset via HARDWARE_ASSET.target_id |

~~~sql
CHECK (end_date>=start_date)
PRIMARY KEY (`warranty_id`)
CONSTRAINT `fk_warranty_asset_id` FOREIGN KEY (`asset_id`) REFERENCES `HARDWARE_ASSET` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_warranty_asset_id` (`asset_id`)
~~~

## BILL_LINE_ITEM

Itemizes quantities and prices on a bill.

| Column | MySQL definition | Purpose |
|---|---|---|
| `bill_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related monthly bill via MONTHLY_BILL.bill_id |
| `line_number` | `INT NOT NULL` | Position of this charge within the invoice |
| `charge_category` | `VARCHAR(120) NOT NULL` | Classifies the line as a service or usage charge |
| `description` | `TEXT NULL` | Explains the bill line item to the user |
| `quantity` | `DECIMAL(14,4) NOT NULL` | Number of billable units, one for a flat charge |
| `unit_rate` | `DECIMAL(14,4) NOT NULL` | Price per billable unit before rounding |

~~~sql
PRIMARY KEY (`bill_id`, `line_number`)
CONSTRAINT `fk_bill_line_item_bill_id` FOREIGN KEY (`bill_id`) REFERENCES `MONTHLY_BILL` (`bill_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CHECK (`quantity` >= 0 AND `unit_rate` >= 0)
~~~

## BILL_TAX_APPLICATION

Preserves the rate and monetary tax actually assessed.

| Column | MySQL definition | Purpose |
|---|---|---|
| `bill_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related monthly bill via MONTHLY_BILL.bill_id |
| `tax_rule_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related tax or fee rule via TAX_OR_FEE_RULE.tax_rule_id |
| `applied_rate` | `DECIMAL(14,4) NOT NULL` | Tax fraction used at billing time |
| `calculated_tax` | `DECIMAL(14,2) NOT NULL` | Tax in account currency rounded to cents |

~~~sql
CHECK (calculated_tax >= 0)
CHECK (applied_rate >= 0)
PRIMARY KEY (`bill_id`, `tax_rule_id`)
CONSTRAINT `fk_bill_tax_application_bill_id` FOREIGN KEY (`bill_id`) REFERENCES `MONTHLY_BILL` (`bill_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_bill_tax_application_tax_rule_id` FOREIGN KEY (`tax_rule_id`) REFERENCES `TAX_OR_FEE_RULE` (`tax_rule_id`) ON DELETE RESTRICT ON UPDATE CASCADE
~~~

## CIRCUIT

Identifies a protected branch of an electrical panel.

| Column | MySQL definition | Purpose |
|---|---|---|
| `target_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related monitored entity via MONITORED_ENTITY.target_id |
| `breaker_slot` | `INT NOT NULL` | Physical breaker position in the panel |
| `breaker_amps` | `INT NOT NULL` | Current at which the breaker is rated in amperes |
| `circuit_type` | `VARCHAR(120) NOT NULL` | Purpose of the connected branch |
| `is_critical_load` | `BOOLEAN NOT NULL` | Whether to protect this branch from load shedding |
| `panel_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related electrical panel via ELECTRICAL_PANEL.target_id |

~~~sql
CHECK (`is_critical_load` IN (0,1))
PRIMARY KEY (`target_id`)
CONSTRAINT `fk_circuit_target_id` FOREIGN KEY (`target_id`) REFERENCES `MONITORED_ENTITY` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_circuit_panel_id` FOREIGN KEY (`panel_id`) REFERENCES `ELECTRICAL_PANEL` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_circuit_panel_id` (`panel_id`)
CHECK (`breaker_amps` > 0)
~~~

## ENVIRONMENTAL_SENSOR

Locates a calibrated environmental probe in a room.

| Column | MySQL definition | Purpose |
|---|---|---|
| `target_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related hardware asset via HARDWARE_ASSET.target_id |
| `calibration_date` | `DATE NOT NULL` | Day the instrument was checked for accuracy |
| `space_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related space via SPACE.target_id |

~~~sql
PRIMARY KEY (`target_id`)
CONSTRAINT `fk_environmental_sensor_target_id` FOREIGN KEY (`target_id`) REFERENCES `HARDWARE_ASSET` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_environmental_sensor_space_id` FOREIGN KEY (`space_id`) REFERENCES `SPACE` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_environmental_sensor_space_id` (`space_id`)
~~~

## GATEWAY_HUB

Tracks a room's network hub and last contact.

| Column | MySQL definition | Purpose |
|---|---|---|
| `target_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related hardware asset via HARDWARE_ASSET.target_id |
| `mac_address` | `VARCHAR(128) NOT NULL` | Hardware network address of the gateway |
| `local_ip` | `VARCHAR(255) NULL` | Private network address assigned to the hub |
| `last_heartbeat_at` | `DATETIME(3) NULL` | Last successful heartbeat from this gateway |
| `space_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related space via SPACE.target_id |

~~~sql
PRIMARY KEY (`target_id`)
CONSTRAINT `fk_gateway_hub_target_id` FOREIGN KEY (`target_id`) REFERENCES `HARDWARE_ASSET` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_gateway_hub_space_id` FOREIGN KEY (`space_id`) REFERENCES `SPACE` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
UNIQUE KEY `uq_gateway_hub_mac_address` (`mac_address`)
KEY `ix_gateway_hub_space_id` (`space_id`)
~~~

## INVERTER

Describes conversion equipment connected to a panel.

| Column | MySQL definition | Purpose |
|---|---|---|
| `target_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related hardware asset via HARDWARE_ASSET.target_id |
| `rated_output_kw` | `DECIMAL(14,4) NOT NULL` | Nominal AC output of the inverter in kW |
| `efficiency_pct` | `DECIMAL(14,4) NOT NULL` | Percentage of input power converted to useful output |
| `panel_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related electrical panel via ELECTRICAL_PANEL.target_id |

~~~sql
CHECK (rated_output_kw>0 AND efficiency_pct BETWEEN 0 AND 100)
PRIMARY KEY (`target_id`)
CONSTRAINT `fk_inverter_target_id` FOREIGN KEY (`target_id`) REFERENCES `HARDWARE_ASSET` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_inverter_panel_id` FOREIGN KEY (`panel_id`) REFERENCES `ELECTRICAL_PANEL` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_inverter_panel_id` (`panel_id`)
~~~

## MAINTENANCE_LOG

Records a repair step, technician effort and parts expense.

| Column | MySQL definition | Purpose |
|---|---|---|
| `ticket_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related maintenance ticket via MAINTENANCE_TICKET.ticket_id |
| `log_seq` | `INT NOT NULL` | Position within the parent record’s sequence |
| `work_performed` | `TEXT NOT NULL` | Description of diagnostics or repairs completed |
| `logged_at` | `DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Time this record was logged |
| `labor_minutes` | `INT NOT NULL` | Technician time charged in minutes |
| `parts_cost` | `DECIMAL(14,4) NULL` | Expense for replacement materials |
| `logged_by_user_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related user via USER.user_id |

~~~sql
CHECK (labor_minutes>=0 AND (parts_cost IS NULL OR parts_cost>=0))
PRIMARY KEY (`ticket_id`, `log_seq`)
CONSTRAINT `fk_maintenance_log_ticket_id` FOREIGN KEY (`ticket_id`) REFERENCES `MAINTENANCE_TICKET` (`ticket_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_maintenance_log_logged_by_user_id` FOREIGN KEY (`logged_by_user_id`) REFERENCES `USER` (`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_maintenance_log_logged_by_user_id` (`logged_by_user_id`)
~~~

## MAINTENANCE_TICKET_ALERT

Links repair tickets to the incidents that prompted them.

| Column | MySQL definition | Purpose |
|---|---|---|
| `ticket_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related maintenance ticket via MAINTENANCE_TICKET.ticket_id |
| `alert_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related alert via ALERT.alert_id |

~~~sql
PRIMARY KEY (`ticket_id`)
CONSTRAINT `fk_maintenance_ticket_alert_ticket_id` FOREIGN KEY (`ticket_id`) REFERENCES `MAINTENANCE_TICKET` (`ticket_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_maintenance_ticket_alert_alert_id` FOREIGN KEY (`alert_id`) REFERENCES `ALERT` (`alert_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_maintenance_ticket_alert_alert_id` (`alert_id`)
~~~

## MAINTENANCE_TICKET_USER

Assigns users to work on a repair ticket.

| Column | MySQL definition | Purpose |
|---|---|---|
| `ticket_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related maintenance ticket via MAINTENANCE_TICKET.ticket_id |
| `assignee_user_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related user via USER.user_id |

~~~sql
PRIMARY KEY (`ticket_id`)
CONSTRAINT `fk_maintenance_ticket_user_ticket_id` FOREIGN KEY (`ticket_id`) REFERENCES `MAINTENANCE_TICKET` (`ticket_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_maintenance_ticket_user_assignee_user_id` FOREIGN KEY (`assignee_user_id`) REFERENCES `USER` (`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_maintenance_ticket_user_assignee_user_id` (`assignee_user_id`)
~~~

## PAYMENT_BILL_ALLOCATION

Applies part or all of a payment to an invoice.

| Column | MySQL definition | Purpose |
|---|---|---|
| `payment_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related payment via PAYMENT.payment_id |
| `bill_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related monthly bill via MONTHLY_BILL.bill_id |
| `allocated_amount` | `DECIMAL(14,2) NOT NULL` | Portion of the payment applied to this bill |

~~~sql
PRIMARY KEY (`payment_id`, `bill_id`)
CONSTRAINT `fk_payment_bill_allocation_payment_id` FOREIGN KEY (`payment_id`) REFERENCES `PAYMENT` (`payment_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_payment_bill_allocation_bill_id` FOREIGN KEY (`bill_id`) REFERENCES `MONTHLY_BILL` (`bill_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CHECK (`allocated_amount` > 0)
~~~

## SMART_DEVICE

Locates a connected load and records remote control capability.

| Column | MySQL definition | Purpose |
|---|---|---|
| `target_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related hardware asset via HARDWARE_ASSET.target_id |
| `is_controllable` | `BOOLEAN NOT NULL` | Whether remote commands are supported |
| `space_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related space via SPACE.target_id |

~~~sql
CHECK (`is_controllable` IN (0,1))
PRIMARY KEY (`target_id`)
CONSTRAINT `fk_smart_device_target_id` FOREIGN KEY (`target_id`) REFERENCES `HARDWARE_ASSET` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_smart_device_space_id` FOREIGN KEY (`space_id`) REFERENCES `SPACE` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_smart_device_space_id` (`space_id`)
~~~

## UTILITY_METER

Specifies the meter measuring grid flows at a panel.

| Column | MySQL definition | Purpose |
|---|---|---|
| `target_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related hardware asset via HARDWARE_ASSET.target_id |
| `meter_type` | `VARCHAR(120) NOT NULL` | Meter technology used to collect readings |
| `directionality` | `VARCHAR(255) NOT NULL` | Whether the meter registers one or both flow directions |
| `unit_of_measure` | `VARCHAR(120) NOT NULL` | Scale used to report metered energy |
| `is_primary_billing` | `BOOLEAN NOT NULL` | Whether readings drive billing |
| `panel_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related electrical panel via ELECTRICAL_PANEL.target_id |

~~~sql
CHECK (`is_primary_billing` IN (0,1))
PRIMARY KEY (`target_id`)
CONSTRAINT `fk_utility_meter_target_id` FOREIGN KEY (`target_id`) REFERENCES `HARDWARE_ASSET` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_utility_meter_panel_id` FOREIGN KEY (`panel_id`) REFERENCES `ELECTRICAL_PANEL` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_utility_meter_panel_id` (`panel_id`)
~~~

## BATTERY_STORAGE

Describes storage connected to an inverter.

| Column | MySQL definition | Purpose |
|---|---|---|
| `target_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related hardware asset via HARDWARE_ASSET.target_id |
| `capacity_kwh` | `DECIMAL(14,4) NOT NULL` | Total stored energy capacity in kWh |
| `max_charge_kw` | `DECIMAL(14,4) NOT NULL` | Maximum input power in kW |
| `max_discharge_kw` | `DECIMAL(14,4) NOT NULL` | Maximum output power from storage in kW |
| `min_reserve_pct` | `DECIMAL(14,4) NOT NULL` | Minimum charge percentage held back from discharge |
| `inverter_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related inverter via INVERTER.target_id |

~~~sql
CHECK (capacity_kwh>0 AND max_charge_kw>0 AND max_discharge_kw>0)
PRIMARY KEY (`target_id`)
CONSTRAINT `fk_battery_storage_target_id` FOREIGN KEY (`target_id`) REFERENCES `HARDWARE_ASSET` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_battery_storage_inverter_id` FOREIGN KEY (`inverter_id`) REFERENCES `INVERTER` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_battery_storage_inverter_id` (`inverter_id`)
CHECK (`min_reserve_pct` BETWEEN 0 AND 100)
~~~

## CALIBRATION_RECORD

Documents meter accuracy tests and their next due date.

| Column | MySQL definition | Purpose |
|---|---|---|
| `meter_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related utility meter via UTILITY_METER.target_id |
| `calibration_date` | `DATE NOT NULL` | Day the instrument was checked for accuracy |
| `certificate_number` | `VARCHAR(255) NOT NULL` | Reference used to retrieve the calibration certificate |
| `drift_percent` | `DECIMAL(14,4) NOT NULL` | Measured percentage error against a reference |
| `technician_name` | `VARCHAR(255) NOT NULL` | Display label for the technician |
| `next_due_date` | `DATE NOT NULL` | Deadline for the next calibration |

~~~sql
CHECK (next_due_date>calibration_date)
PRIMARY KEY (`meter_id`, `calibration_date`)
CONSTRAINT `fk_calibration_record_meter_id` FOREIGN KEY (`meter_id`) REFERENCES `UTILITY_METER` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
~~~

## CONTROL_COMMAND

Tracks execution of a request sent to one device.

| Column | MySQL definition | Purpose |
|---|---|---|
| `command_id` | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Unique key for this control command |
| `command_type` | `VARCHAR(120) NOT NULL` | Operation requested of the device |
| `payload` | `JSON NOT NULL` | JSON parameters actually issued to the device |
| `issued_at` | `DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Time this record was issued |
| `executed_at` | `DATETIME(3) NULL` | Time the device executed the command |
| `execution_status` | `VARCHAR(120) NOT NULL` | Whether the device carried out the command |
| `device_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related smart device via SMART_DEVICE.target_id |

~~~sql
CHECK (executed_at IS NULL OR executed_at>=issued_at)
PRIMARY KEY (`command_id`)
CONSTRAINT `fk_control_command_device_id` FOREIGN KEY (`device_id`) REFERENCES `SMART_DEVICE` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_control_command_device_id` (`device_id`)
KEY `ix_control_command_search_execution_status` (`execution_status`)
KEY `ix_control_command_search_issued_at` (`issued_at`)
~~~

## DEVICE_GROUP_MEMBER

Adds a controllable load to a device group.

| Column | MySQL definition | Purpose |
|---|---|---|
| `group_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related device group via DEVICE_GROUP.group_id |
| `device_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related smart device via SMART_DEVICE.target_id |
| `added_at` | `DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Time this record was added |

~~~sql
PRIMARY KEY (`group_id`, `device_id`)
CONSTRAINT `fk_device_group_member_group_id` FOREIGN KEY (`group_id`) REFERENCES `DEVICE_GROUP` (`group_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_device_group_member_device_id` FOREIGN KEY (`device_id`) REFERENCES `SMART_DEVICE` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
~~~

## DEVICE_READING

Samples electrical load and energy use for one device.

| Column | MySQL definition | Purpose |
|---|---|---|
| `device_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related smart device via SMART_DEVICE.target_id |
| `recorded_at` | `DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Time of the device measurement |
| `power_watts` | `DECIMAL(14,4) NOT NULL` | Sampled real power in watts |
| `energy_kwh` | `DECIMAL(14,4) NOT NULL` | Energy consumed over the sampled interval in kWh |
| `voltage_volts` | `DECIMAL(14,4) NOT NULL` | Measured supply potential in volts |
| `current_amps` | `DECIMAL(14,4) NOT NULL` | Measured electrical current in amperes |
| `power_factor` | `DECIMAL(14,4) NOT NULL` | Ratio of real to apparent power |
| `device_status_snapshot` | `VARCHAR(120) NOT NULL` | Operating state at measurement time |

~~~sql
CHECK (power_watts>=0 AND voltage_volts>=0 AND current_amps>=0)
KEY `ix_device_date` (`recorded_at`)
PRIMARY KEY (`device_id`, `recorded_at`)
CONSTRAINT `fk_device_reading_device_id` FOREIGN KEY (`device_id`) REFERENCES `SMART_DEVICE` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CHECK (`energy_kwh` IS NULL OR `energy_kwh` >= 0)
CHECK (`power_factor` IS NULL OR `power_factor` BETWEEN 0 AND 1)
~~~

## ENVIRONMENTAL_SENSOR_METRIC

Lists measurements a probe can produce.

| Column | MySQL definition | Purpose |
|---|---|---|
| `target_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related environmental sensor via ENVIRONMENTAL_SENSOR.target_id |
| `measured_metric` | `VARCHAR(120) NOT NULL` | Quantity the probe is capable of measuring |

~~~sql
PRIMARY KEY (`target_id`, `measured_metric`)
CONSTRAINT `fk_environmental_sensor_metric_target_id` FOREIGN KEY (`target_id`) REFERENCES `ENVIRONMENTAL_SENSOR` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
~~~

## EV_CHARGER

Specifies an electric vehicle charging point's capabilities.

| Column | MySQL definition | Purpose |
|---|---|---|
| `target_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related smart device via SMART_DEVICE.target_id |
| `connector_type` | `VARCHAR(120) NOT NULL` | Physical plug standard accepted by the charger |
| `max_charge_kw` | `DECIMAL(14,4) NOT NULL` | Maximum input power in kW |
| `supports_v2g` | `BOOLEAN NOT NULL` | Whether energy can flow from vehicle to grid |

~~~sql
CHECK (`supports_v2g` IN (0,1))
PRIMARY KEY (`target_id`)
CONSTRAINT `fk_ev_charger_target_id` FOREIGN KEY (`target_id`) REFERENCES `SMART_DEVICE` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CHECK (`max_charge_kw` > 0)
~~~

## GENERATION_READING

Samples solar production and storage behavior.

| Column | MySQL definition | Purpose |
|---|---|---|
| `inverter_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related inverter via INVERTER.target_id |
| `measured_at` | `DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)` | Time of the inverter measurement |
| `solar_energy_kwh` | `DECIMAL(14,4) NOT NULL` | Measured solar energy for the register interval in kWh |
| `solar_output_kw` | `DECIMAL(14,4) NOT NULL` | Instantaneous photovoltaic generation in kW |
| `battery_flow_kw` | `DECIMAL(14,4) NOT NULL` | Signed battery power in kW, positive for discharge in the demo |
| `battery_soc_pct` | `DECIMAL(14,4) NOT NULL` | Stored energy as a percentage of full capacity |
| `inverter_temp_c` | `DECIMAL(14,4) NOT NULL` | Inverter operating temperature in degrees Celsius |

~~~sql
CHECK (solar_energy_kwh>=0)
PRIMARY KEY (`inverter_id`, `measured_at`)
CONSTRAINT `fk_generation_reading_inverter_id` FOREIGN KEY (`inverter_id`) REFERENCES `INVERTER` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CHECK (`solar_output_kw` >= 0)
CHECK (`battery_soc_pct` BETWEEN 0 AND 100)
~~~

## HVAC_DEVICE

Describes climate equipment capacity and setpoint range.

| Column | MySQL definition | Purpose |
|---|---|---|
| `target_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related smart device via SMART_DEVICE.target_id |
| `btu_rating` | `INT NOT NULL` | Nominal thermal capacity in BTU per hour |
| `min_temp_c` | `DECIMAL(14,4) NOT NULL` | Lowest supported climate setpoint in Celsius |
| `max_temp_c` | `DECIMAL(14,4) NOT NULL` | Highest supported climate setpoint in Celsius |

~~~sql
CHECK (min_temp_c<=max_temp_c AND btu_rating>0)
PRIMARY KEY (`target_id`)
CONSTRAINT `fk_hvac_device_target_id` FOREIGN KEY (`target_id`) REFERENCES `SMART_DEVICE` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
~~~

## METER_READING

Measures imported and exported grid energy and peak load.

| Column | MySQL definition | Purpose |
|---|---|---|
| `meter_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related utility meter via UTILITY_METER.target_id |
| `reading_timestamp` | `DATETIME(3) NOT NULL` | Time the meter interval was recorded |
| `import_kwh` | `DECIMAL(14,4) NOT NULL` | Energy purchased from the grid during this interval |
| `export_kwh` | `DECIMAL(14,4) NOT NULL` | Energy returned to the grid during this interval |
| `peak_demand_kw` | `DECIMAL(14,4) NOT NULL` | Highest demand in the measurement interval |
| `reading_source` | `VARCHAR(120) NOT NULL` | Origin or register band of the reading |

~~~sql
KEY `ix_meter_date` (`reading_timestamp`)
PRIMARY KEY (`meter_id`, `reading_timestamp`)
CONSTRAINT `fk_meter_reading_meter_id` FOREIGN KEY (`meter_id`) REFERENCES `UTILITY_METER` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CHECK (`import_kwh` >= 0 AND `export_kwh` >= 0 AND `peak_demand_kw` >= 0)
~~~

## RULE_ACTION_DEVICE

Selects devices affected by one automated action.

| Column | MySQL definition | Purpose |
|---|---|---|
| `rule_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related rule action via RULE_ACTION.rule_id |
| `action_seq` | `INT NOT NULL` | Identifies the related rule action via RULE_ACTION.action_seq |
| `device_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related smart device via SMART_DEVICE.target_id |

~~~sql
PRIMARY KEY (`rule_id`, `action_seq`, `device_id`)
CONSTRAINT `fk_rule_action_device_owner` FOREIGN KEY (`rule_id`, `action_seq`) REFERENCES `RULE_ACTION` (`rule_id`, `action_seq`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_rule_action_device_device_id` FOREIGN KEY (`device_id`) REFERENCES `SMART_DEVICE` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
~~~

## SCENE_DEVICE_SETTING

Defines the desired state of a device in a scene.

| Column | MySQL definition | Purpose |
|---|---|---|
| `scene_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related scene via SCENE.scene_id |
| `device_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related smart device via SMART_DEVICE.target_id |
| `target_state` | `VARCHAR(120) NOT NULL` | Device mode requested when the scene runs |
| `target_value` | `DECIMAL(14,4) NULL` | Desired numeric setting or metric result |

~~~sql
PRIMARY KEY (`scene_id`, `device_id`)
CONSTRAINT `fk_scene_device_setting_scene_id` FOREIGN KEY (`scene_id`) REFERENCES `SCENE` (`scene_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_scene_device_setting_device_id` FOREIGN KEY (`device_id`) REFERENCES `SMART_DEVICE` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
~~~

## SENSOR_SAMPLE

Records one battery state at the instant a probe takes a group of measurements.

| Column | MySQL definition | Purpose |
|---|---|---|
| `sensor_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related environmental sensor via ENVIRONMENTAL_SENSOR.target_id |
| `sampled_at` | `DATETIME(3) NOT NULL` | Time the probe took the measurements |
| `battery_percent` | `DECIMAL(7,4) NOT NULL` | Remaining probe battery as a percentage |

~~~sql
PRIMARY KEY (`sensor_id`, `sampled_at`)
CONSTRAINT `fk_sample_sensor` FOREIGN KEY (`sensor_id`) REFERENCES `ENVIRONMENTAL_SENSOR` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CHECK (battery_percent BETWEEN 0 AND 100)
~~~

## SENSOR_READING

Stores one measured value for each supported metric in a sample.

| Column | MySQL definition | Purpose |
|---|---|---|
| `sensor_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related environmental sensor metric via ENVIRONMENTAL_SENSOR_METRIC.target_id |
| `sampled_at` | `DATETIME(3) NOT NULL` | Identifies the related sensor sample via SENSOR_SAMPLE.sampled_at |
| `metric_type` | `VARCHAR(120) NOT NULL` | Identifies the related environmental sensor metric via ENVIRONMENTAL_SENSOR_METRIC.measured_metric |
| `measured_value` | `DECIMAL(14,4) NOT NULL` | Numeric sample expressed in the metric's units |

~~~sql
PRIMARY KEY (`sensor_id`, `sampled_at`, `metric_type`)
CONSTRAINT `fk_reading_sample` FOREIGN KEY (`sensor_id`, `sampled_at`) REFERENCES `SENSOR_SAMPLE` (`sensor_id`, `sampled_at`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_reading_metric` FOREIGN KEY (`sensor_id`, `metric_type`) REFERENCES `ENVIRONMENTAL_SENSOR_METRIC` (`target_id`, `measured_metric`) ON DELETE RESTRICT ON UPDATE CASCADE
~~~

## SMART_APPLIANCE

Describes appliance cycle and load management capabilities.

| Column | MySQL definition | Purpose |
|---|---|---|
| `target_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related smart device via SMART_DEVICE.target_id |
| `load_priority` | `INT NOT NULL` | Relative order for managing flexible demand |
| `supports_dimming` | `BOOLEAN NOT NULL` | Whether output can be adjusted continuously |
| `cycle_duration_min` | `INT NOT NULL` | Typical minutes required for one appliance run |

~~~sql
CHECK (`supports_dimming` IN (0,1))
PRIMARY KEY (`target_id`)
CONSTRAINT `fk_smart_appliance_target_id` FOREIGN KEY (`target_id`) REFERENCES `SMART_DEVICE` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
~~~

## SMART_DEVICE_CIRCUIT

Identifies the branch supplying a smart device.

| Column | MySQL definition | Purpose |
|---|---|---|
| `target_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related smart device via SMART_DEVICE.target_id |
| `circuit_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related circuit via CIRCUIT.target_id |

~~~sql
PRIMARY KEY (`target_id`)
CONSTRAINT `fk_smart_device_circuit_target_id` FOREIGN KEY (`target_id`) REFERENCES `SMART_DEVICE` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_smart_device_circuit_circuit_id` FOREIGN KEY (`circuit_id`) REFERENCES `CIRCUIT` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_smart_device_circuit_circuit_id` (`circuit_id`)
~~~

## SMART_DEVICE_GATEWAY_HUB

Identifies the network hub serving a smart device.

| Column | MySQL definition | Purpose |
|---|---|---|
| `target_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related smart device via SMART_DEVICE.target_id |
| `gateway_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related gateway hub via GATEWAY_HUB.target_id |

~~~sql
PRIMARY KEY (`target_id`)
CONSTRAINT `fk_smart_device_gateway_hub_target_id` FOREIGN KEY (`target_id`) REFERENCES `SMART_DEVICE` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_smart_device_gateway_hub_gateway_id` FOREIGN KEY (`gateway_id`) REFERENCES `GATEWAY_HUB` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_smart_device_gateway_hub_gateway_id` (`gateway_id`)
~~~

## SOLAR_ARRAY

Describes a photovoltaic installation feeding an inverter.

| Column | MySQL definition | Purpose |
|---|---|---|
| `array_id` | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Unique key for this solar array |
| `array_name` | `VARCHAR(255) NOT NULL` | Display label for the array |
| `rated_capacity_kw` | `DECIMAL(14,4) NOT NULL` | Peak nameplate power of the array in kW |
| `panel_count` | `INT NOT NULL` | Number of photovoltaic modules installed |
| `tilt_degrees` | `DECIMAL(14,4) NOT NULL` | Panel inclination relative to horizontal in degrees |
| `azimuth_degrees` | `DECIMAL(14,4) NOT NULL` | Compass direction of the panels in degrees |
| `commission_date` | `DATE NOT NULL` | Day the array entered service |
| `inverter_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related inverter via INVERTER.target_id |

~~~sql
CHECK (panel_count>0 AND rated_capacity_kw>0 AND tilt_degrees BETWEEN 0 AND 90 AND azimuth_degrees BETWEEN 0 AND 360)
PRIMARY KEY (`array_id`)
CONSTRAINT `fk_solar_array_inverter_id` FOREIGN KEY (`inverter_id`) REFERENCES `INVERTER` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_solar_array_inverter_id` (`inverter_id`)
~~~

## UTILITY_METER_UTILITY_ACCOUNT

Maps metering hardware to service accounts.

| Column | MySQL definition | Purpose |
|---|---|---|
| `target_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related utility meter via UTILITY_METER.target_id |
| `utility_account_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related utility account via UTILITY_ACCOUNT.utility_account_id |

~~~sql
PRIMARY KEY (`target_id`)
CONSTRAINT `fk_utility_meter_utility_account_target_id` FOREIGN KEY (`target_id`) REFERENCES `UTILITY_METER` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_utility_meter_utility_account_utility_account_id` FOREIGN KEY (`utility_account_id`) REFERENCES `UTILITY_ACCOUNT` (`utility_account_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_utility_meter_utility_account_utility_account_id` (`utility_account_id`)
~~~

## DR_COMMAND

Attributes a device command to a utility event.

| Column | MySQL definition | Purpose |
|---|---|---|
| `command_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related control command via CONTROL_COMMAND.command_id |
| `dr_event_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related demand response event via DEMAND_RESPONSE_EVENT.dr_event_id |

~~~sql
PRIMARY KEY (`command_id`)
CONSTRAINT `fk_dr_command_command_id` FOREIGN KEY (`command_id`) REFERENCES `CONTROL_COMMAND` (`command_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_dr_command_dr_event_id` FOREIGN KEY (`dr_event_id`) REFERENCES `DEMAND_RESPONSE_EVENT` (`dr_event_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_dr_command_dr_event_id` (`dr_event_id`)
~~~

## EV_CHARGING_SESSION

Tracks the interval and energy of a vehicle charge.

| Column | MySQL definition | Purpose |
|---|---|---|
| `charging_session_id` | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Unique key for this ev charging session |
| `started_at` | `DATETIME(3) NOT NULL` | Time this record was started |
| `ended_at` | `DATETIME(3) NULL` | End of the charging interval |
| `target_soc_pct` | `DECIMAL(14,4) NOT NULL` | Requested vehicle charge level as a percentage |
| `energy_delivered_kwh` | `DECIMAL(14,4) NOT NULL` | Total electricity supplied during this session |
| `charger_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related ev charger via EV_CHARGER.target_id |

~~~sql
CHECK (energy_delivered_kwh >= 0)
PRIMARY KEY (`charging_session_id`)
CONSTRAINT `fk_ev_charging_session_charger_id` FOREIGN KEY (`charger_id`) REFERENCES `EV_CHARGER` (`target_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_ev_charging_session_charger_id` (`charger_id`)
CHECK (`ended_at` IS NULL OR `ended_at` >= `started_at`)
CHECK (`target_soc_pct` BETWEEN 0 AND 100)
~~~

## MANUAL_COMMAND

Attributes a device command to a person.

| Column | MySQL definition | Purpose |
|---|---|---|
| `command_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related control command via CONTROL_COMMAND.command_id |
| `issued_by_user_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related user via USER.user_id |

~~~sql
PRIMARY KEY (`command_id`)
CONSTRAINT `fk_manual_command_command_id` FOREIGN KEY (`command_id`) REFERENCES `CONTROL_COMMAND` (`command_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_manual_command_issued_by_user_id` FOREIGN KEY (`issued_by_user_id`) REFERENCES `USER` (`user_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_manual_command_issued_by_user_id` (`issued_by_user_id`)
~~~

## RULE_COMMAND

Attributes a device command to an automation rule.

| Column | MySQL definition | Purpose |
|---|---|---|
| `command_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related control command via CONTROL_COMMAND.command_id |
| `rule_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related automation rule via AUTOMATION_RULE.rule_id |

~~~sql
PRIMARY KEY (`command_id`)
CONSTRAINT `fk_rule_command_command_id` FOREIGN KEY (`command_id`) REFERENCES `CONTROL_COMMAND` (`command_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_rule_command_rule_id` FOREIGN KEY (`rule_id`) REFERENCES `AUTOMATION_RULE` (`rule_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_rule_command_rule_id` (`rule_id`)
~~~

## SCENE_COMMAND

Attributes a device command to a scene.

| Column | MySQL definition | Purpose |
|---|---|---|
| `command_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related control command via CONTROL_COMMAND.command_id |
| `scene_id` | `BIGINT UNSIGNED NOT NULL` | Identifies the related scene via SCENE.scene_id |

~~~sql
PRIMARY KEY (`command_id`)
CONSTRAINT `fk_scene_command_command_id` FOREIGN KEY (`command_id`) REFERENCES `CONTROL_COMMAND` (`command_id`) ON DELETE RESTRICT ON UPDATE CASCADE
CONSTRAINT `fk_scene_command_scene_id` FOREIGN KEY (`scene_id`) REFERENCES `SCENE` (`scene_id`) ON DELETE RESTRICT ON UPDATE CASCADE
KEY `ix_scene_command_scene_id` (`scene_id`)
~~~
