-- Synthetic data only: the few WHMCS columns these queries read. Unpaid orders are dated relative to today, like query 5.
CREATE TABLE tblclients (id INT PRIMARY KEY, currency INT);
CREATE TABLE tblcurrencies (id INT PRIMARY KEY, code VARCHAR(10));
CREATE TABLE tblproducts (id INT PRIMARY KEY, name VARCHAR(100));
CREATE TABLE tblpricing (type VARCHAR(20), relid INT, currency INT, monthly DECIMAL(16,2), quarterly DECIMAL(16,2), semiannually DECIMAL(16,2), annually DECIMAL(16,2), biennially DECIMAL(16,2), triennially DECIMAL(16,2));
CREATE TABLE tblhosting (id INT PRIMARY KEY, userid INT, packageid INT, domain VARCHAR(100), domainstatus VARCHAR(20), billingcycle VARCHAR(20), qty INT, amount DECIMAL(16,2), nextduedate DATE);
CREATE TABLE tbladdons (id INT PRIMARY KEY, name VARCHAR(100));
CREATE TABLE tblhostingaddons (id INT PRIMARY KEY, userid INT, hostingid INT, addonid INT, name VARCHAR(100), status VARCHAR(20));
CREATE TABLE tblorders (id INT PRIMARY KEY, invoiceid INT);
CREATE TABLE tblinvoices (id INT PRIMARY KEY, status VARCHAR(20));
CREATE TABLE tblupgrades (id INT PRIMARY KEY, orderid INT, type ENUM('service','addon','package','configoptions'), date DATE, relid INT, originalvalue TEXT, newvalue TEXT, amount DECIMAL(16,2), status ENUM('Pending','Completed'), paid ENUM('Y','N'));
CREATE TABLE tblactivitylog (id INT PRIMARY KEY, date DATETIME, description TEXT);

INSERT INTO tblcurrencies VALUES (1, 'USD'), (2, 'EUR');
INSERT INTO tblclients VALUES (1, 1), (2, 1), (3, 2);
INSERT INTO tblproducts VALUES (1, 'Starter'), (2, 'Business'), (3, 'Agency'), (4, 'Starter 2026');
INSERT INTO tblpricing VALUES
 ('product', 1, 1,  5, 14, 27,  50,  90, 130), ('product', 1, 2,  6, 16, 30,  55, 100, 145),
 ('product', 2, 1, 10, 28, 54, 100, 180, 260), ('product', 2, 2, 12, 33, 63, 120, 210, 300),
 ('product', 3, 1, 30, 85, 160, -1, 550, 800), ('product', 3, 2, 35, 99, 190, 350, 640, 930),
 ('product', 4, 1,  5, 15, 29,  60,  95, 135), -- same monthly price as Starter
 ('addon',   1, 1, 99, 99, 99,  99,  99,  99); -- an add-on with the ID of a product: never a product price

