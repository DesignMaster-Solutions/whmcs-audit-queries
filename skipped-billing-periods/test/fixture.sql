-- Synthetic data. Queries 1, 3, 4 and 5 do not look at today, so their dates are fixed. @d is the 10th of this month: adding months never lands on a shorter one.
SET SESSION sql_mode = '';
SET @d = CAST(DATE_FORMAT(CURDATE(), '%Y-%m-10') AS DATE);
CREATE TABLE tblproducts (id INT, proratabilling TINYINT);
INSERT INTO tblproducts VALUES (1, 0), (2, 1);
CREATE TABLE tblupgrades (type VARCHAR(20), relid INT, date DATE);
INSERT INTO tblupgrades VALUES ('package', 12, '2020-01-15'), ('package', 13, '2020-01-14'), ('configoptions', 13, '2020-03-01'), ('addon', 13, '2020-03-01'),
 ('addon', 6, '2020-01-15'), ('addon', 1, '2020-01-14'), ('package', 1, '2020-01-01'), ('configoptions', 2, '2020-04-01');
CREATE TABLE tblhosting (id INT, userid INT, packageid INT, domain TEXT, amount DECIMAL(16,2), billingcycle TEXT, regdate DATE, nextduedate DATE NULL, nextinvoicedate DATE, domainstatus VARCHAR(20));
INSERT INTO tblhosting VALUES
 (1, 11, 1, 'monthly.test', 10, 'Monthly', '2019-01-15', '2020-05-15', '2020-05-15', 'Active'),           -- 1: three months skipped
 (2, 12, 1, 'yearly.test', 100, 'Annually', '2020-03-01', '2022-03-01', '2022-03-01', 'Active'),          -- 1: paid by hand on a custom line
 (3, 13, 1, 'quarter.test', 30, 'Quarterly', '2019-01-10', '2020-07-03', '2020-07-03', 'Suspended'),      -- 1: a week short of two cycles still counts
 (4, 14, 1, '', 60, 'Semi-Annually', '2019-01-10', '2021-01-10', '2021-01-10', 'Active'),                 -- 1: no domain, so custom lines are not matched
 (5, 15, 9, 'twoyears.test', 200, 'Biennially', '2016-01-10', '2020-01-10', '2020-01-10', 'Active'),      -- 1: product deleted
 (6, 16, 1, 'threeyears.test', 300, 'Triennially', '2014-01-10', '2020-01-10', '2020-01-10', 'Active'),   -- 1
 (11, 21, 2, 'prorata2.test', 10, 'Monthly', '2020-01-14', '2020-03-15', '2020-03-15', 'Active'),         -- 1: prorated product, not its first invoice
 (13, 23, 1, 'oldupgrade.test', 10, 'Monthly', '2019-01-15', '2020-03-15', '2020-03-15', 'Active'),       -- 1: upgraded before the last payment
 (16, 26, 1, 'refunded.test', 10, 'Monthly', '2019-01-15', '2020-03-15', '2020-03-15', 'Active'),         -- 1: the skipped month was refunded
 -- 1: must not match
 (7, 17, 1, 'monthend.test', 10, 'Monthly', '2019-01-31', '2020-02-29', '2020-02-29', 'Active'),
 (8, 18, 1, 'eightdays.test', 30, 'Quarterly', '2019-01-10', '2020-07-02', '2020-07-02', 'Active'),       -- eight days short of two cycles
 (10, 20, 2, 'prorata.test', 10, 'Monthly', '2020-01-15', '2020-03-15', '2020-03-15', 'Active'),          -- prorated first invoice
 (12, 22, 1, 'upgraded.test', 10, 'Monthly', '2019-01-15', '2020-03-15', '2020-03-15', 'Active'),
 (14, 24, 1, 'closed.test', 10, 'Monthly', '2019-01-15', '2020-05-15', '2020-05-15', 'Cancelled'),
 (15, 25, 1, 'free.test', 0, 'Monthly', '2019-01-15', '2020-05-15', '2020-05-15', 'Active'),
 (17, 27, 1, 'nodate.test', 10, 'Monthly', '2019-01-15', '2020-05-15', '2020-05-15', 'Active'),           -- the paid line has no date
 (18, 28, 1, 'once.test', 10, 'One Time', '2019-01-15', '2020-05-15', '2020-05-15', 'Active'),
 -- query 2
 (31, 41, 1, 'gap.test', 40, 'Quarterly', '2019-01-10', @d + INTERVAL 3 MONTH, @d + INTERVAL 3 MONTH, 'Active'),      -- 2: price at the time of the hole, not today's
 (32, 42, 1, 'gappaid.test', 10, 'Monthly', '2019-01-10', @d - INTERVAL 2 MONTH, @d - INTERVAL 2 MONTH, 'Suspended'), -- 2: two months, paid by hand
 (33, 43, 1, '', 10, 'Monthly', '2019-01-10', CURDATE() - INTERVAL 2 YEAR + INTERVAL 1 MONTH, CURDATE() - INTERVAL 2 YEAR + INTERVAL 1 MONTH, 'Active'),                -- 2: billed again two years ago today, no domain
 (34, 44, 1, 'wasyearly.test', 10, 'Monthly', '2019-01-10', @d + INTERVAL 1 MONTH, @d + INTERVAL 1 MONTH, 'Active'),  -- no: yearly before, monthly now
 (35, 45, 1, 'double.test', 10, 'Monthly', '2019-01-10', @d, @d, 'Active'),     -- no: one invoice covered two months
 (36, 46, 1, 'longago.test', 10, 'Monthly', '2019-01-10', CURDATE() - INTERVAL 2 YEAR - INTERVAL 1 DAY + INTERVAL 1 MONTH, CURDATE() - INTERVAL 2 YEAR - INTERVAL 1 DAY + INTERVAL 1 MONTH, 'Active'),    -- no: billed again two years and a day ago
 (37, 47, 1, 'gapclosed.test', 10, 'Monthly', '2019-01-10', @d + INTERVAL 1 MONTH, @d + INTERVAL 1 MONTH, 'Terminated'),
 (38, 48, 1, 'wasfree.test', 10, 'Monthly', '2019-01-10', @d - INTERVAL 1 MONTH, @d - INTERVAL 1 MONTH, 'Active'),    -- no: the period before the hole cost nothing
 (39, 49, 1, 'nogap.test', 10, 'Monthly', '2019-01-10', @d - INTERVAL 1 MONTH, @d - INTERVAL 1 MONTH, 'Active'),      -- no: the month in the middle is unpaid, but invoiced
 (40, 140, 1, 'weekshort.test', 10, 'Monthly', '2010-01-10', @d - INTERVAL 2 MONTH - INTERVAL 7 DAY, @d - INTERVAL 2 MONTH - INTERVAL 7 DAY, 'Active'), -- 2: a week off on both sides of the hole, and 40% dearer than the period before
 (41, 141, 1, 'eightafter.test', 10, 'Monthly', '2010-01-10', @d - INTERVAL 2 MONTH - INTERVAL 8 DAY, @d - INTERVAL 2 MONTH - INTERVAL 8 DAY, 'Active'), -- no: billed again eight days early
 (42, 142, 1, 'eightbefore.test', 10, 'Monthly', '2010-01-10', @d - INTERVAL 2 MONTH, @d - INTERVAL 2 MONTH, 'Active'), -- no: the period before was eight days too far
 (43, 143, 1, 'sixgap.test', 10, 'Semi-Annually', '2010-01-10', @d, @d, 'Active'), -- 2
 (44, 144, 1, 'yeargap.test', 10, 'Annually', '2010-01-10', @d, @d, 'Active'), -- 2
 (45, 145, 1, 'twoygap.test', 10, 'Biennially', '2010-01-10', @d + INTERVAL 1 MONTH, @d + INTERVAL 1 MONTH, 'Active'), -- 2
 (46, 146, 1, 'threeygap.test', 10, 'Triennially', '2010-01-10', @d + INTERVAL 24 MONTH, @d + INTERVAL 24 MONTH, 'Active'), -- 2
 -- query 6
 (51, 61, 1, 'cancelledinv.test', 10, 'Monthly', CURDATE(), CURDATE(), CURDATE() + INTERVAL 1 MONTH, 'Active'),       -- 6: due today, its invoice was cancelled
 (52, 62, 1, 'deletedinv.test', 10, 'Monthly', CURDATE(), CURDATE() + INTERVAL 5 DAY, CURDATE() + INTERVAL 35 DAY, 'Active'), -- 6: invoice deleted
 (53, 63, 1, 'orphan.test', 10, 'Monthly', CURDATE(), CURDATE() + INTERVAL 6 DAY, CURDATE() + INTERVAL 36 DAY, 'Active'),     -- 6: invoice gone, its line still there
 (54, 64, 1, 'reissued.test', 10, 'Monthly', CURDATE(), CURDATE() + INTERVAL 5 DAY, CURDATE() + INTERVAL 35 DAY, 'Active'),   -- no: cancelled and issued again
 (55, 65, 1, 'notyet.test', 10, 'Monthly', CURDATE(), CURDATE() + INTERVAL 20 DAY, CURDATE() + INTERVAL 20 DAY, 'Active'),    -- no: not invoiced yet
 (56, 66, 1, 'yesterday.test', 10, 'Monthly', CURDATE(), CURDATE() - INTERVAL 1 DAY, CURDATE() + INTERVAL 29 DAY, 'Active'),  -- no: overdue, see unbilled-services
 (57, 67, 1, 'freenext.test', 0, 'Monthly', CURDATE(), CURDATE() + INTERVAL 5 DAY, CURDATE() + INTERVAL 35 DAY, 'Active'),
 (58, 68, 1, 'suspnext.test', 10, 'Monthly', CURDATE(), CURDATE() + INTERVAL 5 DAY, CURDATE() + INTERVAL 35 DAY, 'Suspended'),
 (59, 69, 1, 'freeacc.test', 10, 'Free Account', CURDATE(), CURDATE() + INTERVAL 5 DAY, CURDATE() + INTERVAL 35 DAY, 'Active'),
 (60, 70, 1, 'onetime.test', 10, 'One Time', CURDATE(), CURDATE() + INTERVAL 5 DAY, CURDATE() + INTERVAL 35 DAY, 'Active'),
 -- query 7
 (71, 81, 1, 'neverpaid.test', 10, 'Monthly', @d - INTERVAL 6 MONTH, CURDATE(), CURDATE(), 'Active'),                          -- 7: two old invoices never paid
 (72, 82, 1, 'noinvoice.test', 100, 'Annually', @d - INTERVAL 14 MONTH, CURDATE() + INTERVAL 9 DAY, CURDATE() + INTERVAL 9 DAY, 'Active'), -- 7: no invoice at all
 (73, 83, 1, 'quarternew.test', 30, 'Quarterly', @d - INTERVAL 4 MONTH, CURDATE() + INTERVAL 9 DAY, CURDATE() + INTERVAL 9 DAY, 'Active'), -- 7
 (74, 84, 1, 'halfyear.test', 60, 'Semi-Annually', @d - INTERVAL 6 MONTH - INTERVAL 10 DAY, CURDATE() + INTERVAL 9 DAY, CURDATE() + INTERVAL 9 DAY, 'Active'), -- 7
 (75, 85, 1, 'twoy.test', 200, 'Biennially', @d - INTERVAL 25 MONTH, CURDATE() + INTERVAL 9 DAY, CURDATE() + INTERVAL 9 DAY, 'Active'), -- 7
 (76, 86, 1, 'threey.test', 300, 'Triennially', @d - INTERVAL 37 MONTH, CURDATE() + INTERVAL 9 DAY, CURDATE() + INTERVAL 9 DAY, 'Active'), -- 7
 (77, 87, 1, 'firstcycle.test', 100, 'Annually', CURDATE() - INTERVAL 1 YEAR + INTERVAL 1 DAY, CURDATE() + INTERVAL 9 DAY, CURDATE() + INTERVAL 9 DAY, 'Active'), -- no: the first cycle ends tomorrow
 (84, 94, 1, 'firsttwo.test', 200, 'Biennially', CURDATE() - INTERVAL 2 YEAR + INTERVAL 1 DAY, CURDATE() + INTERVAL 9 DAY, CURDATE() + INTERVAL 9 DAY, 'Active'),
 (85, 95, 1, 'firstthree.test', 300, 'Triennially', CURDATE() - INTERVAL 3 YEAR + INTERVAL 1 DAY, CURDATE() + INTERVAL 9 DAY, CURDATE() + INTERVAL 9 DAY, 'Active'),
 (78, 88, 1, 'haspaid.test', 10, 'Monthly', @d - INTERVAL 6 MONTH, CURDATE() + INTERVAL 9 DAY, CURDATE() + INTERVAL 9 DAY, 'Active'),
 (79, 89, 1, 'late.test', 10, 'Monthly', @d - INTERVAL 6 MONTH, CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY, 'Active'),
 (80, 90, 1, 'freenever.test', 0, 'Monthly', @d - INTERVAL 6 MONTH, CURDATE() + INTERVAL 9 DAY, CURDATE() + INTERVAL 9 DAY, 'Active'),
 (81, 91, 1, 'suspnever.test', 10, 'Monthly', @d - INTERVAL 6 MONTH, CURDATE() + INTERVAL 9 DAY, CURDATE() + INTERVAL 9 DAY, 'Suspended'),
 (82, 92, 1, 'noregdate.test', 10, 'Monthly', '0000-00-00', CURDATE() + INTERVAL 9 DAY, CURDATE() + INTERVAL 9 DAY, 'Active'),
 (83, 93, 1, 'freeplan.test', 10, 'Free Account', @d - INTERVAL 6 MONTH, CURDATE() + INTERVAL 9 DAY, CURDATE() + INTERVAL 9 DAY, 'Active');
