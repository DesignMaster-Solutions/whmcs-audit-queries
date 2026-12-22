-- Synthetic data only: the few WHMCS columns these queries read. Dates are relative to today, like the queries.
CREATE TABLE tblconfiguration (setting VARCHAR(64), value TEXT);
CREATE TABLE tblproducts (id INT PRIMARY KEY, name VARCHAR(100), autoterminatedays INT);
CREATE TABLE tblhosting (id INT PRIMARY KEY, userid INT, packageid INT, server INT, regdate DATE, domain VARCHAR(100), domainstatus VARCHAR(20), nextduedate DATE, billingcycle VARCHAR(20), overideautosuspend TINYINT, suspendreason VARCHAR(100));
CREATE TABLE tbladdons (id INT PRIMARY KEY, name VARCHAR(100));
CREATE TABLE tblhostingaddons (id INT PRIMARY KEY, userid INT, hostingid INT, addonid INT, name VARCHAR(100), status VARCHAR(20), nextduedate DATE, billingcycle VARCHAR(20));
CREATE TABLE tblactivitylog (id INT AUTO_INCREMENT PRIMARY KEY, date DATETIME, description TEXT);

INSERT INTO tblconfiguration VALUES ('AutoTermination', 'on'), ('AutoTerminationDays', '120');
INSERT INTO tblproducts VALUES (1, 'Shared', 0), (2, '30-day trial', 30);
INSERT INTO tblhosting VALUES
 (1, 1, 1, 7, CURDATE() - INTERVAL 400 DAY, 'neverleaves.example', 'Suspended', CURDATE() - INTERVAL 200 DAY, 'Monthly', 0, 'Overdue on Payment'), -- two failed tries after an old success: queries 1 and 2
 (2, 1, 1, 7, CURDATE() - INTERVAL 400 DAY, 'fixedlater.example', 'Suspended', CURDATE() - INTERVAL 130 DAY, 'Monthly', 0, 'Overdue on Payment'), -- failed, then a success in the log: only query 2
 (3, 1, 1, 7, CURDATE() - INTERVAL 400 DAY, 'paidagain.example', 'Active', CURDATE() + INTERVAL 10 DAY, 'Monthly', 0, ''), -- failed once, client paid since: ignored
 (4, 2, 1, 7, CURDATE() - INTERVAL 400 DAY, 'skipped.example', 'Active', CURDATE() - INTERVAL 150 DAY, 'Monthly', 1, ''), -- never tried, suspension override on: query 2
 (5, 2, 1, 7, CURDATE() - INTERVAL 400 DAY, 'today.example', 'Suspended', CURDATE() - INTERVAL 121 DAY, 'Monthly', 0, 'Overdue on Payment'), -- the next cron run may still do it: ignored
 (6, 2, 1, 7, CURDATE() - INTERVAL 400 DAY, 'justover.example', 'Suspended', CURDATE() - INTERVAL 122 DAY, 'Monthly', 0, 'Overdue on Payment'), -- one day later: query 2
 (7, 2, 1, 7, CURDATE() - INTERVAL 400 DAY, 'waiting.example', 'Suspended', CURDATE() - INTERVAL 60 DAY, 'Monthly', 0, 'Overdue on Payment'), -- inside Termination Days: ignored
 (8, 2, 1, 7, CURDATE() - INTERVAL 400 DAY, 'free.example', 'Active', CURDATE() - INTERVAL 300 DAY, 'Free Account', 0, ''), -- free: ignored
 (9, 2, 1, 7, CURDATE() - INTERVAL 400 DAY, 'onetime.example', 'Suspended', CURDATE() - INTERVAL 300 DAY, 'One Time', 0, ''), -- one time: ignored
 (10, 3, 1, 7, CURDATE() - INTERVAL 400 DAY, 'stillonserver.example', 'Cancelled', CURDATE() - INTERVAL 150 DAY, 'Monthly', 0, ''), -- last try failed, closed by hand: query 4
 (11, 3, 1, 7, CURDATE() - INTERVAL 400 DAY, 'cleanexit.example', 'Terminated', CURDATE() - INTERVAL 150 DAY, 'Monthly', 0, ''), -- failed, then terminated: ignored
 (12, 3, 1, 7, CURDATE() - INTERVAL 400 DAY, 'neverfailed.example', 'Terminated', CURDATE() - INTERVAL 150 DAY, 'Monthly', 0, ''), -- ignored
 (13, 4, 2, 7, CURDATE() - INTERVAL 40 DAY, 'trialover.example', 'Active', NULL, 'Free Account', 0, ''), -- 30-day trial, day 40: query 5
 (14, 4, 2, 7, CURDATE() - INTERVAL 31 DAY, 'trialends.example', 'Active', NULL, 'Free Account', 0, ''), -- ends with the next cron run: ignored
 (15, 4, 2, 7, CURDATE() - INTERVAL 32 DAY, 'trialoneday.example', 'Suspended', NULL, 'Free Account', 0, ''), -- one day later: query 5
 (16, 4, 2, 7, CURDATE() - INTERVAL 40 DAY, 'trialdone.example', 'Terminated', NULL, 'Free Account', 0, ''), -- ignored
 (17, 4, 1, 7, CURDATE() - INTERVAL 400 DAY, 'nodate.example', 'Suspended', NULL, 'Monthly', 0, ''); -- empty due date: ignored

