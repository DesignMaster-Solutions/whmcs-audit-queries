-- Synthetic data. Only the columns the queries read.
CREATE TABLE tblclients (id INT PRIMARY KEY, credit DECIMAL(16,2));
CREATE TABLE tblcredit (id INT PRIMARY KEY AUTO_INCREMENT, clientid INT, date DATE, amount DECIMAL(16,2));
CREATE TABLE tblconfiguration (setting VARCHAR(64), value TEXT);
CREATE TABLE tblproducts (id INT PRIMARY KEY, name TEXT);
CREATE TABLE tbladdons (id INT PRIMARY KEY, name TEXT);
CREATE TABLE tblhosting (id INT PRIMARY KEY, userid INT, packageid INT, domain TEXT, billingcycle TEXT, nextduedate DATE, domainstatus VARCHAR(20));
CREATE TABLE tblhostingaddons (id INT PRIMARY KEY, hostingid INT, addonid INT, name TEXT, billingcycle TEXT, nextduedate DATE, status VARCHAR(20));
CREATE TABLE tbldomains (id INT PRIMARY KEY, userid INT, domain TEXT, registrar TEXT, expirydate DATE, nextduedate DATE, status VARCHAR(20));
CREATE TABLE tblupgrades (id INT PRIMARY KEY, type VARCHAR(20), date DATE, relid INT, originalvalue TEXT, newvalue TEXT, status VARCHAR(20));
CREATE TABLE tblinvoices (id INT PRIMARY KEY, userid INT, status VARCHAR(20), total DECIMAL(16,2), credit DECIMAL(16,2) DEFAULT 0);
CREATE TABLE tblinvoiceitems (id INT PRIMARY KEY AUTO_INCREMENT, invoiceid INT, type VARCHAR(30), relid INT, amount DECIMAL(16,2), duedate DATE);
CREATE TABLE tblaccounts (id INT PRIMARY KEY AUTO_INCREMENT, invoiceid INT, gateway VARCHAR(30), date DATETIME, amountin DECIMAL(16,2) DEFAULT 0, amountout DECIMAL(16,2) DEFAULT 0);

INSERT INTO tblconfiguration VALUES ('ReversalChangeInvoiceStatus', '');
INSERT INTO tblproducts VALUES (1, 'Starter'), (2, 'Business'), (3, 'Setup help');
INSERT INTO tbladdons VALUES (1, 'Daily backup');

-- 1. Services
INSERT INTO tblhosting VALUES
 (11, 1, 1, 'refunded.test',      'Annually', '2027-05-01', 'Active'),     -- invoice Refunded, date never moved back: listed
 (12, 2, 2, 'chargeback.test',    'Monthly',  '2026-06-10', 'Active'),     -- invoice still Paid, all money gone: listed
 (13, 3, 3, 'onetime.test',       'One Time', '2026-03-01', 'Active'),     -- one-time product refunded: listed
 (14, 4, 99, 'marked.test',       'Annually', '2027-01-15', 'Active'),     -- marked Refunded with no transaction: listed
 (15, 5, 1, 'reversed.test',      'Annually', '2026-05-01', 'Active'),     -- due date went back: healthy
 (16, 6, 1, 'gone.test',          'Annually', '2027-05-01', 'Terminated'), -- closed: healthy
 (17, 7, 1, 'partial.test',       'Annually', '2027-05-01', 'Active'),     -- partial refund: healthy
 (18, 8, 1, 'repaid.test',        'Annually', '2027-05-01', 'Active'),     -- refunded and paid again on the same invoice: healthy
 (19, 9, 1, 'newinvoice.test',    'Annually', '2027-05-01', 'Active'),     -- refunded, same period paid on another invoice: healthy
 (20, 10, 1, 'oldrefund.test',    'Annually', '2027-05-01', 'Active'),     -- refund years ago, paid since: healthy
 (21, 11, 1, 'freeline.test',     'Annually', '2027-05-01', 'Active'),     -- 0.00 line on a refunded invoice: healthy
 (22, 12, 1, 'creditpart.test',   'Annually', '2027-05-01', 'Active'),     -- card part refunded, client credit still pays the rest: healthy
 (23, 13, 1, 'notes.test',        'Annually', '2027-05-01', 'Active'),     -- only a WHMCS 9 debit note on it: healthy
 (24, 14, 1, 'openafter.test',    'Monthly',  '2026-06-20', 'Active'),     -- refunded, next invoice still open: listed
 (25, 15, 1, 'earlierpaid.test',  'Monthly',  '2026-06-25', 'Active'),     -- refunded, only an older period was paid: listed
 (26, 16, 1, 'suspended.test',    'Annually', '2027-05-01', 'Suspended'),  -- already suspended: healthy
 (27, 17, 1, 'addonpaid.test',    'Annually', '2027-05-02', 'Active'),     -- refunded; the later paid line is an add-on with the same ID: listed
 (28, 18, 1, 'rebilled.test',     'Annually', '2027-05-01', 'Active');     -- refunded and billed again by hand on invoice 129: listed, with that invoice
