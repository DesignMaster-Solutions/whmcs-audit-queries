-- Synthetic data only: the few WHMCS columns these queries read. Dates are relative to today, like the queries.
CREATE TABLE tblhosting (id INT PRIMARY KEY, userid INT, domain VARCHAR(100), domainstatus VARCHAR(20), suspendreason VARCHAR(100), nextduedate DATE, billingcycle VARCHAR(20));
CREATE TABLE tblinvoices (id INT PRIMARY KEY, userid INT, status VARCHAR(20), datepaid DATETIME);
CREATE TABLE tblinvoiceitems (id INT AUTO_INCREMENT PRIMARY KEY, invoiceid INT, type VARCHAR(30), relid INT, duedate DATE);
CREATE TABLE tblactivitylog (id INT AUTO_INCREMENT PRIMARY KEY, date DATETIME, description TEXT);

INSERT INTO tblhosting VALUES
 (1,  1, 'paidahead.example',  'Suspended', 'Overdue on Payment', CURDATE() + INTERVAL 20 DAY, 'Monthly'),      -- paid up, still off: query 1
 (2,  1, 'abuse.example',      'Suspended', 'Abuse report',       CURDATE() + INTERVAL 20 DAY, 'Monthly'),      -- suspended for another reason: ignored
 (3,  2, 'stillowes.example',  'Suspended', 'Overdue on Payment', CURDATE() - INTERVAL 10 DAY, 'Monthly'),      -- unpaid invoice open: the suspension WHMCS should make
 (4,  2, 'stuckdate.example',  'Active',    '',                   CURDATE() - INTERVAL 3 DAY,  'Monthly'),      -- paid 5 days ago, date did not move: query 2
 (5,  2, 'paidtoday.example',  'Active',    '',                   CURDATE() - INTERVAL 1 DAY,  'Monthly'),      -- paid yesterday, cron has not run: ignored
 (6,  3, 'free.example',       'Active',    '',                   CURDATE() - INTERVAL 3 DAY,  'Free Account'), -- free account: ignored
 (7,  3, 'moved.example',      'Active',    '',                   CURDATE() + INTERVAL 25 DAY, 'Monthly'),      -- paid and date moved: healthy
 (8,  4, 'nothingtopay.example','Suspended','Overdue on Payment', CURDATE() - INTERVAL 15 DAY, 'Monthly'),      -- only a cancelled invoice: query 3
 (9,  4, 'onetime.example',    'Suspended', 'Overdue on Payment', CURDATE() - INTERVAL 15 DAY, 'One Time'),     -- one time: ignored
 (10, 5, 'nouser.example',     'Active',    '',                   CURDATE() - INTERVAL 10 DAY, 'Monthly'),      -- suspend failed with a reason: query 4
 (11, 5, 'goneserver.example', 'Active',    '',                   CURDATE() - INTERVAL 10 DAY, 'Monthly'),      -- suspend failed twice: query 4, latest date
 (12, 5, 'lookalike.example',  'Active',    '',                   CURDATE() - INTERVAL 10 DAY, 'Monthly'),      -- log is for service 120, not 12: ignored
 (13, 5, 'nowoff.example',     'Suspended', 'Overdue on Payment', CURDATE() - INTERVAL 10 DAY, 'Monthly'),      -- failed once, suspended since (unpaid open): ignored
 (14, 5, 'oldfail.example',    'Active',    '',                   CURDATE() - INTERVAL 100 DAY,'Monthly');      -- failure 90 days ago: outside the window

INSERT INTO tblinvoices VALUES
 (301, 2, 'Unpaid',    NULL),
 (401, 2, 'Paid',      TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '10:00:00')),
 (501, 2, 'Paid',      TIMESTAMP(CURDATE() - INTERVAL 1 DAY, '10:00:00')),
 (601, 3, 'Paid',      TIMESTAMP(CURDATE() - INTERVAL 6 DAY, '10:00:00')),
 (701, 3, 'Paid',      TIMESTAMP(CURDATE() - INTERVAL 6 DAY, '10:00:00')),
 (801, 4, 'Cancelled', NULL),
 (1301, 5, 'Unpaid',   NULL);

INSERT INTO tblinvoiceitems (invoiceid, type, relid, duedate) VALUES
 (301, 'Hosting', 3, CURDATE() - INTERVAL 10 DAY),
 (401, 'Hosting', 4, CURDATE() - INTERVAL 3 DAY),
 (501, 'Hosting', 5, CURDATE() - INTERVAL 1 DAY),
 (601, 'Hosting', 6, CURDATE() - INTERVAL 3 DAY),
 (701, 'Hosting', 7, CURDATE() - INTERVAL 5 DAY),
 (801, 'Hosting', 8, CURDATE() - INTERVAL 15 DAY),
 (1301, 'Hosting', 13, CURDATE() - INTERVAL 10 DAY);

INSERT INTO tblactivitylog (date, description) VALUES
 (TIMESTAMP(CURDATE() - INTERVAL 3 DAY, '03:00:00'),  'Module Suspend Failed - Service ID: 10 - Username cannot be empty'),
 (TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '03:00:00'),  'Module Suspend Failed - Service ID: 11'),
 (TIMESTAMP(CURDATE() - INTERVAL 2 DAY, '03:00:00'),  'Module Suspend Failed - Service ID: 11'),
 (TIMESTAMP(CURDATE() - INTERVAL 2 DAY, '03:00:00'),  'Module Suspend Failed - Service ID: 120 - Server not found'),
 (TIMESTAMP(CURDATE() - INTERVAL 4 DAY, '03:00:00'),  'Module Suspend Failed - Service ID: 13'),
 (TIMESTAMP(CURDATE() - INTERVAL 90 DAY, '03:00:00'), 'Module Suspend Failed - Service ID: 14');
