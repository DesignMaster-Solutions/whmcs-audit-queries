-- Synthetic data. No query looks at today, so every date is fixed.
SET SESSION sql_mode = '';
CREATE TABLE tblinvoices (id INT, userid INT, date DATE, duedate DATE, status VARCHAR(20), subtotal DECIMAL(16,2), tax DECIMAL(16,2), tax2 DECIMAL(16,2), credit DECIMAL(16,2), total DECIMAL(16,2), taxrate DECIMAL(10,3), taxrate2 DECIMAL(10,3));
CREATE TABLE tblinvoiceitems (id INT AUTO_INCREMENT PRIMARY KEY, invoiceid INT, type VARCHAR(20), relid INT, amount DECIMAL(16,2), taxed INT, duedate DATE NULL);
CREATE TABLE tblhosting (id INT, userid INT, domain TEXT, amount DECIMAL(16,2), billingcycle TEXT, regdate DATE, nextduedate DATE, domainstatus VARCHAR(20));
CREATE TABLE tblhostingaddons (id INT, hostingid INT, userid INT, addonid INT, name TEXT, recurring DECIMAL(16,2), billingcycle TEXT, regdate DATE, nextduedate DATE, status VARCHAR(20));
CREATE TABLE tbladdons (id INT, name TEXT);
CREATE TABLE tbldomains (id INT, userid INT, domain TEXT, registrationperiod INT, recurringamount DECIMAL(16,2), nextduedate DATE, status VARCHAR(20));
CREATE TABLE tbltax (id INT, level INT, taxrate DECIMAL(10,3));
INSERT INTO tbltax VALUES (1, 1, 20), (2, 1, 20), (3, 2, 5);
INSERT INTO tblhosting VALUES
 (1, 11, 'raised.test', 15, 'Monthly', '2026-01-10', '2026-06-10', 'Active'),        -- 1: 10 on the invoice, 15 now
 (2, 12, 'lowered.test', 80, 'Annually', '2025-06-10', '2026-06-10', 'Suspended'),   -- 1: 100 on the invoice, 80 now
 (3, 13, 'promo.test', 70, 'Monthly', '2026-01-10', '2026-06-10', 'Active'),         -- no: 100 less a 30 promo line
 (4, 14, 'promoend.test', 100, 'Monthly', '2026-01-10', '2026-06-10', 'Active'),     -- 1: the promo was removed after the invoice
 (5, 15, 'first.test', 10, 'Monthly', '2026-06-10', '2026-06-10', 'Active'),         -- no: first invoice, with setup fee
 (6, 16, 'paid.test', 15, 'Monthly', '2026-01-10', '2026-06-10', 'Active'),          -- no: the invoice is paid
 (7, 17, 'older.test', 15, 'Monthly', '2026-01-10', '2026-07-10', 'Active'),         -- no: the invoice is for an earlier period
 (8, 18, 'closed.test', 15, 'Monthly', '2026-01-10', '2026-06-10', 'Terminated'),
 (9, 19, 'once.test', 15, 'One Time', '2026-01-10', '2026-06-10', 'Active'),
 (10, 20, 'free.test', 15, 'Free Account', '2026-01-10', '2026-06-10', 'Active'),
 (11, 21, 'draft.test', 11, 'Monthly', '2026-01-10', '2026-06-10', 'Active'),        -- 1: draft
 (12, 22, 'pending.test', 12, 'Monthly', '2026-01-10', '2026-06-10', 'Active'),      -- 1: payment pending
 (13, 23, 'collect.test', 13, 'Monthly', '2026-01-10', '2026-06-10', 'Active'),      -- 1: collections
 (14, 24, 'cancelled.test', 14, 'Monthly', '2026-01-10', '2026-06-10', 'Active');    -- no: the invoice is cancelled
