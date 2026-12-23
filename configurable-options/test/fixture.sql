-- Synthetic data only: the few WHMCS columns these queries read.
CREATE TABLE tblcurrencies (id INT PRIMARY KEY, code VARCHAR(5));
CREATE TABLE tblclientgroups (id INT PRIMARY KEY, discountpercent DECIMAL(10,2));
CREATE TABLE tblclients (id INT PRIMARY KEY, currency INT, groupid INT);
CREATE TABLE tblproducts (id INT PRIMARY KEY, name VARCHAR(100), paytype VARCHAR(20), retired INT);
CREATE TABLE tblhosting (id INT PRIMARY KEY, userid INT, packageid INT, domainstatus VARCHAR(20), billingcycle TEXT, qty INT, amount DECIMAL(16,2), promoid INT, nextduedate DATE);
CREATE TABLE tblproductconfiglinks (id INT AUTO_INCREMENT PRIMARY KEY, gid INT, pid INT);
CREATE TABLE tblproductconfigoptions (id INT PRIMARY KEY, gid INT, optionname TEXT, optiontype TEXT, hidden INT);
CREATE TABLE tblproductconfigoptionssub (id INT PRIMARY KEY, configid INT, optionname TEXT, hidden INT);
CREATE TABLE tblhostingconfigoptions (id INT AUTO_INCREMENT PRIMARY KEY, relid INT, configid INT, optionid INT, qty INT);
CREATE TABLE tblpricing (id INT AUTO_INCREMENT PRIMARY KEY, type VARCHAR(20), relid INT, currency INT,
  monthly DECIMAL(16,2), quarterly DECIMAL(16,2), semiannually DECIMAL(16,2), annually DECIMAL(16,2), biennially DECIMAL(16,2), triennially DECIMAL(16,2));

INSERT INTO tblcurrencies VALUES (1, 'USD'), (2, 'EUR');
INSERT INTO tblclientgroups VALUES (1, 0.00), (2, 10.00);
INSERT INTO tblclients VALUES (1, 1, 0), (2, 2, 1), (3, 1, 2); -- client 3 has a group discount

INSERT INTO tblproducts VALUES
 (1, 'Shared',   'recurring', 0),  -- USD and EUR, monthly to annually
 (2, 'VPS',      'recurring', 0),  -- USD only, monthly and annually
 (3, 'Old plan', 'recurring', 1),  -- retired
 (4, 'Trial',    'free',      0),
 (5, 'Setup',    'onetime',   0),
 (6, 'Bundle',   'recurring', 0),  -- no option group assigned
 (7, 'Reseller', 'recurring', 0);  -- same cycles and options as Shared

INSERT INTO tblproductconfiglinks (gid, pid) VALUES (1, 1), (1, 2), (1, 3), (1, 4), (1, 5), (1, 7), (2, 2), (3, 3), (4, 1);

-- Types: 1 dropdown, 2 radio, 3 yes/no, 4 quantity
INSERT INTO tblproductconfigoptions VALUES
 (1, 1, 'Disk space', '1', 0),
 (2, 1, 'Daily backup', '3', 0),
 (3, 2, 'Extra IPs', '4', 0),
 (4, 1, 'Internal test', '1', 1),   -- hidden option
 (5, 3, 'Old extra', '2', 0),       -- only on the retired product
 (6, 4, 'Support level', '2', 0),
 (7, 1, 'Monitoring', '3', 0);

INSERT INTO tblproductconfigoptionssub VALUES
 (10, 1, 'Included', 0), (11, 1, '10 GB', 0), (12, 1, '20 GB', 0), (13, 1, '5 GB, not sold', 1),
 (20, 2, 'Yes', 0),
 (30, 3, 'IP', 0), (31, 3, 'IPv6', 0),
 (40, 4, 'A', 0), (41, 4, 'B', 0),
 (50, 5, 'Extra', 0),
 (60, 6, 'Basic', 0), (61, 6, 'Priority', 0), (5, 6, 'Phone', 0),
 (70, 7, 'Yes', 0);

