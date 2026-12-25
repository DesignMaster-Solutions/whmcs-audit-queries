-- Synthetic data. @m is the first day of this month, so the 12 full months end the day before it.
SET SESSION sql_mode = '';
SET @m = CAST(DATE_FORMAT(CURDATE(), '%Y-%m-01') AS DATE);
CREATE TABLE tblcurrencies (id INT, code TEXT);
INSERT INTO tblcurrencies VALUES (1, 'USD'), (2, 'EUR'), (3, 'GBP');
CREATE TABLE tblclients (id INT, currency INT);
INSERT INTO tblclients VALUES (1, 1), (2, 1), (3, 1), (4, 1), (5, 1), (6, 1), (7, 1), (8, 1);
CREATE TABLE tblhosting (id INT, userid INT, domain TEXT, regdate DATE, amount DECIMAL(16,2), billingcycle TEXT, nextduedate DATE,
  termination_date DATE NULL, domainstatus VARCHAR(20));
INSERT INTO tblhosting VALUES
 (1, 1, 'quarterly.test', @m - INTERVAL 20 MONTH, 30, 'Quarterly', @m + INTERVAL 1 MONTH, '0000-00-00', 'Active'),       -- 10 a month; asked to cancel twice, 4
 (2, 1, 'semi.test', @m - INTERVAL 20 MONTH, 60, 'Semi-Annually', @m - INTERVAL 3 MONTH, '0000-00-00', 'Active'),       -- 10; overdue, still running
 (3, 2, 'yearly.test', @m - INTERVAL 20 MONTH, 132, 'Annually', @m + INTERVAL 1 MONTH, '0000-00-00', 'Active'),         -- 11; 4: 30 days late
 (4, 2, 'twoyears.test', @m - INTERVAL 20 MONTH, 240, 'Biennially', @m + INTERVAL 1 MONTH, '0000-00-00', 'Active'),     -- 10; 29 days late, not in 4
 (5, 3, 'threeyears.test', @m - INTERVAL 20 MONTH, 432, 'Triennially', @m + INTERVAL 1 MONTH, '0000-00-00', 'Active'),  -- 12; 4: two late invoices
 (6, 4, 'big.test', @m - INTERVAL 20 MONTH, 200, 'Monthly', @m + INTERVAL 1 MONTH, '0000-00-00', 'Active'),             -- over 10%, but USD has fewer than 20 clients
 (7, 5, 'suspended.test', @m - INTERVAL 20 MONTH, 50, 'Monthly', @m - INTERVAL 1 MONTH, '0000-00-00', 'Suspended'),     -- not in 1; still running in 2
 (8, 6, 'free.test', @m - INTERVAL 20 MONTH, 0, 'Free Account', '0000-00-00', '0000-00-00', 'Active'),
 (9, 6, 'once.test', @m - INTERVAL 20 MONTH, 90, 'One Time', '0000-00-00', '0000-00-00', 'Active'),
 (10, 6, 'zero.test', @m - INTERVAL 20 MONTH, 0, 'Monthly', @m + INTERVAL 1 MONTH, '0000-00-00', 'Active'),             -- asked to cancel, worth nothing
 (11, 6, 'pending.test', @m - INTERVAL 20 MONTH, 15, 'Monthly', @m - INTERVAL 20 MONTH, '0000-00-00', 'Pending'),
 (12, 6, 'fraud.test', @m - INTERVAL 20 MONTH, 15, 'Monthly', @m - INTERVAL 2 MONTH, '0000-00-00', 'Fraud'),
 (13, 6, 'completed.test', @m - INTERVAL 20 MONTH, 15, 'Monthly', @m - INTERVAL 2 MONTH, '0000-00-00', 'Completed'),
 -- closed
 (20, 7, 'oldest.test', @m - INTERVAL 30 MONTH, 5, 'Monthly', @m - INTERVAL 11 MONTH, @m - INTERVAL 12 MONTH, 'Terminated'),   -- first day of the oldest month
 (21, 7, 'yesterday.test', @m - INTERVAL 30 MONTH, 6, 'Monthly', @m + INTERVAL 1 MONTH, @m - INTERVAL 1 DAY, 'Cancelled'),     -- last day of the newest month
 (22, 7, 'thismonth.test', @m - INTERVAL 30 MONTH, 7, 'Monthly', @m + INTERVAL 1 MONTH, @m, 'Terminated'),                    -- lost, but this month is not over
 (23, 7, 'nodate.test', @m - INTERVAL 30 MONTH, 8, 'Monthly', @m - INTERVAL 3 MONTH + INTERVAL 14 DAY, '0000-00-00', 'Cancelled'), -- 3
 (24, 7, 'nulldate.test', @m - INTERVAL 30 MONTH, 24, 'Annually', @m - INTERVAL 5 MONTH, NULL, 'Terminated'),                  -- 3
 (25, 8, 'neverpaid.test', @m - INTERVAL 2 MONTH + INTERVAL 3 DAY, 99, 'Monthly', @m - INTERVAL 2 MONTH + INTERVAL 3 DAY, '0000-00-00', 'Cancelled'),
 (26, 8, 'neverpaid2.test', @m - INTERVAL 2 MONTH + INTERVAL 3 DAY, 99, 'Monthly', @m - INTERVAL 2 MONTH + INTERVAL 3 DAY, @m - INTERVAL 2 MONTH + INTERVAL 9 DAY, 'Terminated'),
 (27, 7, 'nodue.test', @m - INTERVAL 30 MONTH, 9, 'Monthly', '0000-00-00', @m - INTERVAL 4 MONTH + INTERVAL 9 DAY, 'Terminated'),
 (28, 7, 'nothing.test', @m - INTERVAL 30 MONTH, 11, 'Monthly', '0000-00-00', '0000-00-00', 'Cancelled'),                      -- 3: no date of any kind
 (29, 7, 'onemonth.test', @m - INTERVAL 6 MONTH + INTERVAL 1 DAY, 13, 'Monthly', @m - INTERVAL 5 MONTH + INTERVAL 1 DAY, @m - INTERVAL 6 MONTH + INTERVAL 20 DAY, 'Cancelled'), -- came and left in one month
 (33, 7, 'before.test', @m - INTERVAL 30 MONTH, 17, 'Monthly', @m - INTERVAL 12 MONTH, @m - INTERVAL 12 MONTH - INTERVAL 1 DAY, 'Terminated'),
 (34, 7, 'freeclosed.test', @m - INTERVAL 30 MONTH, 0, 'Monthly', @m - INTERVAL 3 MONTH, '0000-00-00', 'Cancelled'),
 (35, 7, 'onceclosed.test', @m - INTERVAL 30 MONTH, 90, 'One Time', @m - INTERVAL 3 MONTH, '0000-00-00', 'Terminated'),
 (40, 7, 'closed0.test', @m - INTERVAL 30 MONTH, 3, 'Quarterly', '0000-00-00', '0000-00-00', 'Cancelled'), -- 3
 (41, 7, 'closed1.test', @m - INTERVAL 30 MONTH, 12, 'Semi-Annually', '0000-00-00', '0000-00-00', 'Cancelled'), -- 3
 (42, 7, 'closed2.test', @m - INTERVAL 30 MONTH, 72, 'Biennially', '0000-00-00', '0000-00-00', 'Cancelled'), -- 3
 (43, 7, 'closed3.test', @m - INTERVAL 30 MONTH, 144, 'Triennially', '0000-00-00', '0000-00-00', 'Cancelled'), -- 3
 (36, 7, 'paidahead.test', @m - INTERVAL 30 MONTH, 14, 'Monthly', @m + INTERVAL 4 MONTH, '0000-00-00', 'Cancelled'),           -- 3; counts as running until it is due
 (38, 7, 'backwards.test', @m - INTERVAL 1 MONTH + INTERVAL 10 DAY, 21, 'Monthly', @m + INTERVAL 1 MONTH, @m - INTERVAL 1 MONTH + INTERVAL 5 DAY, 'Terminated'), -- ended before it began
 -- started inside the window
 (30, 8, 'firstday.test', @m - INTERVAL 3 MONTH, 18, 'Monthly', @m + INTERVAL 1 MONTH, '0000-00-00', 'Active'),                -- 4: bank debit still pending
 (31, 8, 'lastday.test', @m - INTERVAL 1 MONTH - INTERVAL 1 DAY, 19, 'Monthly', @m + INTERVAL 1 MONTH, '0000-00-00', 'Active'), -- 4
 (32, 8, 'new.test', @m, 20, 'Monthly', @m + INTERVAL 1 MONTH, '0000-00-00', 'Active');                                        -- in 1, not in 2 yet