CREATE TABLE tbladdons (id INT, name TEXT);
INSERT INTO tbladdons VALUES (1, 'Daily backup');
CREATE TABLE tblhostingaddons (id INT, hostingid INT, addonid INT, userid INT, name TEXT, recurring DECIMAL(16,2), billingcycle TEXT, status VARCHAR(20), nextduedate DATE, nextinvoicedate DATE);
INSERT INTO tblhostingaddons VALUES
 (1, 1, 1, 11, '', 5, 'Monthly', 'Active', '2020-04-15', '2020-04-15'),                -- 3: two months skipped, one cancelled
 (2, 2, 0, 12, 'Custom work', 50, 'Annually', 'Suspended', '2022-02-22', '2022-02-22'), -- 3: a week short of two cycles, not in the catalog
 (3, 3, 1, 13, '', 15, 'Quarterly', 'Active', '2020-07-10', '2020-07-10'),             -- 3
 (4, 4, 1, 14, '', 25, 'Semi-Annually', 'Active', '2021-01-10', '2021-01-10'),         -- 3
 (5, 5, 1, 15, '', 80, 'Biennially', 'Active', '2020-01-10', '2020-01-10'),            -- 3
 (10, 6, 1, 16, '', 90, 'Triennially', 'Active', '2020-01-10', '2020-01-10'),          -- 3
 -- 3: must not match
 (6, 6, 1, 16, '', 5, 'Monthly', 'Active', '2020-04-15', '2020-04-15'),                -- upgraded
 (7, 6, 1, 16, '', 5, 'Monthly', 'Cancelled', '2020-04-15', '2020-04-15'),
 (8, 6, 1, 16, '', 0, 'Monthly', 'Active', '2020-04-15', '2020-04-15'),
 (9, 6, 1, 16, '', 5, 'Monthly', 'Active', '2020-04-15', '2020-04-15'),                -- the paid line has no date
 (11, 6, 1, 16, '', 5, 'Monthly', 'Active', '2020-03-07', '2020-03-07'),                -- eight days short of two cycles
 -- query 6
 (21, 55, 1, 65, '', 5, 'Monthly', 'Active', CURDATE() + INTERVAL 5 DAY, CURDATE() + INTERVAL 35 DAY),              -- 6: invoice deleted
 (22, 55, 0, 65, 'Extra IP', 3, 'Monthly', 'Active', CURDATE() + INTERVAL 7 DAY, CURDATE() + INTERVAL 7 DAY),       -- 6: cancelled, dates still equal
 (23, 55, 1, 65, '', 5, 'Monthly', 'Suspended', CURDATE() + INTERVAL 5 DAY, CURDATE() + INTERVAL 35 DAY),
 (24, 55, 1, 65, '', 5, 'Free', 'Active', CURDATE() + INTERVAL 5 DAY, CURDATE() + INTERVAL 35 DAY),
 (25, 55, 1, 65, '', 5, 'One Time', 'Active', CURDATE() + INTERVAL 5 DAY, CURDATE() + INTERVAL 35 DAY),
 (26, 55, 1, 65, '', 5, 'Free Account', 'Active', CURDATE() + INTERVAL 5 DAY, CURDATE() + INTERVAL 35 DAY),
 (27, 55, 1, 65, '', 5, 'Monthly', 'Active', CURDATE() + INTERVAL 5 DAY, CURDATE() + INTERVAL 35 DAY);              -- no: its invoice is open