INSERT INTO tblpricing (type, relid, currency, monthly, quarterly, semiannually, annually, biennially, triennially) VALUES
 ('product', 1, 1,  10,  30,  60, 100, -1, -1),
 ('product', 1, 2,   9,  27,  54,  90, 160, -1), -- biennially in EUR only
 ('product', 7, 1,  20,  60, 120, 200, -1, -1), ('product', 7, 2, 18, 54, 108, 180, -1, -1),
 ('product', 2, 1,  50,  -1,  -1, 500, -1, -1),
 ('product', 2, 2,  -1,  -1,  -1,  -1, -1, -1),  -- VPS is not sold in EUR
 ('product', 3, 1,  10,  30,  60, 100, 200, 300), -- retired: its cycles do not count
 ('product', 3, 2,   9,  27,  54,  90, 180, 270),
 ('product', 4, 1,   0,   0,   0,   0,   0,   0), ('product', 4, 2, 5, 5, 5, 5, 5, 5), -- free product with old prices left behind
 ('product', 5, 1,  25,   0,   0,   9,   0,   0), -- one-time: only the first price counts
 ('product', 6, 1,  80,  -1,  -1, 800, -1, -1),
 ('addon',  12, 2,   9,   9,   9,   9,   9,   9), ('addon', 10, 1, 5, 25, 5, 0, 0, 0), -- same IDs as choices and products, other type
 ('addon',   1, 1,  15,  15,  15,  15,  15,  15), ('addon', 2, 2, 5, 5, 5, 5, 5, 5),
 ('configoptions', 10, 1, 0, 0, 0, 0, 0, 0),      -- the free choice: free on every cycle
 ('configoptions', 10, 2, 0, 0, 0, 0, 0, 0),
 ('configoptions', 11, 1, 5, 25, 30, 50, 0, 0),   -- 10 GB dearer than 20 GB quarterly: query 4. Biennially 0.00, but nobody sells it
 ('configoptions', 11, 2, 4, 12, 24, 40, 80, 0),
 ('configoptions', 12, 1, 8, 20, 48, 0, 0, 0),    -- 20 GB free annually: query 2
                                                  -- 20 GB has no EUR row: query 3
 ('configoptions', 13, 1, 9, 1, 90, 0, 0, 0),     -- hidden choice
 ('configoptions', 20, 1, 2, 6, 12, 20, -1, -1),
 ('configoptions', 20, 2, 0, 0, 0, 0, 0, 0),      -- backup at 0.00 in EUR on every cycle: query 3
 ('configoptions', 30, 1, 3, -1, -1, 0, -1, 5),   -- extra IP free annually: query 2. No EUR row, but VPS is not sold in EUR
 ('configoptions', 31, 1, 4, -1, -1, 6, -1, 3),   -- a quantity option has no order to swap
 ('configoptions', 40, 1, 9, 9, 0, 9, 0, 0), ('configoptions', 41, 1, 5, 12, 5, 0, 0, 0),
 ('configoptions', 50, 1, 7, 7, 7, 0, 0, 0),
 ('configoptions', 60, 1, 5, 15, 30, 50, -1, -1), ('configoptions', 60, 2, 5, 10, 30, 70, -1, -1),
 ('configoptions', 61, 1, 5, 20, 40, 70, -1, -1), ('configoptions', 61, 2, 6, 12, 40, 70, -1, -1), -- the same price on one cycle is not a swap
 ('configoptions', 5, 1, 9, 14, 90, 0, -1, -1),   -- phone support: dearer than Basic monthly, cheaper quarterly: query 4. Free annually: query 2. No EUR row: query 3
 ('configoptions', 70, 1, 2, 6, 12, 0, -1, -1), ('configoptions', 70, 2, 2, 6, 12, 20, -1, -1); -- free annually in USD: query 2, no service has it