INSERT INTO tblhosting VALUES
 (1,  1, 1, 'paidstuck.example',    'Active',     'Monthly',       1,  5, '2027-01-01'), -- paid, upgrade still Pending: query 1
 (2,  1, 2, 'recordstuck.example',  'Active',     'Semi-Annually', 1, 54, '2027-01-02'), -- moved by hand, record still Pending: query 1, already_there = yes
 (3,  1, 2, 'cyclestuck.example',   'Suspended',  'Monthly',       1, 10, '2027-01-03'), -- same product, paid to go annual, still monthly: query 1
 (4,  1, 1, 'gonestuck.example',    'Terminated', 'Monthly',       1,  5, '2027-01-04'), -- paid and Pending, service closed: ignored
 (5,  1, 1, 'optionstuck.example',  'Active',     'Monthly',       1,  5, '2027-01-05'), -- paid configurable option still Pending: query 1
 (6,  1, 1, 'backagain.example',    'Active',     'Monthly',       1,  5, '2027-01-06'), -- completed, on the old product: query 2
 (7,  1, 1, 'twosteps.example',     'Active',     'Monthly',       1,  5, '2027-01-07'), -- went up and later ordered the way back: ignored
 (8,  1, 3, 'movedon.example',      'Active',     'Monthly',       1, 30, '2027-01-08'), -- completed, then moved by hand to a third product: ignored
 (9,  1, 2, 'cycleonly.example',    'Active',     'Monthly',       1, 10, '2027-01-09'), -- same product, other cycle, completed: ignored
 (10, 1, 1, 'closedback.example',   'Cancelled',  'Monthly',       1,  5, '2027-01-10'), -- on the old product but closed: ignored
 (11, 1, 2, 'oldprice.example',     'Active',     'Monthly',       1,  5, '2027-02-01'), -- on Business at the Starter price: query 4
 (12, 3, 2, 'oldpriceeur.example',  'Suspended',  'Annually',      2, 110, '2027-01-15'), -- two units, EUR, still 2 x 55: query 4
 (13, 1, 1, 'overcharged.example',  'Active',     'Quarterly',     0, 28, '2027-03-01'), -- downgraded, still pays the Business price: query 4
 (14, 1, 2, 'healthy.example',      'Active',     'Monthly',       1, 10, '2027-01-11'), -- upgraded, paid, right price: ignored
 (15, 1, 4, 'sameprice.example',    'Active',     'Monthly',       1,  5, '2027-01-12'), -- both products cost the same: ignored
 (16, 1, 3, 'nocycle.example',      'Active',     'Annually',      1, 100, '2027-01-13'), -- Agency is not sold annually, no price to compare: ignored
 (17, 1, 2, 'closedcheap.example',  'Terminated', 'Monthly',       1,  5, '2027-01-14'), -- old price but closed: ignored
 (18, 2, 1, 'waiting.example',      'Active',     'Monthly',       1,  5, '2027-01-16'), -- ordered 30 days ago, unpaid: query 5
 (19, 2, 1, 'sevendays.example',    'Active',     'Monthly',       1,  5, '2027-01-17'), -- exactly 7 days, invoice cancelled: query 5
 (20, 2, 1, 'sixdays.example',      'Active',     'Monthly',       1,  5, '2027-01-18'), -- 6 days: ignored
 (21, 2, 1, 'noinvoice.example',    'Suspended',  'Monthly',       1,  5, '2027-01-19'), -- order without an invoice: query 5
 (22, 2, 1, 'closedwait.example',   'Cancelled',  'Monthly',       1,  5, '2027-01-20'), -- closed while waiting: ignored
 (23, 2, 2, 'neverpaid.example',    'Active',     'Monthly',       1, 10, '2027-01-21'), -- applied, invoice still open: query 6
 (24, 2, 2, 'invoicegone.example',  'Suspended',  'Monthly',       1, 10, '2027-01-22'), -- applied, invoice deleted: query 6
 (25, 2, 2, 'freemove.example',     'Active',     'Monthly',       1, 10, '2027-01-23'), -- applied, cost nothing: ignored
 (26, 2, 2, 'paidlater.example',    'Active',     'Monthly',       1, 10, '2027-01-24'), -- paid = N but the invoice is Paid: ignored
 (27, 2, 2, 'closedunpaid.example', 'Terminated', 'Monthly',       1, 10, '2027-01-25'), -- never paid, closed: ignored
 (28, 2, 1, 'refused.example',      'Active',     'Monthly',       1,  5, '2027-01-26'), -- two refusals after an old success: query 3
 (29, 2, 1, 'refusedonce.example',  'Active',     'Monthly',       1,  5, '2027-01-27'), -- refused, then done: ignored
 (30, 2, 1, 'refusedgone.example',  'Terminated', 'Monthly',       1,  5, '2027-01-28'), -- refused, closed: ignored
 (31, 1, 3, 'thirdproduct.example', 'Active',     'Monthly',       1,  5, '2027-01-29'), -- upgraded to Business, then moved by hand to Agency at 5.00: ignored
 (32, 1, 2, 'addonprice.example',   'Active',     'Monthly',       1, 99, '2027-01-30'), -- a custom price that equals an add-on's price: ignored
 (33, 1, 2, 'eurprice.example',     'Active',     'Monthly',       1,  6, '2027-01-31'); -- USD client paying what Starter costs in EUR: ignored