INSERT INTO tbladdons VALUES (1, 'Backup'), (2, 'Monitoring');
INSERT INTO tblhostingaddons VALUES
 (1, 1, 11, 1, '', 6, 'Monthly', '2026-01-10', '2026-06-10', 'Active'),              -- 2: name comes from the add-on
 (2, 2, 12, 0, 'Custom IP', 3, 'Annually', '2025-06-10', '2026-06-10', 'Suspended'), -- 2: custom add-on, cheaper now
 (3, 3, 13, 1, '', 5, 'Monthly', '2026-01-10', '2026-06-10', 'Active'),              -- no: same price
 (4, 4, 14, 1, '', 6, 'Monthly', '2026-06-10', '2026-06-10', 'Active'),              -- no: first invoice
 (5, 5, 15, 1, '', 6, 'Monthly', '2026-01-10', '2026-07-10', 'Active'),              -- no: earlier period
 (6, 6, 16, 1, '', 6, 'Monthly', '2026-01-10', '2026-06-10', 'Cancelled'),
 (7, 7, 17, 1, '', 6, 'One Time', '2026-01-10', '2026-06-10', 'Active'),
 (8, 8, 18, 1, '', 6, 'Free Account', '2026-01-10', '2026-06-10', 'Active'),
 (9, 9, 19, 1, '', 6, 'Free', '2026-01-10', '2026-06-10', 'Active'),
 (10, 6, 16, 1, '', 6, 'Monthly', '2026-01-10', '2026-06-10', 'Active'),             -- no: paid
 (11, 1, 21, 1, '', 7, 'Monthly', '2026-01-10', '2026-06-10', 'Active'),             -- 2: draft
 (12, 1, 22, 1, '', 8, 'Monthly', '2026-01-10', '2026-06-10', 'Active'),             -- 2: payment pending
 (13, 1, 23, 1, '', 9, 'Monthly', '2026-01-10', '2026-06-10', 'Active');             -- 2: collections
INSERT INTO tbldomains VALUES
 (1, 11, 'raised-domain.test', 1, 18, '2026-06-10', 'Active'),                       -- 3
 (2, 12, 'grace.test', 2, 20, '2026-06-10', 'Grace'),                                -- 3: cheaper now
 (3, 13, 'redemption.test', 1, 17, '2026-06-10', 'Redemption'),                      -- 3
 (4, 14, 'expired.test', 1, 16, '2026-06-10', 'Expired'),                            -- 3
 (5, 15, 'same.test', 1, 12, '2026-06-10', 'Active'),
 (6, 16, 'promodomain.test', 1, 10, '2026-06-10', 'Active'),                         -- no: 12 less a 2 promo line
 (7, 17, 'gone.test', 1, 18, '2026-06-10', 'Transferred Away'),
 (8, 18, 'earlier.test', 1, 18, '2027-06-10', 'Active'),                             -- no: earlier period
 (13, 20, 'promodomain2.test', 1, 15, '2026-06-10', 'Active'),                       -- 3: 12 less a 2 promo line, 15 now
 (9, 16, 'paiddomain.test', 1, 18, '2026-06-10', 'Active'),                          -- no: paid
 (10, 21, 'draftdomain.test', 1, 19, '2026-06-10', 'Active'),                        -- 3: draft
 (11, 22, 'pendingdomain.test', 1, 21, '2026-06-10', 'Active'),                      -- 3: payment pending
 (12, 23, 'collectdomain.test', 1, 22, '2026-06-10', 'Active');                      -- 3: collections