CREATE TABLE tbldomains (id INT, userid INT, domain TEXT, recurringamount DECIMAL(16,2), registrationperiod INT, nextduedate DATE, nextinvoicedate DATE, status VARCHAR(20), donotrenew TINYINT);
INSERT INTO tbldomains VALUES
 (1, 11, 'five.test', 15, 1, '2022-06-01', '2022-06-01', 'Active', 0),        -- 4: five years skipped, one invoice cancelled
 (2, 12, 'registered.test', 20, 2, '2020-05-25', '2020-05-25', 'Active', 0),  -- 4: two-year renewals, a week short
 (3, 13, 'threepaid.test', 10, 1, '2020-06-01', '2020-06-01', 'Active', 0),   -- 4: three years paid at once, two more skipped
 (12, 22, 'pricier.test', 10, 1, '2018-06-01', '2018-06-01', 'Active', 0),     -- 4: paid 10% more than today's price, still one year
 -- 4: must not match
 (4, 14, 'tenyears.test', 10, 1, '2026-06-01', '2026-06-01', 'Active', 0),    -- ten years paid at once
 (5, 15, 'cheaper.test', 20, 1, '2017-06-01', '2017-06-01', 'Active', 0),     -- first year on sale, nothing skipped
 (6, 16, 'expired.test', 10, 1, '2022-06-01', '2022-06-01', 'Expired', 0),
 (7, 17, 'freedom.test', 0, 1, '2022-06-01', '2022-06-01', 'Active', 0),
 (8, 18, 'noperiod.test', 10, 0, '2022-06-01', '2022-06-01', 'Active', 0),
 (9, 19, 'transferred.test', 10, 1, '2022-06-01', '2022-06-01', 'Active', 0), -- only the transfer was invoiced
 (10, 20, 'eightdays.test', 10, 1, '2018-05-24', '2018-05-24', 'Active', 0),
 (11, 21, 'nodate.test', 10, 1, '2022-06-01', '2022-06-01', 'Active', 0),
 -- query 6
 (21, 65, 'cancelleddom.test', 10, 1, CURDATE() + INTERVAL 8 DAY, CURDATE() + INTERVAL 373 DAY, 'Active', 0),   -- 6
 (22, 65, 'norenew.test', 10, 1, CURDATE() + INTERVAL 8 DAY, CURDATE() + INTERVAL 373 DAY, 'Active', 1),
 (23, 65, 'pending.test', 10, 1, CURDATE() + INTERVAL 8 DAY, CURDATE() + INTERVAL 373 DAY, 'Pending', 0),
 (24, 65, 'opened.test', 10, 1, CURDATE() + INTERVAL 8 DAY, CURDATE() + INTERVAL 373 DAY, 'Active', 0),         -- no: its invoice is open
 (25, 65, 'newdom.test', 10, 1, CURDATE() + INTERVAL 8 DAY, CURDATE() + INTERVAL 373 DAY, 'Active', 0),         -- no: registration invoice open
 (26, 65, 'moving.test', 10, 1, CURDATE() + INTERVAL 8 DAY, CURDATE() + INTERVAL 373 DAY, 'Active', 0);         -- no: transfer invoice open
