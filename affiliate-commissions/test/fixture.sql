-- Synthetic data only: the few WHMCS columns these queries read. Pending commissions are dated relative to today, like query 4.
CREATE TABLE tblconfiguration (setting VARCHAR(64), value TEXT);
CREATE TABLE tblclients (id INT PRIMARY KEY, phonenumber TEXT, ip TEXT);
CREATE TABLE tblproducts (id INT PRIMARY KEY, affiliatepaytype TEXT, affiliateonetime TINYINT);
CREATE TABLE tblhosting (id INT PRIMARY KEY, userid INT, packageid INT, domain VARCHAR(100), domainstatus VARCHAR(20));
CREATE TABLE tblinvoices (id INT PRIMARY KEY, status VARCHAR(20), total DECIMAL(16,2), datepaid DATETIME);
CREATE TABLE tblinvoiceitems (id INT AUTO_INCREMENT PRIMARY KEY, invoiceid INT, type VARCHAR(30), relid INT, amount DECIMAL(16,2));
CREATE TABLE tblaccounts (id INT AUTO_INCREMENT PRIMARY KEY, invoiceid INT, gateway VARCHAR(50), amountin DECIMAL(16,2), amountout DECIMAL(16,2));
CREATE TABLE tblaffiliates (id INT PRIMARY KEY, clientid INT, onetime INT, balance DECIMAL(16,2));
CREATE TABLE tblaffiliatesaccounts (id INT PRIMARY KEY, affiliateid INT, relid INT);
CREATE TABLE tblaffiliateshistory (id INT PRIMARY KEY, affiliateid INT, date DATE, affaccid INT, invoice_id INT, amount DECIMAL(16,2));
CREATE TABLE tblaffiliatespending (id INT PRIMARY KEY, affaccid INT, invoice_id INT, amount DECIMAL(16,2), clearingdate DATE);
CREATE TABLE tblaffiliateswithdrawals (id INT PRIMARY KEY, affiliateid INT, amount DECIMAL(16,2));

INSERT INTO tblconfiguration VALUES ('AffiliateBonusDeposit', '5.00'), ('AffiliatePayout', '7.00');
INSERT INTO tblclients VALUES
 (1, '+1.5085550101', '192.0.2.1'), (2, '+1.5085550102', '192.0.2.2'), (3, '', ''), (4, '123', '192.0.2.4'),   -- affiliates
 (5, '+1.5085550105', '192.0.2.5'), (6, '+1.5085550106', '192.0.2.6'),
 (10, '+1.5085550110', '192.0.2.10'),  -- a normal referred client
 (11, '(508) 555-0101', '192.0.2.11'), -- phone of affiliate 1 written another way: query 3
 (12, '+1.5085550112', '192.0.2.2'),   -- last login IP of affiliate 2: query 3
 (13, '', ''),                         -- blank phone and IP like affiliate 3: ignored
 (14, '123', '192.0.2.14');            -- phone too short to compare: ignored
INSERT INTO tblproducts VALUES (1, '', 0), (2, 'percentage', 0), (3, 'none', 0), (4, 'fixed', 1);
INSERT INTO tblaffiliates VALUES
 (1, 1, 0, 40), -- 45 earned, 5 withdrawn: ignored
 (2, 2, 0, 75), -- 25 earned: 50 unexplained, query 6
 (3, 3, 1, 15), -- 10 earned plus the bonus of 5: ignored
 (4, 4, 0, -4), -- withdrew before a reversal, sums match but below zero: query 6
 (5, 5, 0, 4),  -- 11 earned, 0 withdrawn, 7 missing: query 6
 (6, 6, 0, 3);  -- nothing earned, balance typed by hand: query 6