-- 19 clients in EUR, one of them with most of the money; 20 clients in GBP. Client 301 has every cycle and exactly 10%, client 302 is one cent short, client 303 has 20%.
-- EUR client 202 has two items and client 220 one at 0.00, so EUR has 20 items and 20 clients but only 19 who pay.
CREATE TABLE n (n INT);
INSERT INTO n VALUES (1), (2), (3), (4), (5), (6), (7), (8), (9), (10), (11), (12), (13), (14), (15), (16), (17), (18), (19), (20);
INSERT INTO tblclients SELECT 200 + n, 2 FROM n;
INSERT INTO tblclients SELECT 300 + n, 3 FROM n;
INSERT INTO tblhosting SELECT 200 + n, 200 + n, CONCAT('eur', n, '.test'), '2020-01-15', IF(n = 1, 500, 10), 'Monthly', @m + INTERVAL 1 MONTH, '0000-00-00', 'Active' FROM n WHERE n <= 19;
INSERT INTO tblhosting SELECT 300 + n, 300 + n, CONCAT('gbp', n, '.test'), '2020-01-15', ELT(LEAST(n, 5), 10, 99.99, 200, 40.01, 35), 'Monthly', @m + INTERVAL 1 MONTH, '0000-00-00', 'Active' FROM n;
INSERT INTO tblhosting VALUES (390, 303, 'gbplost.test', '2020-01-15', 40, 'Monthly', @m, @m - INTERVAL 2 MONTH + INTERVAL 5 DAY, 'Cancelled');
INSERT INTO tblhosting VALUES
 (401, 301, 'gbp1.test', '2020-01-15', 30, 'Quarterly', @m + INTERVAL 1 MONTH, '0000-00-00', 'Active'),
 (402, 301, 'gbp1.test', '2020-01-15', 60, 'Semi-Annually', @m + INTERVAL 1 MONTH, '0000-00-00', 'Active'),
 (403, 301, 'gbp1.test', '2020-01-15', 120, 'Annually', @m + INTERVAL 1 MONTH, '0000-00-00', 'Active'),
 (404, 301, 'gbp1.test', '2020-01-15', 240, 'Biennially', @m + INTERVAL 1 MONTH, '0000-00-00', 'Active'),
 (405, 301, 'gbp1.test', '2020-01-15', 360, 'Triennially', @m + INTERVAL 1 MONTH, '0000-00-00', 'Active'),
 (392, 303, 'gbpzero.test', '2020-01-15', 0, 'Monthly', @m + INTERVAL 1 MONTH, '0000-00-00', 'Active'),
 (220, 220, 'eurzero.test', '2020-01-15', 0, 'Monthly', @m + INTERVAL 1 MONTH, '0000-00-00', 'Active'),
 (391, 301, 'gbppending.test', '2020-01-15', 77, 'Monthly', '2020-01-15', '0000-00-00', 'Pending');