INSERT INTO tbladdons VALUES (1, 'Backup');
INSERT INTO tblhostingaddons VALUES
 (4,  2, 14, 1, '',         'Active'),     -- same number as closed service 4. Paid, still Pending: query 1. Refused by its module: query 3
 (22, 2, 14, 0, 'Extra IP', 'Active'),     -- same number as closed service 22. Unpaid for 40 days: query 5
 (5,  2, 14, 1, 'Nightly copy', 'Active'), -- has its own name, shown instead of Backup. Paid, still Pending: query 1
 (6,  2, 14, 1, '',         'Active'),     -- unpaid for 50 days, order deleted: query 5
 (7,  2, 14, 1, 'Weekly copy', 'Active'),  -- applied, never paid, order deleted: query 6
 (27, 2, 14, 1, '',         'Active');     -- same number as closed service 27. Applied, never paid: query 6

INSERT INTO tblinvoices VALUES (101, 'Paid'), (102, 'Paid'), (103, 'Unpaid'), (104, 'Cancelled'), (105, 'Unpaid');
INSERT INTO tblorders VALUES (201, 101), (202, 102), (203, 103), (204, 104), (205, 105), (206, 999), (207, 0);

INSERT INTO tblupgrades VALUES
 (1,  201, 'package',       '2026-01-10', 1,  '1',    '2,monthly',      5,  'Pending',   'N'), -- invoice Paid, flag not updated
 (2,  0,   'package',       '2026-01-11', 2,  '1',    '2,semiannually', 0,  'Pending',   'Y'),
 (3,  202, 'package',       '2026-01-09', 3,  '2',    '2,annually',     90, 'Pending',   'Y'),
 (4,  202, 'package',       '2026-01-12', 4,  '1',    '2,monthly',      5,  'Pending',   'Y'),
 (5,  202, 'configoptions', '2026-01-13', 5,  '8=>0', '1',              9,  'Pending',   'Y'),
 (6,  202, 'addon',         '2026-01-13', 4,  '1',    '2',              3,  'Pending',   'Y'),
 (7,  202, 'package',       '2026-01-14', 6,  '1',    '2,monthly',      5,  'Completed', 'Y'),
 (8,  202, 'package',       '2026-01-14', 7,  '1',    '2,monthly',      5,  'Completed', 'Y'),
 (9,  0,   'package',       '2026-02-14', 7,  '2',    '1,monthly',      0,  'Completed', 'Y'),
 (10, 202, 'package',       '2026-01-15', 8,  '1',    '2,monthly',      5,  'Completed', 'Y'),
 (11, 202, 'package',       '2026-01-15', 9,  '2',    '2,annually',     90, 'Completed', 'Y'),
 (12, 202, 'package',       '2026-01-15', 10, '1',    '2,monthly',      5,  'Completed', 'Y'),
 (13, 202, 'package',       '2026-01-16', 11, '1',    '2,monthly',      5,  'Completed', 'Y'),
 (14, 202, 'package',       '2026-01-17', 12, '1',    '2,annually',     65, 'Completed', 'Y'),
 (15, 0,   'package',       '2026-01-18', 13, '2',    '1,quarterly',    0,  'Completed', 'Y'),
 (16, 202, 'package',       '2026-01-19', 14, '1',    '2,monthly',      5,  'Completed', 'Y'),
 (17, 202, 'package',       '2026-01-19', 15, '1',    '4,monthly',      0,  'Completed', 'Y'),
 (18, 202, 'package',       '2026-01-19', 16, '2',    '3,annually',     9,  'Completed', 'Y'),
 (19, 202, 'package',       '2026-01-19', 17, '1',    '2,monthly',      5,  'Completed', 'Y'),
 (20, 203, 'package',       CURDATE() - INTERVAL 30 DAY, 18, '1', '2,monthly', 5, 'Pending', 'N'),
 (21, 204, 'package',       CURDATE() - INTERVAL 7 DAY,  19, '1', '2,monthly', 5, 'Pending', 'N'),
 (22, 203, 'package',       CURDATE() - INTERVAL 6 DAY,  20, '1', '2,monthly', 5, 'Pending', 'N'),
 (23, 207, 'configoptions', CURDATE() - INTERVAL 20 DAY, 21, '8=>0', '1',     9, 'Pending', 'N'),
 (24, 203, 'package',       CURDATE() - INTERVAL 30 DAY, 22, '1', '2,monthly', 5, 'Pending', 'N'),
 (25, 203, 'addon',         CURDATE() - INTERVAL 40 DAY, 22, '1', '2',         3, 'Pending', 'N'),
 (26, 205, 'package',       '2026-03-01', 23, '1',    '2,monthly',      5,  'Completed', 'N'),
 (27, 206, 'package',       '2026-03-05', 24, '1',    '2,monthly',      4,  'Completed', 'N'),
 (28, 0,   'package',       '2026-03-06', 25, '1',    '2,monthly',      0,  'Completed', 'N'),
 (29, 201, 'package',       '2026-03-07', 26, '1',    '2,monthly',      5,  'Completed', 'N'),
 (30, 205, 'package',       '2026-03-08', 27, '1',    '2,monthly',      5,  'Completed', 'N'),
 (31, 207, 'addon',         '2026-03-02', 27, '1',    '2',              3,  'Completed', 'N'),
 (32, 203, 'package',       CURDATE() - INTERVAL 2 DAY, 6, '1', '3,monthly', 5, 'Pending', 'N'), -- a newer order still waiting does not hide query 2
 (33, 202, 'configoptions', '2026-04-01', 6,  '8=>0', '1',              9,  'Completed', 'Y'), -- nor does a newer option upgrade
 (34, 202, 'addon',         '2026-01-13', 5,  '1',    '2',              3,  'Pending',   'Y'),
 (35, 0,   'addon',         CURDATE() - INTERVAL 50 DAY, 6, '1', '2',      3,  'Pending',   'N'),
 (36, 0,   'addon',         '2026-03-03', 7,  '1',    '2',              3,  'Completed', 'N'),
 (40, 202, 'configoptions', '2026-04-02', 11, '8=>0', '1',            9,  'Completed', 'Y'), -- a newer option upgrade does not hide query 4
 (41, 203, 'package',    CURDATE() - INTERVAL 2 DAY, 11, '2', '3,monthly', 5, 'Pending', 'N'), -- nor does a newer order still waiting
 (37, 202, 'package',       '2026-01-20', 31, '1',    '2,monthly',      5,  'Completed', 'Y'),
 (38, 202, 'package',       '2026-01-20', 32, '1',    '2,monthly',      5,  'Completed', 'Y'),
 (39, 202, 'package',       '2026-01-20', 33, '1',    '2,monthly',      5,  'Completed', 'Y'),
 (0,  202, 'package',       '2025-06-01', 11, '3',    '1,monthly',      0,  'Completed', 'Y'); -- service 11 came down from Agency first: only the latest counts