INSERT INTO tblinvoices VALUES
 (101, 1, 'Refunded', 100, 0), (102, 2, 'Paid', 20, 0), (103, 3, 'Refunded', 50, 0), (104, 4, 'Refunded', 100, 0), (105, 5, 'Collections', 100, 0),
 (106, 6, 'Refunded', 100, 0), (107, 7, 'Paid', 100, 0), (108, 8, 'Paid', 100, 0), (109, 9, 'Refunded', 100, 0), (119, 9, 'Paid', 100, 0),
 (110, 10, 'Refunded', 100, 0), (120, 10, 'Paid', 100, 0), (111, 11, 'Refunded', 30, 0), (112, 12, 'Paid', 60, 40), (113, 13, 'Paid', 100, 0),
 (114, 14, 'Refunded', 10, 0), (124, 14, 'Unpaid', 10, 0), (115, 15, 'Refunded', 10, 0), (125, 15, 'Paid', 10, 0), (116, 16, 'Refunded', 100, 0),
 (117, 17, 'Refunded', 100, 0), (127, 17, 'Paid', 5, 0), (118, 18, 'Refunded', 70, 0), (98, 18, 'Paid', 70, 0),
 (128, 18, 'Unpaid', 70, 0), (129, 18, 'Paid', 70, 0), (130, 18, 'Paid', 71, 0), (126, 18, 'Paid', 71, 0), (122, 99, 'Paid', 70, 0);
INSERT INTO tblinvoiceitems (invoiceid, type, relid, amount, duedate) VALUES
 (101, 'Hosting', 11, 100, '2026-05-01'), (102, 'Hosting', 12, 20, '2026-05-10'), (103, 'Hosting', 13, 50, '2026-03-01'), (104, 'Hosting', 14, 100, '2026-01-15'),
 (105, 'Hosting', 15, 100, '2026-05-01'), (106, 'Hosting', 16, 100, '2026-05-01'), (107, 'Hosting', 17, 100, '2026-05-01'), (108, 'Hosting', 18, 100, '2026-05-01'),
 (109, 'Hosting', 19, 100, '2026-05-01'), (119, 'Hosting', 19, 100, '2026-05-01'), (110, 'Hosting', 20, 100, '2024-05-01'), (120, 'Hosting', 20, 100, '2026-05-01'),
 (111, 'Hosting', 21, 0, '2026-05-01'), (111, '', 0, 30, NULL), (112, 'Hosting', 22, 100, '2026-05-01'), (113, 'Hosting', 23, 100, '2026-05-01'),
 (114, 'Hosting', 24, 10, '2026-05-20'), (124, 'Hosting', 24, 10, '2026-06-20'), (115, 'Hosting', 25, 10, '2026-05-25'), (125, 'Hosting', 25, 10, '2026-04-25'),
 (116, 'Hosting', 26, 100, '2026-05-01'), (117, 'Hosting', 27, 100, '2026-05-02'), (127, 'Addon', 27, 5, '2026-06-02'), (118, 'Hosting', 28, 70, '2026-05-01');