DROP TABLE n;
CREATE TABLE tblhostingaddons (id INT, hostingid INT, recurring DECIMAL(16,2), billingcycle TEXT, status VARCHAR(20), regdate DATE, nextduedate DATE, termination_date DATE NULL);
INSERT INTO tblhostingaddons VALUES
 (1, 3, 12, 'Annually', 'Active', '2020-01-15', @m + INTERVAL 1 MONTH, '0000-00-00'),          -- 4: 45 days late. Service 1 asked to cancel, add-on 1 did not
 (2, 23, 4, 'Monthly', 'Active', '2020-01-15', @m + INTERVAL 1 MONTH, '0000-00-00'),           -- still billed on a cancelled service, so it counts
 (30, 301, 5, 'Monthly', 'Active', '2020-01-15', @m + INTERVAL 1 MONTH, '0000-00-00'),
 (31, 301, 15, 'Quarterly', 'Active', '2020-01-15', @m + INTERVAL 1 MONTH, '0000-00-00'),
 (32, 301, 30, 'Semi-Annually', 'Active', '2020-01-15', @m + INTERVAL 1 MONTH, '0000-00-00'),
 (33, 301, 60, 'Annually', 'Active', '2020-01-15', @m + INTERVAL 1 MONTH, '0000-00-00'),
 (34, 301, 120, 'Biennially', 'Active', '2020-01-15', @m + INTERVAL 1 MONTH, '0000-00-00'),
 (35, 301, 180, 'Triennially', 'Active', '2020-01-15', @m + INTERVAL 1 MONTH, '0000-00-00'),
 (37, 301, 33, 'Monthly', 'Cancelled', '2020-01-15', @m, @m),
 (14, 20, 12, 'Semi-Annually', 'Cancelled', '2020-01-15', '0000-00-00', '0000-00-00'), -- 3
 (15, 20, 36, 'Annually', 'Cancelled', '2020-01-15', '0000-00-00', '0000-00-00'), -- 3
 (16, 20, 96, 'Biennially', 'Cancelled', '2020-01-15', '0000-00-00', '0000-00-00'), -- 3
 (17, 20, 180, 'Triennially', 'Cancelled', '2020-01-15', '0000-00-00', '0000-00-00'), -- 3
 (4, 3, 0, 'Monthly', 'Active', '2020-01-15', @m + INTERVAL 1 MONTH, '0000-00-00'),
 (5, 3, 40, 'One Time', 'Active', '2020-01-15', @m + INTERVAL 1 MONTH, '0000-00-00'),
 (6, 3, 5, 'Monthly', 'Suspended', '2020-01-15', @m - INTERVAL 1 MONTH, '0000-00-00'),
 (7, 20, 6, 'Quarterly', 'Cancelled', '2020-01-15', @m - INTERVAL 8 MONTH, '0000-00-00'),      -- 3
 (8, 20, 7, 'Monthly', 'Terminated', '2020-01-15', @m - INTERVAL 9 MONTH, NULL),               -- 3
 (9, 20, 8, 'Monthly', 'Cancelled', '2020-01-15', '0000-00-00', '0000-00-00'),                 -- 3
 (10, 20, 9, 'Monthly', 'Cancelled', '2020-01-15', '2020-01-15', '0000-00-00'),                -- never paid
 (11, 20, 9, 'Monthly', 'Cancelled', '2020-01-15', @m - INTERVAL 9 MONTH, @m - INTERVAL 9 MONTH),
 (12, 20, 0, 'Monthly', 'Cancelled', '2020-01-15', @m - INTERVAL 9 MONTH, '0000-00-00'),
 (13, 20, 9, 'One Time', 'Cancelled', '2020-01-15', @m - INTERVAL 9 MONTH, '0000-00-00');