INSERT INTO tblhosting VALUES
 (1, 10, 1, 'good.example', 'Active'),        (2, 10, 1, 'refunded.example', 'Active'),
 (3, 10, 1, 'chargeback.example', 'Active'),  (4, 10, 1, 'reversed.example', 'Active'),
 (5, 10, 1, 'twice.example', 'Active'),       (6, 1, 1, 'own.example', 'Active'),
 (7, 11, 1, 'secondaccount.example', 'Active'), (8, 12, 1, 'sameip.example', 'Active'),
 (9, 13, 1, 'blank.example', 'Active'),       (10, 14, 1, 'shortphone.example', 'Active'),
 (11, 10, 1, 'suspended.example', 'Suspended'), (12, 10, 1, 'cronstopped.example', 'Active'),
 (13, 10, 2, 'missed.example', 'Active'),     (14, 10, 3, 'nocommission.example', 'Active'),
 (15, 10, 4, 'onetime.example', 'Active'),    (16, 10, 4, 'onetimemissed.example', 'Active'),
 (17, 10, 1, 'onetimeaffiliate.example', 'Active'), (18, 10, 1, 'freepromo.example', 'Active'),
 (19, 10, 1, 'closed.example', 'Cancelled'),  (20, 10, 1, 'manual.example', 'Active'),
 (21, 10, 1, 'awaiting.example', 'Active'),   (22, 10, 1, 'reopened.example', 'Active'),
 (23, 10, 1, 'secondmissed.example', 'Active');
INSERT INTO tblaffiliatesaccounts VALUES
 (101, 1, 1), (102, 1, 2), (103, 1, 3), (104, 4, 4), (105, 2, 5), (106, 1, 6), (107, 1, 7), (108, 2, 8), (109, 3, 9), (110, 4, 10),
 (111, 5, 11), (112, 5, 12), (113, 5, 13), (114, 5, 14), (115, 5, 15), (116, 5, 16), (117, 3, 17), (118, 5, 18), (119, 5, 19), (120, 5, 20),
 (121, 5, 21), (122, 5, 22), (124, 5, 23), (123, 5, 999);  -- its service was deleted
INSERT INTO tblinvoices VALUES
 (201, 'Paid',      50, '2026-05-01 10:00:00'), (202, 'Refunded', 50, '2026-05-02 10:00:00'), (203, 'Paid', 50, '2026-05-03 10:00:00'),
 (204, 'Refunded',  50, '2026-05-04 10:00:00'), (205, 'Paid',     50, '2026-05-05 10:00:00'), (206, 'Paid', 50, '2026-05-06 10:00:00'),
 (212, 'Paid',      50, '2026-05-12 10:00:00'), -- partly refunded: ignored
 (213, 'Paid',      50, '2026-04-13 10:00:00'), (313, 'Paid',     50, '2026-05-13 10:00:00'), -- service 13: April commissioned, May not: query 5
 (413, 'Unpaid',    50, NULL),                  -- service 13, not paid yet: not the latest paid one
 (214, 'Paid',      50, '2026-05-14 10:00:00'), (215, 'Paid',     50, '2026-04-15 10:00:00'), (315, 'Paid', 50, '2026-05-15 10:00:00'),
 (216, 'Paid',      50, '2026-05-16 10:00:00'), -- one time payout never made: query 5
 (217, 'Paid',      50, '2026-04-17 10:00:00'), (317, 'Paid',     50, '2026-05-17 10:00:00'),
 (218, 'Paid',       0, '2026-05-18 10:00:00'), (219, 'Paid',     50, '2026-05-19 10:00:00'),
 (220, 'Paid',      50, '2026-05-20 10:00:00'), (221, 'Paid',     50, '2026-05-21 10:00:00'),
 (222, 'Unpaid',    50, NULL),                  -- payment removed, open again, commission kept: query 1
 (223, 'Cancelled', 50, '2026-05-23 10:00:00'), -- commission of a referral that was unassigned: query 1
 (224, 'Paid',      50, '2026-05-24 10:00:00'), -- add-ons with the numbers of services 1 and 22: ignored
 (207, 'Paid',      50, '2026-04-07 10:00:00'), (225, 'Paid',     60, '2026-05-25 10:00:00'), -- service 23: April commissioned, May not: query 5
 (226, 'Paid',      10, '2026-05-26 10:00:00'); -- an add-on with the number of service 23: ignored