INSERT INTO tblaccounts (invoiceid, gateway, date, amountin, amountout) VALUES
 (101, 'stripe', '2026-05-01 09:00:00', 100, 0), (101, 'stripe', '2026-05-08 09:00:00', 0, 100), (101, '', '2026-05-08 09:00:02', 100, 0),
 (102, 'paypal', '2026-05-10 09:00:00', 20, 0), (102, 'paypal', '2026-05-28 09:00:00', 0, 20),
 (103, 'stripe', '2026-03-01 09:00:00', 50, 0), (103, 'stripe', '2026-03-03 09:00:00', 0, 50),
 (105, 'paypal', '2026-05-01 09:00:00', 100, 0), (105, 'paypal', '2026-05-20 09:00:00', 0, 100),
 (106, 'stripe', '2026-05-01 09:00:00', 100, 0), (106, 'stripe', '2026-05-02 09:00:00', 0, 100),
 (107, 'stripe', '2026-05-01 09:00:00', 100, 0), (107, 'stripe', '2026-05-02 09:00:00', 0, 40),
 (108, 'stripe', '2026-05-01 09:00:00', 100, 0), (108, 'stripe', '2026-05-02 09:00:00', 0, 100), (108, 'stripe', '2026-05-02 09:05:00', 100, 0),
 (109, 'stripe', '2026-05-01 09:00:00', 100, 0), (109, 'stripe', '2026-05-02 09:00:00', 0, 100), (119, 'stripe', '2026-05-03 09:00:00', 100, 0),
 (110, 'stripe', '2024-05-01 09:00:00', 100, 0), (110, 'stripe', '2024-05-02 09:00:00', 0, 100), (120, 'stripe', '2026-05-01 09:00:00', 100, 0),
 (111, 'stripe', '2026-05-01 09:00:00', 30, 0), (111, 'stripe', '2026-05-02 09:00:00', 0, 30),
 (112, 'stripe', '2026-05-01 09:00:00', 60, 0), (112, 'stripe', '2026-05-02 09:00:00', 0, 60),
 (113, 'credit', '2026-05-01 09:00:00', 100, 0), (113, '', '2026-05-02 09:00:00', 0, 100),
 (114, 'stripe', '2026-05-20 09:00:00', 10, 0), (114, 'stripe', '2026-05-22 09:00:00', 0, 10),
 (115, 'stripe', '2026-05-25 09:00:00', 10, 0), (115, 'stripe', '2026-05-26 09:00:00', 0, 10), (125, 'stripe', '2026-04-25 09:00:00', 10, 0),
 (116, 'stripe', '2026-05-01 09:00:00', 100, 0), (116, 'stripe', '2026-05-02 09:00:00', 0, 100),
 (117, 'stripe', '2026-05-02 09:00:00', 100, 0), (117, 'stripe', '2026-05-04 09:00:00', 0, 100), (127, 'stripe', '2026-06-02 09:00:00', 5, 0);

-- 2. Add-ons
INSERT INTO tblhostingaddons VALUES
 (31, 11, 1, '',            'Annually', '2027-05-01', 'Active'),    -- refunded with its service: listed, name from the catalogue
 (32, 16, 0, 'Extra IP',    'Monthly',  '2026-06-01', 'Active'),    -- service terminated, add-on left on: listed
 (33, 17, 1, 'Migration',   'One Time', '2026-04-01', 'Active'),    -- one-time add-on: listed
 (34, 17, 1, '',            'Annually', '2026-05-01', 'Active'),    -- due date went back: healthy
 (35, 17, 1, '',            'Annually', '2027-05-01', 'Cancelled'), -- closed: healthy
 (36, 17, 1, '',            'Annually', '2027-05-01', 'Active'),    -- paid again: healthy
 (37, 17, 1, '',            'Annually', '2027-05-01', 'Active'),    -- free line: healthy
 (38, 999, 1, '',           'Annually', '2027-05-01', 'Active');    -- its service row is gone: listed