CREATE TABLE tbldomains (id INT, userid INT, domain TEXT, recurringamount DECIMAL(16,2), registrationperiod INT, status VARCHAR(20), donotrenew TINYINT);
INSERT INTO tbldomains VALUES
 (1, 1, 'two-year-domain.test', 36, 2, 'Active', 0),   -- 1.50; 4
 (2, 2, 'no-period.test', 12, 0, 'Active', 0),         -- 1.00
 (3, 2, 'letgo.test', 12, 1, 'Active', 1),             -- set not to renew
 (4, 2, 'expired.test', 12, 1, 'Expired', 0),
 (5, 2, 'freedomain.test', 0, 1, 'Active', 0),
 (6, 301, 'gbp-two-years.test', 216, 2, 'Active', 0), (7, 301, 'gbp-no-period.test', 12, 0, 'Active', 0),
 (10, 202, 'eur-domain.test', 12, 1, 'Active', 0),
 (8, 301, 'gbp-expired.test', 600, 1, 'Expired', 0), (9, 301, 'gbp-letgo.test', 600, 1, 'Active', 1);
CREATE TABLE tblcancelrequests (relid INT, date DATETIME);
INSERT INTO tblcancelrequests VALUES (1, '2026-01-10 10:00:00'), (1, '2026-03-20 23:30:00'), (10, '2026-03-20 10:00:00'), (20, '2025-01-01 10:00:00');
CREATE TABLE tblinvoices (id INT, status VARCHAR(20), duedate DATE, datepaid DATETIME);
INSERT INTO tblinvoices VALUES
 (1, 'Unpaid', CURDATE() - INTERVAL 30 DAY, '0000-00-00'), (2, 'Unpaid', CURDATE() - INTERVAL 29 DAY, '0000-00-00'),
 (3, 'Unpaid', CURDATE() - INTERVAL 60 DAY, '0000-00-00'), (4, 'Unpaid', CURDATE() - INTERVAL 90 DAY, '0000-00-00'),
 (5, 'Paid', CURDATE() - INTERVAL 90 DAY, '2025-02-03 09:00:00'), (6, 'Unpaid', '0000-00-00', '0000-00-00'),
 (7, 'Unpaid', CURDATE() - INTERVAL 45 DAY, '0000-00-00'), (8, 'Unpaid', CURDATE() - INTERVAL 31 DAY, '0000-00-00'),
 (9, 'Payment Pending', CURDATE() - INTERVAL 35 DAY, '0000-00-00'), (10, 'Overdue', CURDATE() - INTERVAL 36 DAY, '0000-00-00'),
 (11, 'Cancelled', CURDATE() - INTERVAL 90 DAY, '0000-00-00'), (12, 'Paid', '2025-03-01', '2025-03-04 18:00:00'),
 (20, 'Unpaid', CURDATE() - INTERVAL 40 DAY, '0000-00-00'), -- everything client 301 has
 (13, 'Refunded', '2025-04-01', '2025-04-04 18:00:00'), (14, 'Paid', '2025-05-01', '2025-05-06 18:00:00');
