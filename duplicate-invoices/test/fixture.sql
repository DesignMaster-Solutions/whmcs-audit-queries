-- Synthetic data only: the few WHMCS columns these queries read, one broken and one healthy case each.
CREATE TABLE tblactivitylog (id INT AUTO_INCREMENT PRIMARY KEY, date DATETIME, description TEXT);
CREATE TABLE tblinvoices (id INT PRIMARY KEY, userid INT, date DATE, duedate DATE, total DECIMAL(10,2), status VARCHAR(20));
CREATE TABLE tblinvoiceitems (id INT AUTO_INCREMENT PRIMARY KEY, invoiceid INT, type VARCHAR(30), relid INT, duedate DATE);
CREATE TABLE tblhosting (id INT PRIMARY KEY, userid INT, nextduedate DATE, domainstatus VARCHAR(20));
CREATE TABLE tblhostingaddons (id INT PRIMARY KEY, userid INT, nextduedate DATE, status VARCHAR(20));
CREATE TABLE tbldomains (id INT PRIMARY KEY, domain VARCHAR(100), userid INT, nextduedate DATE, status VARCHAR(20));

-- Query 1 uses the last 90 days, so the dates are relative to today.
INSERT INTO tblactivitylog (date, description) VALUES
 (NOW() - INTERVAL 3 DAY, 'Cron Job: Starting Daily Automation Tasks'),     -- ran twice: reported
 (NOW() - INTERVAL 3 DAY, 'Cron Job: Starting Daily Automation Tasks'),
 (NOW() - INTERVAL 2 DAY, 'Cron Job: Starting Daily Automation Tasks'),     -- once: healthy
 (NOW() - INTERVAL 2 DAY, 'Cron Job: Completed Daily Automation Tasks'),
 (NOW() - INTERVAL 120 DAY, 'Cron Job: Starting Daily Automation Tasks'),   -- twice, but outside the window
 (NOW() - INTERVAL 120 DAY, 'Cron Job: Starting Daily Automation Tasks');

INSERT INTO tblinvoices VALUES
 (301, 1, '2026-11-20', '2026-11-27', 0.00, 'Unpaid'),     -- blank and open: query 2
 (302, 2, '2026-11-21', '2026-11-28', 10.00, 'Unpaid'),    -- has an item: healthy
 (303, 3, '2026-11-22', '2026-11-29', 0.00, 'Cancelled'),  -- blank but cancelled: healthy
 (401, 4, '2026-11-10', '2026-11-15', 10.00, 'Unpaid'),    -- service 10, due date moved
 (402, 5, '2026-11-10', '2026-11-15', 10.00, 'Unpaid'),    -- service 11, date matches: healthy
 (403, 6, '2026-11-10', '2026-11-15', 10.00, 'Unpaid'),    -- service 12 cancelled: ignored
 (404, 7, '2026-12-05', '2026-12-10', 5.00, 'Unpaid'),     -- addon 20, due date moved
 (405, 8, '2026-12-05', '2026-12-10', 5.00, 'Paid'),       -- addon 21, already paid: healthy
 (501, 9, '2026-04-20', '2026-05-01', 15.00, 'Unpaid'),    -- domain 30 renewed elsewhere
 (502, 9, '2026-04-20', '2026-05-01', 15.00, 'Unpaid');    -- domain 31, date matches: healthy

INSERT INTO tblinvoiceitems (invoiceid, type, relid, duedate) VALUES
 (302, 'Hosting', 99, '2026-11-28'),
 (401, 'Hosting', 10, '2026-11-15'), (402, 'Hosting', 11, '2026-11-15'), (403, 'Hosting', 12, '2026-11-15'),
 (404, 'Addon', 20, '2026-12-10'), (405, 'Addon', 21, '2026-12-10'),
 (501, 'DomainRenew', 30, '2026-05-01'), (502, 'DomainRenew', 31, '2026-05-01');

INSERT INTO tblhosting VALUES
 (10, 4, '2026-12-15', 'Active'), (11, 5, '2026-11-15', 'Active'), (12, 6, '2026-12-15', 'Cancelled'),
 (99, 2, '2026-11-28', 'Active');
INSERT INTO tblhostingaddons VALUES (20, 7, '2027-01-10', 'Active'), (21, 8, '2027-01-10', 'Active');
INSERT INTO tbldomains VALUES
 (30, 'renewed-elsewhere.example', 9, '2027-05-01', 'Active'),
 (31, 'healthy.example', 9, '2026-05-01', 'Active');