INSERT INTO tblinvoices VALUES (131, 6, 'Refunded', 5, 0), (132, 7, 'Paid', 45, 0), (133, 7, 'Paid', 10, 0), (134, 7, 'Unpaid', 10, 0);
INSERT INTO tblinvoiceitems (invoiceid, type, relid, amount, duedate) VALUES
 (101, 'Addon', 31, 10, '2026-05-01'), (131, 'Addon', 32, 5, '2026-05-01'), (132, 'Addon', 33, 15, '2026-04-01'), (132, 'Addon', 34, 10, '2026-05-01'),
 (132, 'Addon', 35, 10, '2026-05-01'), (132, 'Addon', 36, 10, '2026-05-01'), (133, 'Addon', 36, 10, '2026-05-01'), (132, 'Addon', 37, 0, '2026-05-01'),
 (131, 'Addon', 38, 5, '2026-05-01'), (133, 'Addon', 38, 5, '2025-05-01'), (134, 'Addon', 38, 5, '2026-06-01');
INSERT INTO tblaccounts (invoiceid, gateway, date, amountin, amountout) VALUES
 (131, 'stripe', '2026-05-01 09:00:00', 5, 0), (131, 'stripe', '2026-05-06 09:00:00', 0, 5),
 (132, 'stripe', '2026-04-01 09:00:00', 45, 0), (132, 'stripe', '2026-04-20 09:00:00', 0, 45), (133, 'stripe', '2026-04-21 09:00:00', 10, 0);

-- 3. Domains
INSERT INTO tbldomains VALUES
 (41, 1, 'registered.test',  'enom', '2027-05-01', '2027-05-01', 'Active'),      -- listed
 (42, 2, 'transferred.test', 'enom', '2027-04-02', '2027-04-02', 'Active'),      -- listed
 (43, 3, 'renewed.test',     'enom', '2027-03-03', '2027-03-03', 'Active'),      -- listed
 (44, 4, 'dateback.test',    'enom', '2027-05-01', '2026-05-01', 'Active'),      -- due date went back, will be billed again: healthy
 (45, 5, 'cancelled.test',   'enom', '2027-05-01', '2027-05-01', 'Cancelled'),   -- healthy
 (46, 6, 'paidagain.test',   'enom', '2027-05-01', '2027-05-01', 'Active'),      -- registration refunded, renewal paid later: healthy
 (47, 7, 'freedomain.test',  'enom', '2027-05-01', '2027-05-01', 'Active'),      -- 0.00 line: healthy
 (48, 8, 'transfer2.test',   'enom', '2027-05-01', '2027-05-01', 'Active'),      -- transfer paid again on the same date: healthy
 (49, 9, 'register2.test',   'enom', '2027-05-01', '2027-05-01', 'Active');      -- registration paid again on the same date: healthy
INSERT INTO tblinvoices VALUES (141, 1, 'Refunded', 60, 0), (142, 6, 'Paid', 12, 0), (143, 1, 'Unpaid', 12, 0);
INSERT INTO tblinvoiceitems (invoiceid, type, relid, amount, duedate) VALUES
 (141, 'DomainRegister', 41, 12, '2026-05-01'), (141, 'DomainTransfer', 42, 12, '2026-04-02'), (141, 'Domain', 43, 12, '2026-03-03'), (141, 'Domain', 44, 12, '2026-05-01'),
 (141, 'Domain', 45, 12, '2026-05-01'), (141, 'DomainRegister', 46, 12, '2025-05-01'), (142, 'Domain', 46, 12, '2026-05-01'), (141, 'DomainRegister', 47, 0, '2026-05-01'),
 (141, 'DomainTransfer', 48, 12, '2026-05-01'), (142, 'DomainTransfer', 48, 12, '2026-05-01'), (141, 'DomainRegister', 49, 12, '2026-05-01'), (142, 'DomainRegister', 49, 12, '2026-05-01'),
 (142, 'Hosting', 41, 12, '2026-06-01'), (143, 'Domain', 41, 12, '2026-06-01'), (142, 'Domain', 43, 12, '2025-03-03');