-- One line per invoice line; the invoice takes its user, status and date from the first one.
CREATE TABLE seed (id INT AUTO_INCREMENT PRIMARY KEY, invoiceid INT, userid INT, status VARCHAR(20), type VARCHAR(30), relid INT, amount DECIMAL(16,2), duedate DATE, invoicedue DATE, description TEXT);
INSERT INTO seed (invoiceid, userid, status, type, relid, amount, duedate) VALUES
 (101, 11, 'Paid', 'Hosting', 1, 10, '2020-01-15'), (102, 11, 'Paid', 'Hosting', 1, 10, '2019-12-15'), (103, 11, 'Cancelled', 'Hosting', 1, 10, '2020-02-15'),
 (104, 11, 'Unpaid', 'Hosting', 1, 10, '2020-03-15'), (105, 11, 'Cancelled', 'Hosting', 1, 10, '2020-04-15'), (106, 11, 'Collections', 'Hosting', 1, 10, '2020-05-15'),
 (101, 11, 'Paid', 'Addon', 1, 5, '2020-01-15'), (107, 11, 'Cancelled', 'Addon', 1, 5, '2020-02-15'), (108, 11, 'Unpaid', 'Addon', 1, 5, '2020-04-15'),
 (110, 12, 'Paid', 'Hosting', 2, 100, '2020-03-01'), (110, 12, 'Paid', 'Hosting', 2, 1, '2020-03-01'), (110, 12, 'Paid', 'Addon', 2, 50, '2020-03-01'),
 (111, 13, 'Paid', 'Hosting', 3, 30, '2020-01-10'), (111, 13, 'Paid', 'Addon', 3, 15, '2020-01-10'),
 (112, 14, 'Paid', 'Hosting', 4, 60, '2020-01-10'), (112, 14, 'Paid', 'Addon', 4, 25, '2020-01-10'),
 (113, 15, 'Paid', 'Hosting', 5, 200, '2016-01-10'), (113, 15, 'Paid', 'Addon', 5, 80, '2016-01-10'),
 (114, 16, 'Paid', 'Hosting', 6, 300, '2014-01-10'), (114, 16, 'Paid', 'Addon', 10, 90, '2014-01-10'),
 (109, 11, 'Cancelled', 'Addon', 1, 5, '2020-03-15'), (115, 16, 'Paid', 'Addon', 11, 5, '2020-01-15'), (115, 16, 'Paid', 'Addon', 6, 5, '2020-01-15'), (115, 16, 'Paid', 'Addon', 7, 5, '2020-01-15'), (115, 16, 'Paid', 'Addon', 8, 5, '2020-01-15'), (115, 16, 'Paid', 'Addon', 9, 5, '0000-00-00'),
 (117, 17, 'Paid', 'Hosting', 7, 10, '2020-01-31'), (118, 18, 'Paid', 'Hosting', 8, 30, '2020-01-10'), (120, 20, 'Paid', 'Hosting', 10, 10, '2020-01-15'),
 (121, 21, 'Paid', 'Hosting', 11, 10, '2020-01-15'), (122, 22, 'Paid', 'Hosting', 12, 10, '2020-01-15'), (123, 23, 'Paid', 'Hosting', 13, 10, '2020-01-15'),
 (124, 24, 'Paid', 'Hosting', 14, 10, '2020-01-15'), (125, 25, 'Paid', 'Hosting', 15, 0, '2020-01-15'), (126, 26, 'Paid', 'Hosting', 16, 10, '2020-01-15'),
 (127, 26, 'Refunded', 'Hosting', 16, 10, '2020-02-15'), (128, 27, 'Paid', 'Hosting', 17, 10, '0000-00-00'), (129, 28, 'Paid', 'Hosting', 18, 10, '2020-01-15'),
 -- query 2
 (201, 41, 'Paid', 'Hosting', 31, 55, @d - INTERVAL 12 MONTH), (202, 41, 'Paid', 'Hosting', 31, 60, @d - INTERVAL 9 MONTH), (203, 41, 'Cancelled', 'Hosting', 31, 60, @d - INTERVAL 6 MONTH),
 (204, 41, 'Paid', 'Hosting', 31, 40, @d - INTERVAL 3 MONTH), (205, 41, 'Paid', 'Hosting', 31, 40, @d), (206, 41, 'Paid', 'Hosting', 31, 60, '0000-00-00'), (207, 41, 'Draft', 'Hosting', 31, 60, @d - INTERVAL 5 MONTH),
 (202, 41, 'Paid', 'Hosting', 31, 1, @d - INTERVAL 9 MONTH), (201, 41, 'Paid', 'Hosting', 31, 1, @d - INTERVAL 12 MONTH),
 (211, 42, 'Paid', 'Hosting', 32, 10, @d - INTERVAL 7 MONTH), (212, 42, 'Paid', 'Hosting', 32, 10, @d - INTERVAL 6 MONTH), (213, 42, 'Paid', 'Hosting', 32, 10, @d - INTERVAL 3 MONTH),
 (221, 43, 'Paid', 'Hosting', 33, 10, CURDATE() - INTERVAL 2 YEAR - INTERVAL 3 MONTH), (222, 43, 'Paid', 'Hosting', 33, 10, CURDATE() - INTERVAL 2 YEAR - INTERVAL 2 MONTH), (223, 43, 'Paid', 'Hosting', 33, 10, CURDATE() - INTERVAL 2 YEAR),
 (231, 44, 'Paid', 'Hosting', 34, 10, @d - INTERVAL 25 MONTH), (232, 44, 'Paid', 'Hosting', 34, 10, @d - INTERVAL 13 MONTH), (233, 44, 'Paid', 'Hosting', 34, 10, @d - INTERVAL 1 MONTH), (234, 44, 'Paid', 'Hosting', 34, 10, @d),
 (241, 45, 'Paid', 'Hosting', 35, 10, @d - INTERVAL 5 MONTH), (242, 45, 'Paid', 'Hosting', 35, 15, @d - INTERVAL 4 MONTH), (243, 45, 'Paid', 'Hosting', 35, 10, @d - INTERVAL 2 MONTH), (244, 45, 'Paid', 'Hosting', 35, 10, @d - INTERVAL 1 MONTH),
 (251, 46, 'Paid', 'Hosting', 36, 10, CURDATE() - INTERVAL 2 YEAR - INTERVAL 1 DAY - INTERVAL 3 MONTH), (252, 46, 'Paid', 'Hosting', 36, 10, CURDATE() - INTERVAL 2 YEAR - INTERVAL 1 DAY - INTERVAL 2 MONTH), (253, 46, 'Paid', 'Hosting', 36, 10, CURDATE() - INTERVAL 2 YEAR - INTERVAL 1 DAY),
 (261, 47, 'Paid', 'Hosting', 37, 10, @d - INTERVAL 5 MONTH), (262, 47, 'Paid', 'Hosting', 37, 10, @d - INTERVAL 4 MONTH), (263, 47, 'Paid', 'Hosting', 37, 10, @d - INTERVAL 2 MONTH),
 (271, 48, 'Paid', 'Hosting', 38, 10, @d - INTERVAL 5 MONTH), (272, 48, 'Paid', 'Hosting', 38, 0, @d - INTERVAL 4 MONTH), (273, 48, 'Paid', 'Hosting', 38, 10, @d - INTERVAL 2 MONTH),
 (281, 49, 'Paid', 'Hosting', 39, 10, @d - INTERVAL 5 MONTH), (282, 49, 'Paid', 'Hosting', 39, 10, @d - INTERVAL 4 MONTH), (283, 49, 'Unpaid', 'Hosting', 39, 10, @d - INTERVAL 3 MONTH), (284, 49, 'Paid', 'Hosting', 39, 10, @d - INTERVAL 2 MONTH),
 (400, 140, 'Paid', 'Hosting', 40, 10, @d - INTERVAL 6 MONTH - INTERVAL 7 DAY), (401, 140, 'Paid', 'Hosting', 40, 14, @d - INTERVAL 5 MONTH), (402, 140, 'Paid', 'Hosting', 40, 10, @d - INTERVAL 3 MONTH - INTERVAL 7 DAY),
 (410, 141, 'Paid', 'Hosting', 41, 10, @d - INTERVAL 6 MONTH), (411, 141, 'Paid', 'Hosting', 41, 10, @d - INTERVAL 5 MONTH), (412, 141, 'Paid', 'Hosting', 41, 10, @d - INTERVAL 3 MONTH - INTERVAL 8 DAY),
 (420, 142, 'Paid', 'Hosting', 42, 10, @d - INTERVAL 6 MONTH - INTERVAL 8 DAY), (421, 142, 'Paid', 'Hosting', 42, 10, @d - INTERVAL 5 MONTH), (422, 142, 'Paid', 'Hosting', 42, 10, @d - INTERVAL 3 MONTH),
 (430, 143, 'Paid', 'Hosting', 43, 10, @d - INTERVAL 24 MONTH), (431, 143, 'Paid', 'Hosting', 43, 10, @d - INTERVAL 18 MONTH), (432, 143, 'Paid', 'Hosting', 43, 10, @d - INTERVAL 6 MONTH),
 (440, 144, 'Paid', 'Hosting', 44, 10, @d - INTERVAL 48 MONTH), (441, 144, 'Paid', 'Hosting', 44, 10, @d - INTERVAL 36 MONTH), (442, 144, 'Paid', 'Hosting', 44, 10, @d - INTERVAL 12 MONTH),
 (450, 145, 'Paid', 'Hosting', 45, 10, @d - INTERVAL 95 MONTH), (451, 145, 'Paid', 'Hosting', 45, 10, @d - INTERVAL 71 MONTH), (452, 145, 'Paid', 'Hosting', 45, 10, @d - INTERVAL 23 MONTH),
 (460, 146, 'Paid', 'Hosting', 46, 10, @d - INTERVAL 120 MONTH), (461, 146, 'Paid', 'Hosting', 46, 10, @d - INTERVAL 84 MONTH), (462, 146, 'Paid', 'Hosting', 46, 10, @d - INTERVAL 12 MONTH),
 (212, 42, 'Paid', 'Addon', 32, 5, @d - INTERVAL 5 MONTH), (212, 42, 'Paid', 'Addon', 32, 5, @d - INTERVAL 4 MONTH),
 -- query 4
 (301, 11, 'Paid', 'Domain', 1, 15, '2016-06-01'), (302, 11, 'Paid', 'DomainRegister', 1, 15, '2015-06-01'), (303, 11, 'Cancelled', 'Domain', 1, 15, '2017-06-01'), (304, 11, 'Unpaid', 'Domain', 1, 15, '2022-06-01'),
 (305, 11, 'Cancelled', 'Domain', 1, 15, '2018-06-01'), (396, 22, 'Paid', 'Domain', 12, 11, '2016-06-01'),
 (311, 12, 'Paid', 'DomainRegister', 2, 20, '2016-06-01'), (312, 12, 'Refunded', 'DomainRegister', 2, 20, '2018-06-01'),
 (321, 13, 'Paid', 'Domain', 3, 30, '2015-06-01'), (322, 13, 'Paid', 'DomainRegister', 3, 10, '2014-06-01'), (321, 13, 'Paid', 'Domain', 3, 1, '2015-06-01'),
 (331, 14, 'Paid', 'Domain', 4, 100, '2016-06-01'), (341, 15, 'Paid', 'DomainRegister', 5, 1, '2016-06-01'), (351, 16, 'Paid', 'Domain', 6, 10, '2016-06-01'),
 (361, 17, 'Paid', 'Domain', 7, 10, '2016-06-01'), (371, 18, 'Paid', 'Domain', 8, 10, '2016-06-01'), (381, 19, 'Paid', 'DomainTransfer', 9, 10, '2016-06-01'),
 (391, 20, 'Paid', 'Domain', 10, 10, '2016-06-01'), (395, 21, 'Paid', 'Domain', 11, 10, '0000-00-00'),
 -- query 6
 (501, 61, 'Cancelled', 'Hosting', 51, 10, CURDATE()), (511, 61, 'Cancelled', 'Hosting', 51, 10, CURDATE()), (502, 62, 'Unpaid', 'Hosting', 52, 10, CURDATE() - INTERVAL 25 DAY), (503, 63, 'Deleted', 'Hosting', 53, 10, CURDATE() + INTERVAL 6 DAY),
 (504, 64, 'Cancelled', 'Hosting', 54, 10, CURDATE() + INTERVAL 5 DAY), (505, 64, 'Unpaid', 'Hosting', 54, 10, CURDATE() + INTERVAL 5 DAY),
 (506, 65, 'Cancelled', 'Addon', 22, 3, CURDATE() + INTERVAL 7 DAY), (507, 65, 'Unpaid', 'Addon', 27, 5, CURDATE() + INTERVAL 5 DAY),
 (508, 65, 'Cancelled', 'Domain', 21, 10, CURDATE() + INTERVAL 8 DAY), (509, 65, 'Unpaid', 'Domain', 24, 10, CURDATE() + INTERVAL 8 DAY),
 (510, 65, 'Unpaid', 'DomainRegister', 25, 10, CURDATE() + INTERVAL 8 DAY), (512, 65, 'Unpaid', 'DomainTransfer', 26, 10, CURDATE() + INTERVAL 8 DAY),
 (514, 65, 'Cancelled', 'Addon', 22, 3, CURDATE() + INTERVAL 7 DAY), (515, 65, 'Cancelled', 'Domain', 21, 10, CURDATE() + INTERVAL 8 DAY),
 (513, 65, 'Unpaid', 'Setup', 52, 10, CURDATE() + INTERVAL 5 DAY), (513, 65, 'Unpaid', 'Setup', 21, 10, CURDATE() + INTERVAL 5 DAY),
 -- query 7
 (701, 81, 'Unpaid', 'Hosting', 71, 10, @d - INTERVAL 6 MONTH), (702, 81, 'Cancelled', 'Hosting', 71, 10, @d - INTERVAL 5 MONTH), (703, 81, 'Unpaid', 'Hosting', 71, 10, @d - INTERVAL 4 MONTH),
 (704, 81, 'Paid', 'Setup', 71, 10, @d - INTERVAL 6 MONTH), (705, 88, 'Paid', 'Hosting', 78, 10, CURDATE() + INTERVAL 9 DAY - INTERVAL 1 MONTH), (706, 88, 'Unpaid', 'Hosting', 78, 10, CURDATE() + INTERVAL 9 DAY);
