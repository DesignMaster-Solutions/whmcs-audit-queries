-- Synthetic data only: the few WHMCS columns these queries read.
CREATE TABLE tblcurrencies (id INT PRIMARY KEY, code VARCHAR(5), `default` INT);
CREATE TABLE tblproductgroups (id INT PRIMARY KEY, name VARCHAR(50), hidden INT, disabledgateways TEXT);
CREATE TABLE tblproducts (id INT PRIMARY KEY, gid INT, name VARCHAR(50), paytype VARCHAR(20), hidden INT, retired INT, stockcontrol INT, qty INT);
CREATE TABLE tblbundles (id INT PRIMARY KEY, gid INT, showgroup INT);
CREATE TABLE tbladdons (id INT PRIMARY KEY, name VARCHAR(50), packages TEXT, billingcycle VARCHAR(20), showorder INT, hidden INT, retired INT);
CREATE TABLE tblproduct_upgrade_products (product_id INT, upgrade_product_id INT);
CREATE TABLE tblpaymentgateways (gateway VARCHAR(50), setting VARCHAR(50), value TEXT);
CREATE TABLE tblhosting (id INT PRIMARY KEY AUTO_INCREMENT, packageid INT, domainstatus VARCHAR(20), regdate DATE);
CREATE TABLE tblhostingaddons (id INT PRIMARY KEY AUTO_INCREMENT, addonid INT, status VARCHAR(20));
CREATE TABLE tblpricing (type VARCHAR(20), relid INT, currency INT, monthly DECIMAL(16,2), quarterly DECIMAL(16,2),
  semiannually DECIMAL(16,2), annually DECIMAL(16,2), biennially DECIMAL(16,2), triennially DECIMAL(16,2));

INSERT INTO tblcurrencies VALUES (1, 'USD', 1), (2, 'EUR', 0);

INSERT INTO tblpaymentgateways VALUES
 ('stripe', 'visible', 'on'), ('stripe', 'name', 'Card'),
 ('paypal', 'visible', 'on'), ('paypal', 'name', 'PayPal'),
 ('banktransfer', 'visible', ''), ('banktransfer', 'name', 'on');  -- not on the order form, and named "on"

INSERT INTO tblproductgroups VALUES
 (1, 'Hosting',     0, 'paypal'),               -- card only
 (2, 'Servers',     0, 'stripe'),               -- PayPal only: no method in common with Hosting
 (3, 'Domains Pro', 0, ''),                     -- everything: fine with both
 (4, 'Consulting',  0, 'stripe,paypal'),        -- only the bank transfer nobody sees: no method at all
 (5, 'Old Store',   1, 'stripe'),               -- hidden group with a visible product: query 1
 (6, 'Email',       0, 'stripe'),               -- every product hidden or retired: query 4
 (7, 'Backup',      0, ''),                     -- no product: query 4
 (8, 'Combos',      0, ''),                     -- only a bundle: healthy
 (9, 'Security',    0, 'stripe'),               -- only a bundle not shown in the group: query 4; nothing to buy, so not in query 6
 (10, 'Attic',      1, ''),                     -- hidden and empty: on purpose
 (12, 'Themes',     0, 'paypal'),               -- card only: no method in common with Servers
 (11, 'Licenses',   0, NULL);                   -- NULL means nothing disabled

INSERT INTO tblbundles VALUES (1, 8, 1), (2, 9, 0);

INSERT INTO tblproducts VALUES
 (1,  1, 'Shared Basic',  'recurring', 0, 0, 0,  0),  -- qty 0 without Stock Control: healthy
 (2,  1, 'Shared Plus',   'recurring', 0, 0, 1,  0),  -- sold out: query 2
 (3,  1, 'Shared Pro',    'recurring', 0, 0, 1, -1),  -- below zero: query 2
 (4,  1, 'Shared Max',    'recurring', 0, 0, 1,  1),  -- one left: healthy
 (5,  1, 'Shared Old',    'recurring', 0, 1, 1,  0),  -- retired
 (6,  1, 'Shared Secret', 'recurring', 1, 0, 1,  0),  -- hidden on purpose
 (7,  2, 'VPS Small',     'recurring', 0, 0, 0,  0),  -- every cycle off: query 3
 (8,  2, 'VPS Medium',    'recurring', 0, 0, 0,  0),  -- priced only in EUR: query 3
 (9,  2, 'VPS Large',     'recurring', 0, 0, 0,  0),  -- only the triennial price is on: healthy
 (10, 2, 'Rack Setup',    'onetime',   0, 0, 0,  0),  -- the one price is off, unused cycles at 0.00: query 3
 (11, 2, 'Migration',     'onetime',   0, 0, 0,  0),  -- 0.00 is a price: healthy here
 (12, 3, 'Parking',       'free',      0, 0, 0,  0),  -- Free with no price: healthy
 (13, 4, 'Audit Hour',    'onetime',   0, 0, 0,  0),
 (14, 5, 'Reseller 1',    'recurring', 0, 0, 1,  0),  -- hidden group: query 1 only
 (15, 5, 'Reseller 2',    'recurring', 0, 0, 0,  0),  -- hidden group and no price: query 1 only
 (16, 5, 'Reseller 3',    'recurring', 1, 0, 0,  0),  -- hidden too
 (17, 5, 'Reseller 4',    'recurring', 0, 1, 0,  0),  -- retired
 (18, 6, 'Mail Basic',    'recurring', 1, 0, 0,  0),
 (19, 6, 'Mail Plus',     'recurring', 1, 1, 0,  0),
 (20, 6, 'Mail Pro',      'recurring', 0, 1, 0,  0),
 (21, 11, 'License',      'recurring', 0, 0, 0,  0),
 (22, 2, 'VPS Hidden',    'recurring', 1, 0, 0,  0),  -- no price, hidden
 (23, 2, 'VPS Retired',   'recurring', 0, 1, 0,  0);  -- no price, retired

