-- Synthetic data only: the few WHMCS columns these queries read.
SET SESSION sql_mode = ''; -- WHMCS stores an empty date as 0000-00-00, which strict mode refuses to insert
CREATE TABLE tblclients (id INT PRIMARY KEY, status VARCHAR(10));
CREATE TABLE tblbillableitems (id INT PRIMARY KEY, userid INT, description TEXT, hours DECIMAL(5,2), amount DECIMAL(16,2), recur INT, recurcycle TEXT, recurfor INT, invoiceaction INT, duedate DATE, invoicecount INT);
CREATE TABLE tblinvoices (id INT PRIMARY KEY, userid INT, date DATE, subtotal DECIMAL(16,2), total DECIMAL(16,2), status VARCHAR(20), notes TEXT);
CREATE TABLE tblinvoiceitems (id INT AUTO_INCREMENT PRIMARY KEY, invoiceid INT, type VARCHAR(30), relid INT, description TEXT);
CREATE TABLE tblhosting (id INT PRIMARY KEY, userid INT, domainstatus VARCHAR(20), billingcycle TEXT, amount DECIMAL(16,2), nextduedate DATE);
CREATE TABLE tblhostingaddons (id INT PRIMARY KEY, hostingid INT, status VARCHAR(20), billingcycle TEXT, recurring DECIMAL(16,2), nextduedate DATE);
CREATE TABLE tbldomains (id INT PRIMARY KEY, userid INT, status VARCHAR(20), donotrenew INT, recurringamount DECIMAL(16,2), nextduedate DATE);
CREATE TABLE tblquotes (id INT PRIMARY KEY, userid INT, subject TEXT, stage VARCHAR(10), subtotal DECIMAL(16,2), total DECIMAL(16,2), datecreated DATE, dateaccepted DATE);

INSERT INTO tblclients VALUES (1, 'Active'), (2, 'Active'), (3, 'Active'), (4, 'Active'), (5, 'Active'), (6, 'Active'), (7, 'Inactive'), (8, 'Closed'), (9, 'Active'), (10, 'Active'), (11, 'Active'), (12, 'Active');