-- Lines first; the totals of invoices 1 to 24 are then summed from them, so queries 5 to 7 stay quiet on those.
INSERT INTO tblinvoiceitems (invoiceid, type, relid, amount, taxed, duedate) VALUES
 (1, 'Hosting', 1, 10, 0, '2026-06-10'), (1, 'Addon', 1, 5, 0, '2026-06-10'), (1, 'Domain', 1, 12, 0, '2026-06-10'), (1, '', 1, 1, 0, '2026-06-10'),
 (2, 'Hosting', 2, 100, 0, '2026-06-10'), (2, 'Addon', 2, 5, 0, '2026-06-10'), (2, 'Domain', 2, 24, 0, '2026-06-10'),
 (3, 'Hosting', 3, 100, 0, '2026-06-10'), (3, 'PromoHosting', 3, -30, 0, '2026-06-10'), (3, 'Addon', 3, 5, 0, '2026-06-10'), (3, 'Domain', 3, 12, 0, '2026-06-10'),
 (4, 'Hosting', 4, 100, 0, '2026-06-10'), (4, 'PromoHosting', 4, -30, 0, '2026-06-10'), (4, 'Addon', 4, 5, 0, '2026-06-10'), (4, 'Domain', 4, 12, 0, '2026-06-10'),
 (5, 'Hosting', 5, 35, 0, '2026-06-10'), (5, 'Addon', 5, 5, 0, '2026-06-10'), (5, 'Domain', 5, 12, 0, '2026-06-10'),
 (6, 'Hosting', 6, 10, 0, '2026-06-10'), (6, 'Addon', 10, 5, 0, '2026-06-10'), (6, 'Domain', 9, 12, 0, '2026-06-10'),
 (7, 'Hosting', 7, 10, 0, '2026-06-10'), (7, 'Addon', 7, 5, 0, '2026-06-10'), (7, 'Domain', 7, 12, 0, '2026-06-10'),
 (8, 'Hosting', 8, 10, 0, '2026-06-10'), (8, 'Addon', 8, 5, 0, '2026-06-10'), (8, 'Domain', 8, 12, 0, '2026-06-10'),
 (9, 'Hosting', 9, 10, 0, '2026-06-10'), (9, 'Addon', 9, 5, 0, '2026-06-10'), (9, 'Domain', 6, 12, 0, '2026-06-10'), (9, 'PromoDomain', 6, -2, 0, '2026-06-10'),
 (10, 'Domain', 13, 12, 0, '2026-06-10'), (10, 'PromoDomain', 13, -2, 0, '2026-06-10'), (10, 'Hosting', 10, 10, 0, '2026-06-10'), (10, 'Addon', 6, 5, 0, '2026-06-10'),
 (21, 'Hosting', 11, 10, 0, '2026-06-10'), (21, 'Addon', 11, 5, 0, '2026-06-10'), (21, 'Domain', 10, 12, 0, '2026-06-10'),
 (22, 'Hosting', 12, 10, 0, '2026-06-10'), (22, 'Addon', 12, 5, 0, '2026-06-10'), (22, 'Domain', 11, 12, 0, '2026-06-10'),
 (23, 'Hosting', 13, 10, 0, '2026-06-10'), (23, 'Addon', 13, 5, 0, '2026-06-10'), (23, 'Domain', 12, 12, 0, '2026-06-10'),
 (24, 'Hosting', 14, 10, 0, '2026-06-10');