INSERT INTO tblaccounts (invoiceid, gateway, date, amountin, amountout) VALUES
 (141, 'stripe', '2026-05-01 09:00:00', 60, 0), (141, 'stripe', '2026-05-09 09:00:00', 0, 60), (142, 'stripe', '2026-05-01 09:00:00', 12, 0);

-- 4. Upgrades
INSERT INTO tblhosting VALUES
 (51, 21, 2, 'upgraded.test',   'Monthly', '2026-06-01', 'Active'),     -- listed
 (52, 22, 1, 'downagain.test',  'Monthly', '2026-06-01', 'Active'),     -- moved back to the old plan: healthy
 (53, 23, 2, 'renewed-up.test', 'Monthly', '2026-07-01', 'Active'),     -- paid a renewal on the new plan since: healthy
 (54, 24, 2, 'closed-up.test',  'Monthly', '2026-06-01', 'Cancelled'),  -- healthy
 (55, 25, 2, 'pending-up.test', 'Monthly', '2026-06-01', 'Active'),     -- upgrade never applied: healthy
 (56, 26, 2, 'free-up.test',    'Monthly', '2026-06-01', 'Active'),     -- free upgrade: healthy
 (57, 27, 2, 'options-up.test', 'Monthly', '2026-06-01', 'Active');     -- option upgrade, not a product: not covered
INSERT INTO tblupgrades VALUES
 (61, 'package', '2026-05-15', 51, '1', '2,monthly', 'Completed'), (62, 'package', '2026-05-15', 52, '1', '2,monthly', 'Completed'),
 (63, 'package', '2026-05-15', 53, '1', '2,monthly', 'Completed'), (64, 'package', '2026-05-15', 54, '1', '2,monthly', 'Completed'),
 (65, 'package', '2026-05-15', 55, '1', '2,monthly', 'Pending'),   (66, 'package', '2026-05-15', 56, '1', '2,monthly', 'Completed'),
 (67, 'configoptions', '2026-05-15', 57, '1', '2', 'Completed');
INSERT INTO tblinvoices VALUES (151, 21, 'Refunded', 60, 0), (152, 23, 'Paid', 20, 0), (153, 21, 'Paid', 10, 0), (154, 21, 'Unpaid', 20, 0);
INSERT INTO tblinvoiceitems (invoiceid, type, relid, amount, duedate) VALUES
 (151, 'Upgrade', 61, 10, '2026-05-15'), (151, 'Upgrade', 62, 10, '2026-05-15'), (151, 'Upgrade', 63, 10, '2026-05-15'), (151, 'Upgrade', 64, 10, '2026-05-15'),
 (151, 'Upgrade', 65, 10, '2026-05-15'), (151, 'Upgrade', 66, 0, '2026-05-15'), (151, 'Upgrade', 67, 10, '2026-05-15'),
 (152, 'Hosting', 53, 20, '2026-06-01'), (153, 'Hosting', 51, 10, '2026-05-15'), (154, 'Hosting', 51, 20, '2026-06-01'), (152, 'Addon', 51, 1, '2026-06-01');
INSERT INTO tblaccounts (invoiceid, gateway, date, amountin, amountout) VALUES
 (151, 'stripe', '2026-05-15 09:00:00', 60, 0), (151, 'stripe', '2026-05-18 09:00:00', 0, 60), (152, 'stripe', '2026-06-01 09:00:00', 20, 0), (153, 'stripe', '2026-05-01 09:00:00', 10, 0);

