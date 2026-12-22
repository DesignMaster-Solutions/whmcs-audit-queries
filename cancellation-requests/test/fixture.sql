-- Synthetic data only: the few WHMCS columns these queries read. Dates are relative to today, like the queries.
CREATE TABLE tblcancelrequests (id INT PRIMARY KEY, date DATETIME, relid INT, type TEXT);
CREATE TABLE tblhosting (id INT PRIMARY KEY, userid INT, domain VARCHAR(100), domainstatus VARCHAR(20), nextduedate DATE, billingcycle VARCHAR(20), amount DECIMAL(16,2));
CREATE TABLE tbladdons (id INT PRIMARY KEY, name VARCHAR(100));
CREATE TABLE tblhostingaddons (id INT PRIMARY KEY, userid INT, hostingid INT, addonid INT, name VARCHAR(100), status VARCHAR(20), nextduedate DATE, billingcycle VARCHAR(20), recurring DECIMAL(16,2));
CREATE TABLE tblinvoices (id INT PRIMARY KEY, status VARCHAR(20), datepaid DATETIME);
CREATE TABLE tblinvoiceitems (id INT AUTO_INCREMENT PRIMARY KEY, invoiceid INT, type VARCHAR(30), relid INT, duedate DATE, amount DECIMAL(16,2));

INSERT INTO tblhosting VALUES
 (1,  1, 'endpassed.example',    'Active',    CURDATE() - INTERVAL 40 DAY, 'Monthly', 10.00),       -- period ended 40 days ago: query 1
 (2,  1, 'notyet.example',       'Active',    CURDATE() + INTERVAL 10 DAY, 'Monthly', 10.00),       -- period still running: healthy
 (3,  2, 'immediate.example',    'Suspended', CURDATE() + INTERVAL 20 DAY, 'Annually', 90.00),      -- immediate, 5 days ago: query 1
 (4,  2, 'askedtoday.example',   'Active',    CURDATE() + INTERVAL 20 DAY, 'Monthly', 10.00),       -- immediate, today: next cron run handles it
 (5,  3, 'done.example',         'Cancelled', CURDATE() - INTERVAL 40 DAY, 'Monthly', 10.00),       -- ended as asked, but still invoiced: query 2
 (6,  3, 'duetoday.example',     'Active',    CURDATE(),                   'Monthly', 10.00),       -- ends today: ignored
 (7,  4, 'lateask.example',      'Active',    CURDATE() - INTERVAL 60 DAY, 'Monthly', 12.00),       -- already overdue when asked, 10 days ago: query 1, ends on the request date
 (8,  4, 'changedmind.example',  'Active',    CURDATE() + INTERVAL 25 DAY, 'Monthly', 15.00),       -- paid the next period after asking: query 3
 (9,  5, 'secondask.example',    'Active',    CURDATE() + INTERVAL 15 DAY, 'Monthly', 10.00),       -- old Immediate, newer End of Billing Period: only the newer counts
 (10, 5, 'nodate.example',       'Active',    '1000-01-01',                'Free Account', 0.00),   -- no end date to compare: ignored
 (11, 6, 'askedlatetoday.example','Active',   CURDATE() - INTERVAL 30 DAY, 'Monthly', 10.00),       -- overdue, but asked today: ignored
 (12, 6, 'fraud.example',        'Fraud',     CURDATE() - INTERVAL 30 DAY, 'Monthly', 10.00);

INSERT INTO tblcancelrequests VALUES
 (1,  TIMESTAMP(CURDATE() - INTERVAL 50 DAY, '09:00:00'), 1, 'End of Billing Period'),
 (2,  TIMESTAMP(CURDATE() - INTERVAL 5 DAY,  '09:00:00'), 2, 'End of Billing Period'),
 (3,  TIMESTAMP(CURDATE() - INTERVAL 5 DAY,  '09:00:00'), 3, 'Immediate'),
 (4,  TIMESTAMP(CURDATE(), '00:00:01'),                   4, 'Immediate'),
 (5,  TIMESTAMP(CURDATE() - INTERVAL 45 DAY, '09:00:00'), 5, 'End of Billing Period'),
 (6,  TIMESTAMP(CURDATE() - INTERVAL 9 DAY,  '09:00:00'), 6, 'End of Billing Period'),
 (7,  TIMESTAMP(CURDATE() - INTERVAL 10 DAY, '09:00:00'), 7, 'End of Billing Period'),
 (8,  TIMESTAMP(CURDATE() - INTERVAL 8 DAY,  '09:00:00'), 8, 'End of Billing Period'),
 (9,  TIMESTAMP(CURDATE() - INTERVAL 90 DAY, '09:00:00'), 9, 'Immediate'),
 (10, TIMESTAMP(CURDATE() - INTERVAL 3 DAY,  '09:00:00'), 9, 'End of Billing Period'),
 (11, TIMESTAMP(CURDATE() - INTERVAL 30 DAY, '09:00:00'), 10, 'End of Billing Period'),
 (12, TIMESTAMP(CURDATE(), '00:00:01'),                   11, 'End of Billing Period'),
 (13, TIMESTAMP(CURDATE() - INTERVAL 30 DAY, '09:00:00'), 999, 'Immediate');                          -- service deleted since: ignored

