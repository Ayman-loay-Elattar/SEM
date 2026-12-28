# Normalization and design decisions

The starting model maps the six system areas to 99 relations. The two repeating sets split into USER_PHONE and ENVIRONMENTAL_SENSOR_METRIC in 1NF. The sensor sample split adds one relation in 2NF. The final design has 102 relations. See schema.md for the complete key inventory and data_dictionary.md for domains.

## 1NF • One fact per field

A user can have multiple phone numbers. USER_PHONE stores one number for each user-number pair. No lists of phone numbers appear in USER. The same rule applies to commands and sensor capabilities. JSON fields are indivisible messages or configuration documents from the point of view of the application. Identities, measurement types, billing amounts and permissions remain independently queryable columns.

## 2NF • Dependence on the whole key

Dashboard names, currency codes and trigger rule names depend on a portion of their original composite keys. The final design keeps them in DASHBOARD, TARIFF_PLAN and AUTOMATION_RULE respectively.

The original bill tax relation had key (bill_id, tax_rule_id) and attributes calculation_type, applied_rate and calculated_tax. The rule alone determines calculation_type. Keeping a copy on every bill would create an update anomaly. TAX_OR_FEE_RULE already owns this fact. The application now keeps only the two key fields and the actual rate and amount for that assessment. They are historical facts, including possible bill-specific adjustments. The shared rule key determines one rule row, so joining it restores the calculation type without multiplying applications. A change of calculation method requires a new rule identity.

The original sensor key (sensor_id, sampled_at) assumed one metric per instant. This was a limitation of the key, not by itself a normal-form violation. A temperature and humidity observation can coincide. In the expanded relation (sensor_id, sampled_at, metric_type, measured_value, battery_percent), the first three attributes determine measured_value, but only the first two determine battery_percent. Repeating the charge across metrics could produce contradictory battery levels.

- SENSOR_SAMPLE has key (sensor_id, sampled_at) and stores battery_percent once.
- SENSOR_READING has key (sensor_id, sampled_at, metric_type) and stores measured_value.
- The shared pair is a key of SENSOR_SAMPLE. The join is lossless for observations and each dependency can be checked in its own relation. A second composite reference admits only metrics declared for that sensor.

For example, sensor 501 at noon on 15 January 2025 has one battery state and two metric rows. The design permits changing its recorded battery state once. A second temperature at that instant would conflict with the observation key.

## 3NF • Dependencies between non-key attributes

R71 removes firmware_model_id from FIRMWARE_UPDATE_JOB. Each asset determines a single model. Joining HARDWARE_ASSET on target_id = asset_id recovers it. The asset model and job version identify a FIRMWARE_RELEASE. Insert, update and release protection triggers enforce this derived reference.

For each nontrivial dependency X determines A, X must be a superkey or A a prime attribute. The following business assumptions delimit the review. Repeated values in sample data do not establish dependencies.

- An address is a site snapshot. Postal codes can span localities, cities can share names across countries and rounded coordinates do not define the operating time zone. No postal-code or city determinant is assumed.
- The account number is an alternate key. Customer name and customer class describe that service contract. A name is neither unique nor a shared customer identifier.
- The installed meter defines its configured unit. A technology label alone does not determine its unit.
- A membership title belongs to the user's particular organization, role and assignment start. Concurrent roles and later terms can have different titles.
- Observed levels, breached limits, invoice rates and assessed amounts describe historical events. A current policy or catalog price cannot reconstruct them.
- Time windows, tariff tiers, report widgets, line items and action sequences are numbered within their owners. The ordinal alone has no global meaning. Pure link tables with no non-key fields have no partial or transitive dependency on non-key fields.
- Manufacturer details stay with the manufacturer, model specifications with the model and serial-specific facts with the asset. Provider details stay with the provider. Foreign keys connect these levels without copying descriptive fields.
- Derived totals, ages, latencies and progress are calculated when queried. The schema retains measured inputs and historical settlements.

These assumptions support 3NF for the documented facts. A later shared customer master, global unit catalog or canonical address registry would introduce new dependencies requiring another review.