INSERT INTO tbladdons VALUES (1, 'SSL certificate');
INSERT INTO tblhostingaddons VALUES
 (1, 5, 90, 1, '',          'Active',    CURDATE() - INTERVAL 900 DAY, 'Quarterly'), -- service 90 was deleted, same number as service 1, refused by its own module: queries 1 and 2
 (2, 5, 4,  0, 'Backup',    'Suspended', CURDATE() - INTERVAL 130 DAY, 'Monthly'),   -- never tried: query 2
 (3, 5, 90, 0, 'Free tool', 'Active',    CURDATE() - INTERVAL 500 DAY, 'Free'),      -- free: ignored
 (4, 5, 90, 1, '',          'Cancelled', CURDATE() - INTERVAL 500 DAY, 'Monthly'),   -- closed after a refusal: query 4
 (5, 5, 90, 1, '',          'Terminated', CURDATE() - INTERVAL 500 DAY, 'Monthly');  -- refused, then terminated: ignored

INSERT INTO tblactivitylog (id, date, description) VALUES
 (1,  '2026-01-01 09:00:00', 'Module Terminate Successful - Service ID: 1'), -- created again later
 (2,  '2026-01-02 09:00:00', 'Module Terminate Failed - Service ID: 1 - Error: Could not connect'),
 (3,  '2026-01-03 09:00:00', 'Module Terminate Failed - Service ID: 1 - Error: Login attempt failed'),
 (4,  '2026-01-03 09:00:01', 'Module Terminate Failed - Addon ID: 1 - Error: Order has already expired.'),
 (5,  '2026-01-03 09:00:02', 'Module Terminate Failed - Service ID: 2 - Error: Could not connect'),
 (6,  '2026-01-04 09:00:02', 'Module Terminate Successful - Service ID: 2'),
 (7,  '2026-01-05 09:00:00', 'Module Terminate Failed - Service ID: 3 - Error: Could not connect'),
 (8,  '2026-01-06 09:00:00', 'Module Terminate Failed - Addon ID: 4 - Error: Not supported'),
 (9,  '2026-01-07 09:00:00', 'Module Terminate Failed - Service ID: 11 - Error: Could not connect'),
 (10, '2026-01-08 09:00:00', 'Module Terminate Successful - Service ID: 11'),
 (11, '2026-01-09 09:00:00', 'Module Terminate Failed - Service ID: 10 - Error: Access denied'),
 (12, '2026-01-10 09:00:00', 'Module Suspend Failed - Service ID: 7 - Error: Could not connect'),
 (13, '2026-01-11 09:00:00', 'Automated Task: Starting Overdue Terminations'),
 (14, '2026-01-12 09:00:00', 'Module Terminate Successful - Service ID: 12'),
 (15, '2026-01-13 09:00:00', 'Module Terminate Failed - Addon ID: 5 - Error: Not supported'),
 (16, '2026-01-14 09:00:00', 'Module Terminate Successful - Addon ID: 5');