CREATE TABLE tblinvoiceitems (invoiceid INT, type VARCHAR(20), relid INT);
INSERT INTO tblinvoiceitems VALUES
 (1, 'Hosting', 3), (2, 'Hosting', 4), (3, 'Hosting', 5), (4, 'Hosting', 5), (5, 'Hosting', 6), (6, 'Hosting', 2), (11, 'Hosting', 2),
 (20, 'Hosting', 301), (20, 'Hosting', 401), (20, 'Hosting', 402), (20, 'Hosting', 403), (20, 'Hosting', 404), (20, 'Hosting', 405),
 (20, 'Addon', 30), (20, 'Addon', 31), (20, 'Addon', 32), (20, 'Addon', 33), (20, 'Addon', 34), (20, 'Addon', 35), (20, 'Domain', 6), (20, 'Domain', 7),
 (20, 'Addon', 6), (20, 'Domain', 3),                                            -- suspended add-on, domain set not to renew: not in 4
 (7, 'Addon', 1), (8, 'Domain', 1), (4, 'Domain', 4), (9, 'Hosting', 30), (10, 'Hosting', 31), (3, 'Upgrade', 6),
 (5, 'Hosting', 23), (12, 'Hosting', 23), (13, 'Hosting', 23), (14, 'Addon', 23), -- 3: last paid 2025-03-04
 (12, 'Addon', 7), (5, 'Addon', 7), (13, 'Addon', 7), (14, 'Hosting', 7);                                            -- 3: add-on 7, not service 7