-- Lines typed by hand have no type, no item and no date of their own.
INSERT INTO seed (invoiceid, userid, status, type, relid, amount, invoicedue, description) VALUES
 (601, 12, 'Paid', '', 0, 100, '2020-03-02', 'Hosting yearly.test, second year'),
 (602, 12, 'Unpaid', '', 0, 100, '2021-03-01', 'Hosting yearly.test'), (603, 12, 'Paid', '', 0, 100, '2020-03-01', 'Setup yearly.test'),
 (604, 12, 'Paid', '', 0, 100, '2021-03-01', 'Hosting other.test'), (605, 99, 'Paid', '', 0, 100, '2021-03-01', 'Hosting yearly.test'),
 (606, 12, 'Paid', 'LateFee', 0, 100, '2021-03-01', 'Late fee yearly.test'), (607, 14, 'Paid', '', 0, 60, '2020-09-01', 'Hosting, six months'),
 (611, 42, 'Paid', '', 0, 10, @d - INTERVAL 5 MONTH, 'Hosting gappaid.test'), (612, 42, 'Unpaid', '', 0, 10, @d - INTERVAL 5 MONTH, 'Hosting gappaid.test'),
 (613, 42, 'Paid', '', 0, 10, @d - INTERVAL 6 MONTH, 'Setup gappaid.test'), (614, 42, 'Paid', '', 0, 10, @d - INTERVAL 3 MONTH, 'Hosting gappaid.test'),
 (615, 42, 'Paid', '', 0, 10, @d - INTERVAL 5 MONTH, 'Hosting other.test'), (616, 99, 'Paid', '', 0, 10, @d - INTERVAL 5 MONTH, 'Hosting gappaid.test'),
 (617, 42, 'Paid', 'LateFee', 0, 10, @d - INTERVAL 5 MONTH, 'Late fee gappaid.test'), (618, 43, 'Paid', '', 0, 10, CURDATE() - INTERVAL 2 YEAR - INTERVAL 1 MONTH, 'Hosting');