INSERT INTO tblbillableitems VALUES
 -- Don't Invoice for Now
 (1, 1, 'Firewall setup', 2.00, 160.00, 0, '', 0, 0, '0000-00-00', 0),      -- query 1
 (2, 1, 'Site migration', 5.00, 400.00, 0, '', 0, 0, '0000-00-00', 0),      -- query 1, bigger so it comes first
 (3, 1, 'Courtesy check', 1.00, 0.00, 0, '', 0, 0, '0000-00-00', 0),        -- nothing to charge
 (4, 1, 'Invoiced by hand', 1.00, 80.00, 0, '', 0, 0, '0000-00-00', 1),     -- on invoice 101
 -- Next cron run, due date, recurring
 (10, 1, 'Logo resize', 1.00, 35.00, 0, '', 0, 1, '2020-01-01', 0),         -- query 2, listed last whatever its date
 (11, 1, 'Old cron item', 1.00, 35.00, 0, '', 0, 1, '2020-01-01', 1),       -- on invoice 101
 (12, 1, 'Audit report', 3.00, 240.00, 0, '', 0, 3, '2020-05-10', 0),       -- query 2
 (13, 1, 'Future report', 3.00, 240.00, 0, '', 0, 3, '2099-05-10', 0),      -- not due yet
 (14, 1, 'Report sent', 3.00, 240.00, 0, '', 0, 3, '2020-05-10', 1),        -- on invoice 101
 (15, 1, 'Monthly care', 0.00, 50.00, 1, 'Months', 0, 4, '2020-03-01', 7),  -- query 2: no limit, stopped after 7
 (16, 1, 'Plan of 12', 0.00, 50.00, 1, 'Months', 12, 4, '2020-04-01', 3),   -- query 2: 3 of 12
 (17, 1, 'Plan done', 0.00, 50.00, 1, 'Months', 3, 4, '2020-04-01', 3),     -- finished long ago
 (18, 1, 'Weekly care', 0.00, 50.00, 1, 'Weeks', 0, 4, '2099-04-01', 7),    -- on schedule
 (19, 1, 'Free report', 0.00, 0.00, 0, '', 0, 3, '2020-05-10', 0),          -- nothing to charge
 -- Add to User's Next Invoice
 (20, 1, 'Joins soon', 1.00, 60.00, 0, '', 0, 2, '0000-00-00', 0),          -- client 1 renews in 10 days
 (21, 2, 'Only free and one-time', 1.00, 60.00, 0, '', 0, 2, '0000-00-00', 0), -- query 3: never
 (22, 3, 'Yearly client', 1.00, 60.00, 0, '', 0, 2, '0000-00-00', 0),       -- query 3: 2099
 (23, 4, 'Add-on client', 1.00, 60.00, 0, '', 0, 2, '0000-00-00', 0),       -- the add-on renews in 10 days
 (24, 5, 'Domain client', 1.00, 60.00, 0, '', 0, 2, '0000-00-00', 0),       -- the domain renews in 10 days
 (25, 6, 'Everything closed', 1.00, 60.00, 0, '', 0, 2, '0000-00-00', 0),   -- query 3: never
 (26, 2, 'Already joined', 1.00, 60.00, 0, '', 0, 2, '0000-00-00', 1),      -- on invoice 102
 (27, 2, 'Joins for free', 1.00, 0.00, 0, '', 0, 2, '0000-00-00', 0),       -- nothing to charge
 (28, 9, 'Suspended client', 1.00, 60.00, 0, '', 0, 2, '0000-00-00', 0),    -- a suspended service still renews
 (29, 10, 'Yearly domain', 1.00, 60.00, 0, '', 0, 2, '0000-00-00', 0),      -- query 3: 2098, listed before 2099
 (36, 12, 'Suspended add-on', 1.00, 60.00, 0, '', 0, 2, '0000-00-00', 0),   -- a suspended add-on still renews
 -- Closed or deleted clients
 (30, 7, 'Inactive, one-off', 1.00, 90.00, 0, '', 0, 3, '2099-01-01', 0),   -- query 4
 (31, 8, 'Closed, recurring', 0.00, 20.00, 1, 'Months', 0, 4, '2099-01-01', 5), -- query 4
 (32, 99, 'Deleted client', 0.00, 20.00, 1, 'Months', 6, 4, '2099-01-01', 2), -- query 4, first
 (33, 8, 'Closed, invoiced', 1.00, 90.00, 0, '', 0, 3, '2020-01-01', 1),    -- on invoice 108
 (34, 8, 'Closed, plan done', 0.00, 20.00, 1, 'Months', 5, 4, '2020-01-01', 5), -- finished
 (35, 8, 'Closed, free', 1.00, 0.00, 0, '', 0, 3, '2099-01-01', 0),         -- nothing to charge
 -- Counted as invoiced
 (40, 1, 'Cancelled twice', 1.00, 70.00, 0, '', 0, 3, '2020-01-01', 2),     -- query 5: invoices 103 and 104
 (41, 1, 'Invoice deleted', 1.00, 75.00, 0, '', 0, 3, '2020-01-01', 1),     -- query 5
 (42, 1, 'Cancelled, then paid', 1.00, 70.00, 0, '', 0, 3, '2020-01-01', 2), -- 103 cancelled, 105 paid
 (43, 1, 'Recurring, one cancelled', 0.00, 70.00, 1, 'Months', 0, 4, '2099-01-01', 1), -- recurring: the next one still comes
 (44, 1, 'Free, cancelled', 1.00, 0.00, 0, '', 0, 3, '2020-01-01', 1),      -- nothing to charge
 (45, 1, 'Service with my ID', 1.00, 65.00, 0, '', 0, 3, '2020-01-01', 1),  -- query 5: invoice 105 has hosting 45, not this item
 -- Recurring limit reached
 (50, 1, 'Backup plan', 0.00, 15.00, 1, 'Months', 3, 4, '2099-01-01', 3),   -- query 6
 (51, 1, 'SEO retainer', 0.00, 300.00, 1, 'Months', 2, 4, '2099-01-01', 3), -- query 6, newer so it comes first
 (52, 1, 'Two to go', 0.00, 15.00, 1, 'Months', 5, 4, '2099-01-01', 3),     -- still running
 (53, 8, 'Client left', 0.00, 15.00, 1, 'Months', 3, 4, '2099-01-01', 3),   -- closed client
 (54, 1, 'Free plan', 0.00, 0.00, 1, 'Months', 3, 4, '2099-01-01', 3),      -- nothing to charge
 (55, 1, 'No limit', 0.00, 15.00, 1, 'Months', 0, 4, '2099-01-01', 3),      -- never ends
 (56, 1, 'Was recurring', 0.00, 15.00, 1, 'Months', 1, 3, '2099-01-01', 1), -- one-off now
 (57, 1, 'Same ID as hosting', 0.00, 15.00, 1, 'Months', 3, 4, '2099-01-01', 3); -- only a hosting line is recent