INSERT INTO tblinvoices VALUES
 (501, 'Unpaid',    NULL),                                                -- period after the request: query 2
 (502, 'Cancelled', NULL),                                                -- WHMCS cancelled it: healthy
 (503, 'Unpaid',    NULL),                                                -- period before the request, used: ignored
 (504, 'Paid', TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '10:00:00')),        -- paid after asking: query 3
 (505, 'Paid', TIMESTAMP(CURDATE() - INTERVAL 12 DAY, '10:00:00')),       -- paid ahead, before asking: ignored
 (506, 'Paid', TIMESTAMP(CURDATE() - INTERVAL 1 DAY, '10:00:00')),        -- paid after asking, but for a period already used: ignored
 (507, 'Unpaid',    NULL),                                                -- domain with the same number as service 5: ignored
 (509, 'Refunded', TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '10:00:00')),    -- already refunded: ignored
 (510, 'Paid', TIMESTAMP(CURDATE() - INTERVAL 1 DAY, '10:00:00')),        -- domain with the same number as service 8: ignored
 (508, 'Paid', TIMESTAMP(CURDATE() - INTERVAL 4 DAY, '10:00:00'));        -- after the old request, before the newer one: ignored

INSERT INTO tblinvoiceitems (invoiceid, type, relid, duedate, amount) VALUES
 (501, 'Hosting', 5, CURDATE() - INTERVAL 40 DAY, 10.00),
 (502, 'Hosting', 1, CURDATE() - INTERVAL 40 DAY, 10.00),
 (503, 'Hosting', 7, CURDATE() - INTERVAL 60 DAY, 12.00),
 (504, 'Hosting', 8, CURDATE() - INTERVAL 5 DAY, 15.00),
 (505, 'Hosting', 2, CURDATE() - INTERVAL 1 DAY, 10.00),
 (506, 'Hosting', 3, CURDATE() - INTERVAL 30 DAY, 90.00),
 (507, 'DomainRegister', 5, CURDATE() - INTERVAL 40 DAY, 20.00),
 (507, 'DomainRegister', 8, CURDATE(), 20.00),
 (509, 'Hosting', 8, CURDATE() - INTERVAL 5 DAY, 15.00),
 (510, 'Domain', 8, CURDATE(), 20.00),
 (508, 'Hosting', 9, CURDATE() - INTERVAL 4 DAY, 10.00);

INSERT INTO tbladdons VALUES (1, 'Daily Backup'), (2, 'Dedicated IP');
INSERT INTO tblhostingaddons VALUES
 (1, 3, 5,  1, '',           'Active',    CURDATE() + INTERVAL 100 DAY, 'Annually', 24.00),            -- service cancelled: query 4, name from the add-on
 (2, 3, 5,  2, '',           'Cancelled', CURDATE() + INTERVAL 100 DAY, 'Annually', 24.00),            -- cancelled with the service: healthy
 (3, 1, 1,  1, '',           'Active',    CURDATE() + INTERVAL 100 DAY, 'Annually', 24.00),            -- service still there: ignored
 (4, 3, 5,  2, '',           'Active',    '1000-01-01',                 'Free Account', 0.00),        -- free: ignored
 (5, 6, 12, 0, 'Setup help', 'Active',    CURDATE() - INTERVAL 5 DAY,   'Monthly', 5.00),             -- service marked Fraud: query 4, custom name
 (7, 3, 5,  2, '',           'Active',    CURDATE() + INTERVAL 100 DAY, 'Annually', 0.00),             -- priced at zero: ignored
 (6, 3, 5,  2, '',           'Active',    '1000-01-01',                 'One Time', 30.00);           -- one time: never billed again