CREATE TABLE tblinvoiceitems AS SELECT id, invoiceid, type, relid, COALESCE(description, '') AS description, amount, duedate FROM seed;
CREATE TABLE tblinvoices AS SELECT invoiceid AS id, MIN(userid) AS userid, MIN(status) AS status, COALESCE(MIN(invoicedue), MIN(duedate)) AS duedate, SUM(amount) AS total
 FROM seed WHERE status <> 'Deleted' GROUP BY invoiceid;
DROP TABLE seed;
CREATE TABLE tblactivitylog (id INT AUTO_INCREMENT PRIMARY KEY, date DATETIME, description TEXT);
INSERT INTO tblactivitylog (date, description) VALUES
 ('2020-01-15 09:00:00', 'Invoice Marked Paid - Invoice ID: 101'), ('2020-01-17 18:41:00', 'Invoice Marked Paid - Invoice ID: 101'), -- 5: refunded and charged again
 ('2020-03-01 09:00:00', 'Invoice Marked Paid - Invoice ID: 110'), ('2020-03-01 09:00:00', 'Invoice Marked Paid - Invoice ID: 110'), ('2020-03-02 09:00:00', 'Invoice Marked Paid - Invoice ID: 110'), -- 5: three times, one payment
 ('2016-06-01 09:00:00', 'Invoice Marked Paid - Invoice ID: 301'), ('2016-06-01 10:00:00', 'Invoice Marked Paid - Invoice ID: 301'), -- 5: a domain
 ('2020-01-15 09:00:00', 'Invoice Marked Paid - Invoice ID: 115'), ('2020-01-15 10:00:00', 'Invoice Marked Paid - Invoice ID: 115'), -- 5: add-ons only
 ('2020-01-31 09:00:00', 'Invoice Marked Paid - Invoice ID: 117'), ('2020-02-03 09:00:00', 'Invoice Marked Paid - Invoice ID: 117'), -- 5: one service only
 -- must not match
 ('2020-01-10 09:00:00', 'Invoice Marked Paid - Invoice ID: 111'), ('2020-01-11 09:00:00', 'Added Invoice Payment - Invoice ID: 111'), -- once
 ('2015-06-01 09:00:00', 'Invoice Marked Paid - Invoice ID: 302'), ('2015-06-02 09:00:00', 'Invoice Marked Paid - Invoice ID: 302'), -- a registration does not renew anything
 ('2020-02-01 09:00:00', 'Invoice Marked Paid - Invoice ID: 9999'), ('2020-02-02 09:00:00', 'Invoice Marked Paid - Invoice ID: 9999'); -- invoice deleted
CREATE TABLE tblaccounts (invoiceid INT, amountin DECIMAL(16,2), amountout DECIMAL(16,2));
INSERT INTO tblaccounts VALUES (101, 15, 0), (101, 0, 15), (101, 15, 0), (110, 150, 0), (301, 15, 0), (301, 15, 0), (111, 45, 0);