INSERT INTO tblinvoices VALUES
 (101, 1, '2020-06-01', 355, 355, 'Paid', ''), (102, 2, '2020-06-01', 60, 60, 'Paid', ''),
 (103, 1, '2020-01-05', 140, 140, 'Cancelled', ''), (104, 1, '2020-01-06', 70, 70, 'Cancelled', ''),
 (105, 1, '2020-01-07', 135, 135, 'Paid', ''), (106, 1, CURDATE() - INTERVAL 40 DAY, 15, 15, 'Paid', ''),
 (107, 1, CURDATE() - INTERVAL 10 DAY, 300, 300, 'Unpaid', ''), (108, 8, '2020-01-01', 90, 90, 'Paid', ''),
 (109, 1, '2020-04-01', 50, 50, 'Paid', ''), (110, 1, '2020-01-01', 1, 1, 'Paid', ''),
 -- invoices of the quotes, client 11
 (201, 11, '2026-02-01', 90, 99, 'Unpaid', ''),                    -- quote 2 by total
 (202, 11, '2026-02-01', 200, 180, 'Unpaid', ''),                  -- quote 3 by subtotal: credit applied
 (203, 11, '2026-02-01', 30, 30, 'Paid', 'Re Quote #4'),           -- deposit of quote 4, by the notes
 (204, 11, '2026-02-01', 31, 31, 'Paid', ''),                      -- deposit of quote 5, by the line
 (205, 11, '2026-02-01', 600, 600, 'Cancelled', 'Re Quote #6'),    -- cancelled
 (206, 11, '2025-12-01', 700, 700, 'Paid', 'Re Quote #7'),         -- before the quote existed
 (207, 11, '2026-02-01', 1, 1, 'Paid', 'Re Quote #80'),            -- quote 80, not 8
 (208, 1, '2026-02-01', 900, 900, 'Paid', 'Re Quote #9'),          -- another client
 (209, 0, '2026-02-01', 1000, 1000, 'Paid', 'Re Quote #1');        -- orphan invoice: a quote with no client matches nothing
INSERT INTO tblinvoiceitems (invoiceid, type, relid, description) VALUES
 (101, 'Item', 4, ''), (101, 'Item', 11, ''), (101, 'Item', 14, ''), (102, 'Item', 26, ''),
 (103, 'Item', 40, ''), (104, 'Item', 40, ''), (103, 'Item', 42, ''), (105, 'Item', 42, ''), (103, 'Item', 43, ''), (103, 'Item', 44, ''),
 (105, 'Hosting', 45, ''), (108, 'Item', 33, ''), (108, 'Item', 34, ''), (109, 'Item', 17, ''),
 (110, 'Item', 50, ''), (106, 'Item', 50, ''), (107, 'Item', 51, ''), (106, 'Item', 52, ''), (106, 'Item', 53, ''), (106, 'Item', 54, ''),
 (106, 'Item', 55, ''), (106, 'Item', 56, ''), (110, 'Item', 57, ''), (106, 'Hosting', 57, ''),
 (204, '', 0, 'Re Quote #5: Deposit'), (207, '', 0, 'Re Quote #80: Deposit'),
 (208, '', 0, 'Re Quote #8: Deposit'); -- another client's invoice