-- 5. Add Funds
INSERT INTO tblclients VALUES (31, 100.00), (32, 15.00), (33, 40.00), (34, 0.00), (35, 80.00), (36, 50.00);
INSERT INTO tblinvoices VALUES (161, 31, 'Refunded', 100, 0), (162, 32, 'Paid', 50, 0), (163, 33, 'Refunded', 50, 0), (164, 34, 'Refunded', 50, 0), (165, 35, 'Paid', 80, 0), (166, 36, 'Refunded', 50, 0);
INSERT INTO tblinvoiceitems (invoiceid, type, relid, amount, duedate) VALUES
 (161, 'AddFunds', 31, 100, '2026-05-01'), (162, 'AddFunds', 32, 50, '2026-05-01'), (163, 'AddFunds', 33, 50, '2026-05-01'),
 (164, 'AddFunds', 34, 50, '2026-05-01'), (165, 'AddFunds', 35, 80, '2026-05-01'), (166, 'AddFunds', 36, 50, '2026-05-01');
INSERT INTO tblaccounts (invoiceid, gateway, date, amountin, amountout) VALUES
 (161, 'stripe', '2026-05-01 09:00:00', 100, 0), (161, 'stripe', '2026-05-05 09:00:00', 0, 100),   -- whole deposit still there: listed
 (162, 'paypal', '2026-05-01 09:00:00', 50, 0),  (162, 'paypal', '2026-05-30 09:00:00', 0, 50),    -- 35 already spent: listed with 15 at risk
 (163, 'stripe', '2026-05-01 09:00:00', 50, 0),  (163, 'stripe', '2026-05-05 09:00:00', 0, 50),    -- deposit taken off the same day: healthy
 (164, 'stripe', '2026-05-01 09:00:00', 50, 0),  (164, 'stripe', '2026-05-05 09:00:00', 0, 50),    -- no balance: healthy
 (165, 'stripe', '2026-05-01 09:00:00', 80, 0),                                                    -- not refunded: healthy
 (166, 'stripe', '2026-05-01 09:00:00', 50, 0),  (166, 'stripe', '2026-05-05 09:00:00', 0, 50);    -- the -50.00 came before the refund (spent on an invoice): listed
INSERT INTO tblcredit (clientid, date, amount) VALUES (31, '2026-05-01', 100), (31, '2026-05-06', -7), (32, '2026-05-02', -35), (33, '2026-05-05', -50), (36, '2026-05-02', -50), (35, '2026-05-06', -100);

-- 6. More given back than received
INSERT INTO tblinvoices VALUES (171, 41, 'Refunded', 30, 0), (172, 42, 'Paid', 30, 0), (175, 45, 'Refunded', 90, 0), (173, 43, 'Refunded', 30, 0), (174, 44, 'Unpaid', 30, 0);
INSERT INTO tblaccounts (invoiceid, gateway, date, amountin, amountout) VALUES
 (171, 'stripe', '2026-05-01 09:00:00', 30, 0), (171, 'stripe', '2026-05-02 09:00:00', 0, 30), (171, 'stripe', '2026-05-03 09:00:00', 0, 30), -- same refund twice: listed
 (172, 'stripe', '2026-05-01 09:00:00', 30, 0), (172, 'stripe', '2026-05-02 09:00:00', 0, 45),                                                -- typed 45 for 30: listed
 (175, 'stripe', '2026-05-01 09:00:00', 40, 0), (175, 'stripe', '2026-05-01 09:30:00', 50, 0), (175, 'stripe', '2026-05-02 09:00:00', 0, 90), (175, 'paypal', '2026-05-04 09:00:00', 0, 90), (175, 'stripe', '2026-05-09 09:00:00', 0, 0), -- two part payments, refund plus chargeback: listed
 (173, 'stripe', '2026-05-01 09:00:00', 30, 0), (173, 'stripe', '2026-05-02 09:00:00', 0, 30.01),                                             -- one cent: healthy
 (174, '', '2026-05-02 09:00:00', 0, 2);                                                                                                      -- late fee note: healthy

