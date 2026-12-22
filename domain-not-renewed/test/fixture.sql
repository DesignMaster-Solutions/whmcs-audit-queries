-- Synthetic data only: the few WHMCS columns these queries read. Dates are relative to today, like the queries.
CREATE TABLE tbldomains (id INT PRIMARY KEY, userid INT, domain VARCHAR(100), status VARCHAR(20), registrar VARCHAR(20),
  expirydate DATE, nextduedate DATE, recurringamount DECIMAL(10,2), donotrenew INT);
CREATE TABLE tblinvoices (id INT PRIMARY KEY, status VARCHAR(20), datepaid DATETIME);
CREATE TABLE tblinvoiceitems (id INT AUTO_INCREMENT PRIMARY KEY, invoiceid INT, type VARCHAR(30), relid INT, amount DECIMAL(10,2), duedate DATE);
CREATE TABLE tblactivitylog (id INT PRIMARY KEY, date DATETIME, description TEXT);

SET SESSION sql_mode = ''; -- WHMCS stores an unknown expiry date as 0000-00-00
INSERT INTO tbldomains VALUES
 -- Query 1. Unless said otherwise the due date moved a year ahead with the payment, so query 3 lists the live ones too.
 (1,  1, 'stuck.example',      'Active',     'enom', CURDATE() + INTERVAL 5 DAY,    CURDATE() + INTERVAL 370 DAY, 15.00, 0),  -- paid 5 days ago, failed twice: queries 1, 2 (latest error) and 3
 (2,  1, 'lost.example',       'Expired',    'enom', CURDATE() - INTERVAL 400 DAY,  CURDATE() - INTERVAL 35 DAY,  15.00, 0),  -- paid the day it expired, never renewed, lost: query 1
 (3,  1, 'noregistrar.example','Grace',      '',     CURDATE() - INTERVAL 10 DAY,   CURDATE() + INTERVAL 355 DAY, 15.00, 0),  -- paid, nobody to renew it: queries 1 and 3
 (4,  2, 'twice.example',      'Redemption', 'enom', CURDATE() - INTERVAL 36 DAY,   CURDATE() + INTERVAL 694 DAY, 15.00, 0),  -- two renewals paid, none done: queries 1 (count 2, first invoice) and 3
 (5,  2, 'renewed.example',    'Active',     'enom', CURDATE() + INTERVAL 368 DAY,  CURDATE() + INTERVAL 368 DAY, 15.00, 0),  -- paid 5 days ago, failed, then the sync moved the date: ignored
 (6,  2, 'today.example',      'Active',     'enom', CURDATE() + INTERVAL 3 DAY,    CURDATE() + INTERVAL 3 DAY,   15.00, 0),  -- paid today: ignored
 (7,  2, 'unpaid.example',     'Active',     'enom', CURDATE() + INTERVAL 3 DAY,    CURDATE() + INTERVAL 3 DAY,   15.00, 0),  -- not paid: ignored
 (8,  3, 'free.example',       'Active',     'enom', CURDATE() + INTERVAL 4 DAY,    CURDATE() + INTERVAL 4 DAY,   0.00,  0),  -- 0.00 line, renewal failed: query 2 only
 (9,  3, 'refunded.example',   'Expired',    'enom', CURDATE() - INTERVAL 20 DAY,   CURDATE() - INTERVAL 20 DAY,  15.00, 0),  -- refunded: ignored
 (10, 3, 'gone.example',       'Transferred Away', 'enom', CURDATE() - INTERVAL 20 DAY, CURDATE() + INTERVAL 345 DAY, 15.00, 0), -- paid, moved away: ignored
 (11, 3, 'nodate.example',     'Active',     'enom', '0000-00-00',                  CURDATE() + INTERVAL 200 DAY, 15.00, 0),  -- expiry date never filled in, paid, failed: ignored
 (12, 3, 'registration.example','Active',    'enom', CURDATE() + INTERVAL 200 DAY,  CURDATE() + INTERVAL 200 DAY, 15.00, 0),  -- only the registration is paid: ignored
 (13, 4, 'left.example',       'Expired',    'enom', CURDATE() - INTERVAL 50 DAY,   CURDATE() - INTERVAL 50 DAY,  15.00, 0),  -- last year's renewal paid and done, client left since: ignored
 (14, 4, 'early.example',      'Active',     'enom', CURDATE() + INTERVAL 250 DAY,  CURDATE() + INTERVAL 400 DAY, 15.00, 0),  -- invoiced and paid 200 days before it expires, not renewed: queries 1 and 3
 -- Query 2.
 (20, 4, 'byhand.example',     'Active',     'enom', CURDATE() + INTERVAL 20 DAY,   CURDATE() + INTERVAL 20 DAY,  15.00, 0),  -- unpaid, renewed by hand and failed: query 2
 (21, 4, 'oldfail.example',    'Active',     'enom', CURDATE() + INTERVAL 21 DAY,   CURDATE() + INTERVAL 21 DAY,  15.00, 0),  -- failed 90 days ago: ignored
 (22, 4, 'cancelled.example',  'Cancelled',  'enom', CURDATE() + INTERVAL 22 DAY,   CURDATE() + INTERVAL 22 DAY,  15.00, 0),  -- failed, cancelled since: ignored
 -- Query 3.
 (30, 5, 'movedbyhand.example','Active',     '',     CURDATE() + INTERVAL 30 DAY,   CURDATE() + INTERVAL 395 DAY, 15.00, 0),  -- due date a year late, nothing paid: query 3
 (31, 5, 'letgo.example',      'Active',     'enom', CURDATE() + INTERVAL 31 DAY,   CURDATE() + INTERVAL 396 DAY, 15.00, 1),  -- Do Not Renew: ignored
 (32, 5, 'close.example',      'Active',     'enom', CURDATE() + INTERVAL 32 DAY,   CURDATE() + INTERVAL 92 DAY,  15.00, 0);  -- exactly 60 days: ignored