INSERT INTO tblhosting VALUES
 (1, 1, 'Active', 'Monthly', 10, CURDATE() + INTERVAL 10 DAY), (10, 1, 'Active', 'Annually', 10, '2099-06-01'),
 (11, 12, 'Active', 'Free Account', 0, '0000-00-00'),
 (2, 2, 'Active', 'Free Account', 10, CURDATE() + INTERVAL 10 DAY), (3, 2, 'Active', 'One Time', 10, CURDATE() + INTERVAL 10 DAY),
 (4, 2, 'Active', 'Monthly', 0, CURDATE() + INTERVAL 10 DAY), (5, 2, 'Active', 'Monthly', 10, '0000-00-00'),
 (6, 3, 'Active', 'Annually', 10, '2099-06-01'),
 (7, 4, 'Active', 'Free Account', 0, '0000-00-00'),
 (8, 6, 'Terminated', 'Monthly', 10, CURDATE() + INTERVAL 10 DAY),
 (9, 9, 'Suspended', 'Monthly', 10, CURDATE() + INTERVAL 10 DAY);
INSERT INTO tblhostingaddons VALUES
 (1, 7, 'Active', 'Monthly', 5, CURDATE() + INTERVAL 10 DAY),
 (2, 2, 'Active', 'Free', 5, CURDATE() + INTERVAL 10 DAY), (3, 2, 'Active', 'Monthly', 0, CURDATE() + INTERVAL 10 DAY),
 (5, 2, 'Active', 'onetime', 5, CURDATE() + INTERVAL 10 DAY), (6, 11, 'Suspended', 'Monthly', 5, CURDATE() + INTERVAL 10 DAY),
 (4, 8, 'Cancelled', 'Monthly', 5, CURDATE() + INTERVAL 10 DAY);
INSERT INTO tbldomains VALUES
 (1, 5, 'Active', 0, 12, CURDATE() + INTERVAL 10 DAY),
 (2, 6, 'Active', 1, 12, CURDATE() + INTERVAL 10 DAY), (3, 6, 'Expired', 0, 12, CURDATE() + INTERVAL 10 DAY), (4, 6, 'Active', 0, 0, CURDATE() + INTERVAL 10 DAY),
 (5, 10, 'Active', 0, 12, '2098-06-01');

INSERT INTO tblquotes VALUES
 (1, 0, 'New client site', 'Accepted', 1000, 1000, '2026-01-10', '2026-01-12'),   -- query 7: not a client yet
 (2, 11, 'Same total', 'Accepted', 80, 99, '2026-01-10', '2026-01-12'),
 (3, 11, 'Same subtotal', 'Accepted', 200, 220, '2026-01-10', '2026-01-12'),
 (4, 11, 'Deposit in the notes', 'Accepted', 300, 300, '2026-01-10', '2026-01-12'),
 (5, 11, 'Deposit in the line', 'Accepted', 310, 310, '2026-01-10', '2026-01-12'),
 (6, 11, 'Invoice cancelled', 'Accepted', 600, 600, '2026-01-10', '2026-01-12'),  -- query 7
 (7, 11, 'Older invoice', 'Accepted', 700, 700, '2026-01-10', '0000-00-00'),      -- query 7: stage set by hand, no accepted date
 (8, 11, 'Not number 80', 'Accepted', 800, 800, '2026-01-10', '2026-01-12'),      -- query 7
 (9, 11, 'Paid by another', 'Accepted', 900, 900, '2026-01-10', '2026-01-12'),    -- query 7
 (10, 11, 'Still waiting', 'Delivered', 500, 500, '2026-01-10', '0000-00-00'),
 (11, 11, 'Free of charge', 'Accepted', 0, 0, '2026-01-10', '2026-01-12');
