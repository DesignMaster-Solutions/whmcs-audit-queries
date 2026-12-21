-- Synthetic data only: the few WHMCS columns these queries read. In tblpricing, -1 = cycle not sold.
CREATE TABLE tblcurrencies (id INT PRIMARY KEY, code VARCHAR(5));
CREATE TABLE tblclientgroups (id INT PRIMARY KEY, discountpercent DECIMAL(10,2));
CREATE TABLE tblclients (id INT PRIMARY KEY, currency INT, groupid INT);
CREATE TABLE tblproducts (id INT PRIMARY KEY, name VARCHAR(50));
CREATE TABLE tbladdons (id INT PRIMARY KEY, name VARCHAR(50));
CREATE TABLE tblpromotions (id INT PRIMARY KEY, code VARCHAR(20), recurring INT);
CREATE TABLE tblpricing (id INT AUTO_INCREMENT PRIMARY KEY, type VARCHAR(20), currency INT, relid INT,
  monthly DECIMAL(16,2), quarterly DECIMAL(16,2), semiannually DECIMAL(16,2),
  annually DECIMAL(16,2), biennially DECIMAL(16,2), triennially DECIMAL(16,2));
CREATE TABLE tblhosting (id INT PRIMARY KEY, userid INT, packageid INT, billingcycle VARCHAR(20), qty INT UNSIGNED,
  amount DECIMAL(16,2), domainstatus VARCHAR(20), promoid INT);
CREATE TABLE tblhostingaddons (id INT PRIMARY KEY, hostingid INT, userid INT, addonid INT, billingcycle VARCHAR(20),
  recurring DECIMAL(16,2), status VARCHAR(20));

INSERT INTO tblcurrencies VALUES (1, 'USD'), (2, 'BRL');
INSERT INTO tblclientgroups VALUES (1, 0), (2, 10);
INSERT INTO tblclients VALUES (1, 1, 0), (2, 1, 1), (3, 2, 0), (4, 1, 2); -- 3 pays in BRL, 4 has a 10% group discount
INSERT INTO tblproducts VALUES (1, 'Basic'), (2, 'Seats'), (3, 'Basic'); -- 1 and 3: same name in two product groups
INSERT INTO tbladdons VALUES (1, 'Backup');
INSERT INTO tblpromotions VALUES (1, 'FIRSTMONTH', 0), (2, 'FOREVER10', 1);
INSERT INTO tblpricing (type, currency, relid, monthly, quarterly, semiannually, annually, biennially, triennially) VALUES
 ('product', 1, 1, 12, 34, -1, 120, -1, -1), ('product', 2, 1, 60, -1, -1, 600, -1, -1),
 ('product', 1, 2, 10, -1, -1, -1, -1, -1), ('product', 1, 3, 12, -1, -1, -1, -1, -1),
 ('addon', 1, 1, 5, -1, -1, 50, -1, -1), ('addon', 2, 1, 25, -1, -1, -1, -1, -1);

INSERT INTO tblhosting VALUES
 (1,  1, 1, 'Monthly',      1, 10.00, 'Active',     0), -- old price
 (2,  2, 1, 'Monthly',      1, 10.00, 'Active',     0), -- same old price: one line in query 2
 (3,  1, 1, 'Monthly',      1,  9.00, 'Active',     0), -- an older price: its own line
 (4,  1, 3, 'Monthly',      1, 10.00, 'Active',     0), -- same product name, other product: its own line
 (5,  3, 1, 'Monthly',      1, 50.00, 'Active',     0), -- BRL client, today 60 BRL
 (6,  1, 1, 'Monthly',      1, 10.00, 'Active',     1), -- the code only cut the first payment: still an old price
 (7,  1, 2, 'Monthly',      7, 63.00, 'Active',     0), -- 7 seats at 9, today 7 x 10 = 70
 (8,  1, 1, 'Annually',     1, 99.00, 'Active',     0), -- today 120
 (9,  1, 1, 'Monthly',      1, 10.80, 'Active',     2), -- recurring code: discount on purpose
 (10, 4, 1, 'Monthly',      1, 10.80, 'Active',     0), -- client group discount
 (11, 1, 1, 'Monthly',      1, 12.00, 'Active',     0), -- today's price
 (12, 1, 1, 'Monthly',      1, 11.99, 'Active',     0), -- one cent under: rounding
 (13, 1, 1, 'Monthly',      1, 10.00, 'Terminated', 0), -- not active
 (14, 1, 1, 'Free Account', 1,  0.00, 'Active',     0), -- free
 (15, 1, 1, 'One Time',     1,  5.00, 'Active',     0), -- nothing recurring
 (16, 1, 1, 'Biennially',   1, 80.00, 'Active',     0), -- cycle not sold any more: no price to compare with
 (17, 1, 2, 'Monthly',      7, 70.00, 'Active',     0), -- 7 seats at today's price
 (18, 1, 1, 'Monthly',      1, 10.00, 'Active',    99); -- code deleted since: its discount is unknown

INSERT INTO tblhostingaddons VALUES
 (1, 1,  1, 1, 'Monthly',      4.00, 'Active'),    -- today 5
 (2, 5,  3, 1, 'Monthly',     20.00, 'Active'),    -- BRL client, today 25 BRL
 (3, 1,  1, 1, 'Monthly',      5.00, 'Active'),    -- today's price
 (4, 1,  1, 1, 'Annually',    40.00, 'Cancelled'), -- not active
 (5, 10, 4, 1, 'Monthly',      4.50, 'Active'),    -- client group discount
 (6, 1,  1, 1, 'Free Account', 0.00, 'Active');    -- free