INSERT INTO tblinvoices VALUES
 (101, 'Paid',     TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '10:00:00')),
 (102, 'Paid',     TIMESTAMP(CURDATE() - INTERVAL 400 DAY, '10:00:00')),
 (103, 'Paid',     TIMESTAMP(CURDATE() - INTERVAL 12 DAY, '10:00:00')),
 (104, 'Paid',     TIMESTAMP(CURDATE() - INTERVAL 40 DAY, '10:00:00')),
 (105, 'Paid',     TIMESTAMP(CURDATE(), '00:00:01')),
 (106, 'Unpaid',   TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '10:00:00')),   -- set back to Unpaid after a payment
 (107, 'Refunded', TIMESTAMP(CURDATE() - INTERVAL 20 DAY, '10:00:00')),
 (108, 'Paid',     TIMESTAMP(CURDATE() - INTERVAL 415 DAY, '10:00:00'));

INSERT INTO tblinvoiceitems (invoiceid, type, relid, amount, duedate) VALUES
 (101, 'Domain', 1, 15.00, CURDATE() + INTERVAL 5 DAY),
 (108, 'Domain', 1, 15.00, CURDATE() - INTERVAL 360 DAY),   -- the year before: paid and renewed, not counted
 (102, 'Domain', 2, 15.00, CURDATE() - INTERVAL 400 DAY),
 (103, 'Domain', 3, 15.00, CURDATE() - INTERVAL 10 DAY),
 (104, 'Domain', 4, 15.00, CURDATE() - INTERVAL 36 DAY),
 (103, 'Domain', 4, 15.00, CURDATE() + INTERVAL 329 DAY),
 (101, 'Domain', 5, 15.00, CURDATE() + INTERVAL 3 DAY),
 (105, 'Domain', 6, 15.00, CURDATE() + INTERVAL 3 DAY),
 (106, 'Domain', 7, 15.00, CURDATE() + INTERVAL 3 DAY),
 (101, 'Domain', 8, 0.00,  CURDATE() + INTERVAL 4 DAY),
 (107, 'Domain', 9, 15.00, CURDATE() - INTERVAL 20 DAY),
 (103, 'Domain', 10, 15.00, CURDATE() - INTERVAL 20 DAY),
 (103, 'Domain', 11, 15.00, CURDATE() - INTERVAL 10 DAY),
 (103, 'DomainRegister', 12, 15.00, CURDATE() - INTERVAL 12 DAY),
 (103, 'Hosting', 12, 15.00, CURDATE() - INTERVAL 12 DAY),  -- a service that shares the ID
 (108, 'Domain', 13, 15.00, CURDATE() - INTERVAL 415 DAY),
 (103, 'Domain', 14, 15.00, CURDATE() + INTERVAL 50 DAY);

INSERT INTO tblactivitylog VALUES
 (1,  TIMESTAMP(CURDATE() - INTERVAL 90 DAY, '10:00:00'), 'Domain Renewal Failed - Domain ID: 21 - Domain: oldfail.example - Error: Login failed'),
 (2,  TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '10:00:00'),  'Domain Renewal Failed - Domain ID: 1 - Domain: stuck.example - Error: Connection timed out'),
 (3,  TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '11:00:00'),  'Domain Renewal Failed - Domain ID: 1 - Domain: stuck.example - Error: Purchase price is greater than available balance'),
 (4,  TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '12:00:00'),  'Domain Renewal Failed - Domain ID: 5 - Domain: renewed.example - Error: Renewal order placed, waiting'),
 (5,  TIMESTAMP(CURDATE() - INTERVAL 4 DAY, '12:00:00'),  'Domain Renewal Failed - Domain ID: 8 - Domain: free.example - Error: Purchase price is greater than available balance'),
 (6,  TIMESTAMP(CURDATE() - INTERVAL 4 DAY, '12:00:00'),  'Domain Renewal Failed - Domain ID: 11 - Domain: nodate.example - Error: Login failed'),
 (7,  TIMESTAMP(CURDATE() - INTERVAL 3 DAY, '12:00:00'),  'Domain Renewal Failed - Domain ID: 20 - Domain: byhand.example - Error: Domain is locked'),
 (8,  TIMESTAMP(CURDATE() - INTERVAL 3 DAY, '12:00:00'),  'Domain Renewal Failed - Domain ID: 22 - Domain: cancelled.example - Error: Login failed'),
 (9,  TIMESTAMP(CURDATE() - INTERVAL 2 DAY, '12:00:00'),  'Domain Renewal Failed - Domain ID: 100 - Domain: other.example - Error: Not domain 1 or 10'),
 (10, TIMESTAMP(CURDATE() - INTERVAL 1 DAY, '12:00:00'),  'Domain Registration Failed - Domain ID: 1 - Domain: stuck.example - Error: Not a renewal');