INSERT INTO tblinvoices SELECT invoiceid, 10 + invoiceid, '2026-06-01', '2026-06-10', 'Unpaid', SUM(amount), 0, 0, 0, SUM(amount), 0, 0 FROM tblinvoiceitems GROUP BY invoiceid;
UPDATE tblinvoices SET status = CASE id WHEN 6 THEN 'Paid' WHEN 21 THEN 'Draft' WHEN 22 THEN 'Payment Pending' WHEN 23 THEN 'Collections' WHEN 24 THEN 'Cancelled' ELSE status END;
-- id, client, date, due, status, subtotal, tax, tax2, credit, total, rate, rate 2
INSERT INTO tblinvoices VALUES
 (41, 51, '2026-01-02', '2026-01-09', 'Unpaid', 100, 17.5, 0, 0, 117.5, 17.5, 0),          -- 4: the rule says 20 now
 (42, 52, '2026-01-02', '2026-01-08', 'Draft', 100, 20, 7, 0, 127, 20, 7),                 -- 4: the second rate is old
 (43, 53, '2026-01-02', '2026-01-09', 'Unpaid', 100, 20, 5, 0, 125, 20, 5),                -- no: both rates exist
 (44, 54, '2026-01-02', '2026-01-09', 'Paid', 100, 17.5, 0, 0, 117.5, 17.5, 0),            -- no: paid at the rate of that day
 (45, 55, '2026-01-02', '2026-01-10', 'Payment Pending', 100, 5, 0, 0, 105, 5, 0),         -- 4: 5 is a level 2 rate
 (46, 56, '2026-01-02', '2026-01-11', 'Collections', 100, 20, 20, 0, 140, 20, 20),         -- 4: 20 is a level 1 rate
 (61, 71, '2026-02-01', '2026-02-10', 'Unpaid', 50, 0, 0, 0, 50, 0, 0),                    -- 5: a line was changed, the subtotal was not
 (62, 72, '2026-02-01', '2026-02-10', 'Paid', 30, 0, 0, 0, 30, 0, 0),                      -- 5: no lines
 (63, 73, '2026-02-01', '2026-02-10', 'Paid', 100, 20, 0, 0, 120, 20, 0),                  -- no: tax inside the price, the lines add up to 120
 (64, 74, '2026-02-01', '2026-02-10', 'Draft', 50, 0, 0, 0, 50, 0, 0),
 (65, 75, '2026-02-01', '2026-02-10', 'Cancelled', 50, 0, 0, 0, 50, 0, 0),
 (66, 76, '2026-02-01', '2026-02-10', 'Paid', 30.02, 0, 0, 0, 30.02, 0, 0),                -- no: a cent per line, two lines
 (67, 77, '2026-02-01', '2026-02-10', 'Paid', 30.03, 0, 0, 0, 30.03, 0, 0),                -- 5: three cents over two lines
 (68, 78, '2026-02-01', '2026-02-10', 'Refunded', 100, 20, 5, 0, 125, 20, 5),              -- no: two taxes inside the price
 (69, 79, '2026-02-01', '2026-02-10', 'Paid', 0, 0, 0, 0, 0, 0, 0),                        -- no: blank and worth nothing
 (70, 80, '2026-02-01', '2026-02-10', 'Paid', 100, 20, 0, 0, 120, 20, 0),                  -- 5: 120.03 on two lines
 (71, 81, '2026-02-01', '2026-02-10', 'Paid', 100, 20, 0, 0, 120, 20, 0),                  -- no: tax on top, a cent per line
 (72, 82, '2026-02-01', '2026-02-10', 'Paid', 100, 20, 0, 0, 120, 20, 0),                  -- no: tax inside, a cent per line
 (73, 83, '2026-02-01', '2026-02-10', 'Paid', 100, 10, 5, 0, 115, 20, 5),                  -- 5: half of it has no line, two taxes
 (81, 91, '2026-03-01', '2026-03-10', 'Paid', 100, 0, 0, 25, 75, 0, 0),                    -- no: credit
 (82, 92, '2026-03-01', '2026-03-10', 'Unpaid', 100, 0, 0, 25, 100, 0, 0),                 -- 6: the credit was not taken off
 (83, 93, '2026-03-01', '2026-03-10', 'Paid', 100, 20, 0, 0, 100, 20, 0),                  -- 6: tax not in the total
 (84, 94, '2026-03-01', '2026-03-10', 'Paid', 100, 20, 5, 0, 120, 20, 5),                  -- 6: second tax not in the total
 (85, 95, '2026-03-01', '2026-03-10', 'Draft', 100, 0, 0, 0, 90, 0, 0),
 (86, 96, '2026-03-01', '2026-03-10', 'Cancelled', 100, 0, 0, 0, 90, 0, 0),
 (101, 111, '2026-04-01', '2026-04-10', 'Unpaid', 150, 30, 0, 0, 180, 20, 0),              -- 7: 50 of the 150 is not taxed
 (102, 112, '2026-04-01', '2026-04-10', 'Paid', 150, 20, 0, 0, 170, 20, 0),                -- no: only the taxed line
 (103, 113, '2026-04-01', '2026-04-10', 'Paid', 100, 0, 0, 0, 100, 20, 0),                 -- 7: a rate and no tax
 (104, 114, '2026-04-01', '2026-04-10', 'Paid', 100, 20, 0, 0, 120, 0, 0),                 -- 7: tax and no rate
 (105, 115, '2026-04-01', '2026-04-10', 'Paid', 100, 9, 0, 0, 109, 20, 0),                 -- 7: tax and no lines marked as taxed
 (106, 116, '2026-04-01', '2026-04-10', 'Draft', 100, 9, 0, 0, 109, 20, 0),
 (107, 117, '2026-04-01', '2026-04-10', 'Cancelled', 100, 9, 0, 0, 109, 20, 0),
 (108, 118, '2026-04-01', '2026-04-10', 'Paid', 100, 9, 5, 0, 114, 20, 5),                 -- no: second tax, left out
 (109, 119, '2026-04-01', '2026-04-10', 'Paid', 100, 20.02, 0, 0, 120.02, 20, 0),          -- no: a cent per line, two lines
 (110, 120, '2026-04-01', '2026-04-10', 'Paid', 100, 20.03, 0, 0, 120.03, 20, 0),          -- 7: three cents over two lines
 (111, 121, '2026-04-01', '2026-04-10', 'Paid', 100, 9, 0, 0, 109, 20, 5),                 -- no: second rate, left out
 (112, 122, '2026-04-01', '2026-04-10', 'Paid', 100, 9, 5, 0, 114, 20, 0),                 -- no: second tax, left out
 (113, 123, '2026-04-01', '2026-04-10', 'Paid', 99.98, 20.02, 0, 0, 120, 20, 0),           -- no: tax inside, a cent per line
 (114, 124, '2026-04-01', '2026-04-10', 'Paid', 99.97, 20.03, 0, 0, 120, 20, 0),           -- 7: tax inside, three cents over two lines
 (115, 125, '2026-04-01', '2026-04-10', 'Paid', 30, 6, 0, 0, 36, 20, 0);                   -- 5 and 7: tax and no lines