INSERT INTO tblactivitylog VALUES
 (1,  '2026-01-01 09:00:00', 'Module Change Package Successful - Service ID: 28'),
 (2,  '2026-01-02 09:00:00', 'Module Change Package Failed - Service ID: 28 - Error: Could not connect'),
 (3,  '2026-01-03 09:00:00', 'Module Change Package Failed - Service ID: 28 - Error: Sorry, the user refused does not exist'),
 (4,  '2026-01-04 09:00:00', 'Module Change Package Failed - Service ID: 29 - Error: Could not connect'),
 (5,  '2026-01-05 09:00:00', 'Module Change Package Successful - Service ID: 29'),
 (6,  '2026-01-06 09:00:00', 'Module Change Package Failed - Service ID: 30 - Error: Could not connect'),
 (7,  '2026-01-07 09:00:00', 'Module Change Package Failed - Addon ID: 4 - Error: Not supported'),
 (8,  '2026-01-08 09:00:00', 'Module Change Password Failed - Service ID: 14 - Error: Could not connect'),
 (9,  '2026-01-09 09:00:00', 'Module Change Package Failed - Addon ID: 22 - Error: Could not connect'),
 (11, '2026-01-11 09:00:00', 'Module Change Password Failed - Service ID: 28 - Error: Could not connect'), -- a later password error is another problem
 (10, '2026-01-10 09:00:00', 'Module Change Package Successful - Addon ID: 22'); -- refused, then done: ignored
