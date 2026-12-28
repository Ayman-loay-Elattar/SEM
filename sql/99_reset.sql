-- Removes the demo schema and local application accounts.
DROP DATABASE IF EXISTS smart_home_energy_management;
DROP USER IF EXISTS 'shems_app'@'%';
DROP USER IF EXISTS 'shems_readonly'@'%';
DROP USER IF EXISTS 'shems_tech'@'%';

DROP USER IF EXISTS 'shems_web'@'%';