INSERT INTO tblpricing VALUES
 ('product', 1, 1, 5, -1, -1, 50, -1, -1),
 ('product', 2, 1, 9, -1, -1, 90, -1, -1),
 ('product', 3, 1, 12, -1, -1, -1, -1, -1),
 ('product', 4, 1, -1, 0, -1, -1, -1, -1),
 ('product', 7, 1, -1, -1, -1, -1, -1, -1), ('product', 7, 2, 20, -1, -1, -1, -1, -1),
 ('addon',   7, 1, 3, -1, -1, -1, -1, -1),
 ('product', 8, 2, 30, -1, -1, -1, -1, -1), ('addon', 8, 1, 3, 9, 18, 36, 72, 108),
 ('product', 9, 1, -1, -1, -1, -1, -1, 0),
 ('product', 10, 1, -1, 0, 0, 0, 0, 0),
 ('product', 11, 1, 0, -1, -1, -1, -1, -1),
 ('product', 13, 1, 80, 0, 0, 0, 0, 0),
 ('product', 14, 1, 25, -1, -1, -1, -1, -1),
 ('product', 21, 1, -1, -1, 0, -1, -1, -1);
-- One product per single cycle at 0.00: free is still a price, so each one keeps the product orderable.
INSERT INTO tblproducts VALUES (24, 11, 'License 1y', 'recurring', 0, 0, 0, 0), (25, 11, 'License 2y', 'recurring', 0, 0, 0, 0), (26, 12, 'Theme', 'free', 0, 0, 0, 0);
INSERT INTO tblpricing VALUES ('product', 24, 1, -1, -1, -1, 0, -1, -1), ('product', 25, 1, -1, -1, -1, -1, 0, -1);

INSERT INTO tbladdons VALUES
 (1, 'Extra IP',      '1,2,3',  'Monthly',   1, 0, 0),  -- healthy
 (2, 'Extra Disk',    '',       'Monthly',   1, 0, 0),  -- query 5: nothing selected
 (3, 'Extra CPU',     NULL,     'recurring', 2, 0, 0),  -- query 5: same, saved as NULL
 (4, 'Old Backup',    ',5,99,', 'Annually',  1, 0, 0),  -- query 5: one retired, one deleted
 (5, 'Setup Help',    '5,16',   'One Time',  1, 0, 0),  -- a hidden product still sells by link: healthy
 (6, 'Staff Only',    '',       'Monthly',   0, 0, 0),  -- Show on Order off
 (7, 'Hidden Add-on', '',       'Monthly',   1, 1, 0),
 (8, 'Retired Add-on','',       'Monthly',   1, 0, 1),
 (9, 'Commas',        ',',      'Monthly',   1, 0, 0);  -- query 5: nothing selected
INSERT INTO tblhostingaddons (addonid, status) VALUES (4, 'Active'), (4, 'Active'), (4, 'Cancelled'), (2, 'Terminated'), (1, 'Active');

INSERT INTO tblproduct_upgrade_products VALUES
 (1, 2), (1, 5),            -- one live option: healthy
 (3, 5), (3, 99), (3, 3),   -- retired, deleted, and itself: query 7
 (4, 5),                    -- no active client
 (14, 6),                   -- hidden but not retired: healthy
 (2, 98),                   -- deleted: query 7
 (15, 17), (15, 17),        -- the same option saved twice: query 7, counted once
 (7, 7);                    -- only itself: no option listed

INSERT INTO tblhosting (packageid, domainstatus, regdate) VALUES
 (1, 'Active', '2026-01-10'), (2, 'Active', '2026-02-01'), (2, 'Cancelled', '2026-03-05'),
 (3, 'Active', '2025-11-20'), (3, 'Active', '2025-12-01'), (3, 'Suspended', '2025-12-02'),
 (4, 'Cancelled', '2025-06-01'), (7, 'Active', '2025-06-01'),
 (14, 'Active', '2024-05-05'), (15, 'Active', '2024-05-06'), (15, 'Active', '2024-05-07'), (15, 'Active', '2024-05-07'), (15, 'Terminated', '2024-05-08');