INSERT INTO tblhosting VALUES
 (1, 1, 1, 'Active',     'Monthly',   1, 10.00, 0, '2099-02-01'),  -- 10 GB + backup, billed 10.00: query 1
 (2, 1, 1, 'Active',     'Monthly',   1, 15.00, 0, '2099-01-01'),  -- 10 GB billed: 10 + 5
 (3, 2, 1, 'Suspended',  'Annually',  2, 180.00, 0, '2099-01-01'), -- EUR, two units, 10 GB not billed: query 1
 (4, 3, 1, 'Active',     'Monthly',   1, 10.00, 0, '2099-01-01'),  -- group discount
 (5, 1, 1, 'Active',     'Monthly',   1, 10.00, 7, '2099-01-01'),  -- promo code
 (6, 1, 1, 'Terminated', 'Monthly',   1, 10.00, 0, '2099-01-01'),
 (7, 1, 1, 'Active',     'Monthly',   1, 10.00, 0, '2099-01-01'),  -- free choice, backup set to No
 (8, 1, 2, 'Active',     'Monthly',   1, 50.00, 0, '2099-01-15'),  -- 4 extra IPs not billed: query 1
 (9, 1, 2, 'Active',     'Annually',  1, 500.00, 0, '2099-01-01'), -- 2 extra IPs, free annually: counted in query 2
 (10, 1, 2, 'Active',    'Annually',  1, 500.00, 0, '2099-01-01'), -- 0 extra IPs
 (11, 1, 2, 'Cancelled', 'Annually',  1, 500.00, 0, '2099-01-01'),
 (12, 1, 6, 'Active',    'Monthly',   1, 80.00, 0, '2099-01-01'),  -- moved to Bundle: query 5
 (13, 1, 1, 'Suspended', 'Monthly',   1, 10.00, 0, '2099-01-01'),  -- option and choice deleted: query 5
 (14, 1, 6, 'Terminated','Monthly',   1, 80.00, 0, '2099-01-01'),
 (15, 1, 1, 'Active',    'Free Account', 1, 0.00, 0, '2099-01-01'),
 (16, 1, 1, 'Suspended', 'Annually',  1, 100.00, 0, '2099-01-01'), -- 20 GB, free annually: counted in query 2
 (17, 2, 1, 'Active',    'Annually',  1, 95.00, 0, '2099-01-01'),  -- 20 GB in EUR: not the USD row
 (18, 1, 1, 'Active',    'Monthly',   1, 18.00, 0, '2099-01-01');  -- 20 GB billed monthly: 10 + 8
INSERT INTO tblhosting VALUES
 (19, 2, 1, 'Active',    'Monthly',   1, 10.00, 0, '2099-01-01'),  -- EUR client: 10.00 is the USD price, not theirs
 (20, 1, 1, 'Active',    'Annually',  1, 100.00, 0, '2099-01-01'), -- 20 GB, free annually: counted in query 2
 (21, 1, 1, 'Active',    'Monthly',   1, 13.00, 0, '2099-01-01');  -- extra IPs are for VPS, not Shared: query 5

INSERT INTO tblhostingconfigoptions (relid, configid, optionid, qty) VALUES
 (1, 1, 11, 0), (1, 2, 20, 1), (2, 1, 11, 0), (3, 1, 11, 0), (4, 1, 11, 0), (5, 1, 11, 0), (6, 1, 11, 0),
 (7, 1, 10, 0), (7, 2, 20, 0), (8, 3, 30, 4), (9, 3, 30, 2), (10, 3, 30, 0), (11, 3, 30, 5),
 (12, 1, 11, 0), (12, 2, 20, 0), (12, 3, 30, 1),   -- backup set to No is not listed
 (13, 99, 990, 0), (13, 1, 19, 0), (13, 2, 11, 1), -- option gone, choice gone, choice of another option
 (14, 1, 11, 0), (15, 1, 11, 0), (16, 1, 12, 0), (17, 1, 12, 0), (18, 1, 12, 0),
 (19, 1, 11, 0), (20, 1, 12, 0), (21, 3, 30, 1);