INSERT INTO tblinvoiceitems (invoiceid, type, relid, amount) VALUES
 (201, 'Hosting', 1, 50), (202, 'Hosting', 2, 50), (203, 'Hosting', 3, 50), (204, 'Hosting', 4, 50), (205, 'Hosting', 5, 50), (206, 'Hosting', 6, 50),
 (212, 'Hosting', 12, 50), (213, 'Hosting', 13, 50), (313, 'Hosting', 13, 60), (313, 'PromoHosting', 13, -10), (413, 'Hosting', 13, 50),
 (214, 'Hosting', 14, 50), (215, 'Hosting', 15, 50), (315, 'Hosting', 15, 50), (216, 'Hosting', 16, 50), (217, 'Hosting', 17, 50), (317, 'Hosting', 17, 50),
 (218, 'Hosting', 18, 50), (218, 'PromoHosting', 18, -50), (219, 'Hosting', 19, 50), (220, 'Hosting', 20, 50), (221, 'Hosting', 21, 50),
 (222, 'Hosting', 22, 50), (224, 'Addon', 1, 50), (224, 'Addon', 22, 50),
 (207, 'Hosting', 23, 50), (225, 'Hosting', 23, 50), (225, 'Addon', 23, 10), (226, 'Addon', 23, 10);
INSERT INTO tblaccounts (invoiceid, gateway, amountin, amountout) VALUES
 (201, 'stripe', 50, 0), (202, 'stripe', 50, 0), (202, 'stripe', 0, 50),
 (203, 'paypal', 50, 0), (203, 'paypal', 0, 50),  -- charged back, invoice still Paid: query 1
 (204, 'stripe', 50, 0), (204, 'stripe', 0, 50), (205, 'stripe', 50, 0),
 (212, 'stripe', 50, 0), (212, 'stripe', 0, 20),
 (213, 'stripe', 50, 0), (221, 'stripe', 0, 0), (213, '', 0, 50); -- a fee debited with no gateway is not a refund: ignored
INSERT INTO tblaffiliateshistory VALUES
 (1, 1, '2026-05-01', 101, 201, 10),  -- healthy
 (2, 1, '2026-05-02', 102, 202, 20),  -- refunded, commission kept: query 1
 (3, 1, '2026-05-03', 103, 203, 6),   -- query 1
 (4, 4, '2026-05-04', 104, 204, 5), (5, 4, '2026-05-06', 104, 204, -5), -- reversed: ignored
 (6, 2, '2026-05-05', 105, 205, 5), (7, 2, '2026-05-05', 105, 205, 5), (8, 2, '2026-05-06', 105, 205, 5), -- three on one invoice, one more pending: query 2
 (9, 1, '2026-05-07', 107, 0, 9),     -- second account of affiliate 1: query 3
 (10, 2, '2026-05-08', 108, 0, 10),   -- query 3
 (11, 3, '2026-04-17', 117, 217, 10), -- one time payout set on the affiliate, made in April: ignored in May
 (12, 5, '2026-06-12', 113, 213, 3), (23, 5, '2026-04-14', 113, 0, 1), -- April's, cleared 60 days later: May is still missing
 (24, 5, '2026-04-07', 124, 207, 2),
 (13, 5, '2026-04-15', 115, 215, 3),  -- one time payout set on the product
 (14, 5, '2026-05-25', 120, 0, 2),    -- Manual Payout after invoice 220, no invoice recorded: ignored
 (15, 4, '2026-05-10', 110, 220, 3), (16, 4, '2026-05-10', 110, 220, 3), (17, 4, '2026-05-11', 110, 220, -3), (18, 4, '2026-05-10', 110, 0, 3), (19, 4, '2026-05-10', 110, 0, 3); -- paid twice and one reversed; two with no invoice: ignored
INSERT INTO tblaffiliatespending VALUES
 (1, 105, 205, 5, CURDATE() + INTERVAL 9 DAY),  -- query 2
 (2, 111, 0, 7, CURDATE() + INTERVAL 5 DAY),    -- suspended: query 4
 (3, 112, 212, 8, CURDATE() - INTERVAL 2 DAY),  -- the cron should have cleared it: query 4
 (4, 121, 221, 8, CURDATE() - INTERVAL 1 DAY),  -- yesterday, today's cron still to come: ignored
 (5, 122, 222, 8, CURDATE() + INTERVAL 7 DAY),  -- query 1
 (6, 123, 0, 8, CURDATE() + INTERVAL 8 DAY),    -- service deleted: query 4
 (7, 999, 223, 1, CURDATE() + INTERVAL 6 DAY),  -- referral removed: queries 1, 2 and 4
 (8, 999, 223, 1, CURDATE() + INTERVAL 6 DAY),
 (9, 107, 0, 2, CURDATE() + INTERVAL 9 DAY);    -- adds to query 3
INSERT INTO tblaffiliateswithdrawals VALUES (1, 1, 2), (2, 1, 3), (3, 4, 13);