INSERT INTO tblinvoiceitems (invoiceid, type, relid, amount, taxed, duedate) VALUES
 (41, '', 0, 100, 1, NULL), (42, '', 0, 100, 1, NULL), (43, '', 0, 100, 1, NULL), (44, '', 0, 100, 1, NULL), (45, '', 0, 100, 1, NULL), (46, '', 0, 100, 1, NULL),
 (61, '', 0, 40, 0, NULL), (63, '', 0, 120, 1, NULL), (64, '', 0, 40, 0, NULL), (65, '', 0, 40, 0, NULL), (66, '', 0, 10, 0, NULL), (66, '', 0, 20, 0, NULL), (67, '', 0, 10, 0, NULL), (67, '', 0, 20, 0, NULL),
 (68, '', 0, 125, 1, NULL), (70, '', 0, 60, 1, NULL), (70, '', 0, 60.03, 1, NULL), (81, '', 0, 100, 0, NULL), (82, '', 0, 100, 0, NULL), (83, '', 0, 100, 1, NULL), (84, '', 0, 100, 1, NULL), (85, '', 0, 100, 0, NULL), (86, '', 0, 100, 0, NULL),
 (101, '', 0, 100, 1, NULL), (101, '', 0, 50, 0, NULL), (102, '', 0, 100, 1, NULL), (102, '', 0, 50, 0, NULL), (103, '', 0, 100, 1, NULL), (104, '', 0, 100, 1, NULL), (105, '', 0, 100, 0, NULL),
 (106, '', 0, 100, 1, NULL), (107, '', 0, 100, 1, NULL), (108, '', 0, 100, 1, NULL), (109, '', 0, 40, 1, NULL), (109, '', 0, 60, 1, NULL), (110, '', 0, 40, 1, NULL), (110, '', 0, 60, 1, NULL), (111, '', 0, 100, 1, NULL), (112, '', 0, 100, 1, NULL),
 (71, '', 0, 40.02, 1, NULL), (71, '', 0, 60, 1, NULL), (72, '', 0, 60.02, 1, NULL), (72, '', 0, 60, 1, NULL), (73, '', 0, 50, 1, NULL),
 (113, '', 0, 60, 1, NULL), (113, '', 0, 60, 1, NULL), (114, '', 0, 60, 1, NULL), (114, '', 0, 60, 1, NULL);