-- How the money came back, the same six invoices for every kind of item
INSERT INTO tblinvoices VALUES
 (181, 181, 'Paid', 100, 0),      -- paid in two parts and refunded in two: listed
 (182, 182, 'Paid', 100, 0),      -- paid in two parts, one refunded: healthy
 (183, 183, 'Refunded', 100, 0),  -- marked Refunded by hand, no transaction: listed
 (184, 184, 'Paid', 60, 40),      -- card part refunded, client credit still pays 40: healthy
 (185, 185, 'Paid', 100, 0),      -- only credit and WHMCS 9 notes: healthy
 (186, 186, 'Paid', 100, 0);      -- one cent short of a full refund: listed
INSERT INTO tblaccounts (invoiceid, gateway, date, amountin, amountout) VALUES
 (181, 'stripe', '2026-07-01 09:00:00', 60, 0), (181, 'stripe', '2026-07-01 09:10:00', 40, 0), (181, 'stripe', '2026-07-02 09:00:00', 0, 50), (181, 'stripe', '2026-07-03 09:00:00', 0, 50), (181, 'stripe', '2026-07-09 09:00:00', 0, 0),
 (182, 'stripe', '2026-07-01 09:00:00', 60, 0), (182, 'stripe', '2026-07-01 09:10:00', 40, 0), (182, 'stripe', '2026-07-02 09:00:00', 0, 60),
 (184, 'stripe', '2026-07-01 09:00:00', 60, 0), (184, 'stripe', '2026-07-02 09:00:00', 0, 60),
 (185, 'credit', '2026-07-01 09:00:00', 100, 0), (185, '', '2026-07-02 09:00:00', 0, 100),
 (186, 'stripe', '2026-07-01 09:00:00', 100, 0), (186, 'stripe', '2026-07-05 09:00:00', 0, 99.99);
INSERT INTO tblhosting SELECT id, id, 1, CONCAT('case', id, '.test'), 'Annually', '2027-07-01', 'Active' FROM tblinvoices WHERE id BETWEEN 181 AND 186;
INSERT INTO tblhosting SELECT id + 200, id, 2, CONCAT('case', id, '-up.test'), 'Annually', '2027-07-01', 'Active' FROM tblinvoices WHERE id BETWEEN 181 AND 186;
UPDATE tblhosting SET packageid = 97 WHERE id = 386; -- both products of this upgrade were deleted: still listed
INSERT INTO tblhostingaddons SELECT id, id, 1, '', 'Annually', '2027-07-01', 'Active' FROM tblinvoices WHERE id BETWEEN 181 AND 186;
INSERT INTO tbldomains SELECT id, id, CONCAT('case', id, '.test'), 'enom', '2027-07-01', '2027-07-01', 'Active' FROM tblinvoices WHERE id BETWEEN 181 AND 186;
INSERT INTO tblupgrades SELECT id, 'package', '2026-07-01', id + 200, IF(id = 186, '96', '1'), IF(id = 186, '97,annually', '2,annually'), 'Completed' FROM tblinvoices WHERE id BETWEEN 181 AND 186;
INSERT INTO tblclients SELECT id, 500 FROM tblinvoices WHERE id BETWEEN 181 AND 186;
INSERT INTO tblinvoiceitems (invoiceid, type, relid, amount, duedate)
 SELECT i.id, t.type, i.id, 100, '2026-07-01' FROM tblinvoices i
 JOIN (SELECT 'Hosting' AS type UNION ALL SELECT 'Addon' UNION ALL SELECT 'Domain' UNION ALL SELECT 'Upgrade' UNION ALL SELECT 'AddFunds') t WHERE i.id BETWEEN 181 AND 186;
-- Invoice 181 was billed again by hand: 191 is still open and 192 has another total, so 193 is the one to show
INSERT INTO tblinvoices VALUES (191, 181, 'Unpaid', 100, 0), (192, 181, 'Paid', 101, 0), (193, 181, 'Paid', 100, 0);
