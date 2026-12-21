-- Synthetic data only: the few WHMCS columns these queries read.
CREATE TABLE tblcurrencies (id INT PRIMARY KEY, code VARCHAR(5), `default` INT);
CREATE TABLE tblproducts (id INT PRIMARY KEY, name VARCHAR(100), paytype VARCHAR(20), retired INT);
CREATE TABLE tbladdons (id INT PRIMARY KEY, name VARCHAR(100), billingcycle VARCHAR(30), retired INT);
CREATE TABLE tbldomainpricing (id INT PRIMARY KEY, extension VARCHAR(20));
CREATE TABLE tblpricing (id INT PRIMARY KEY AUTO_INCREMENT, type VARCHAR(20), relid INT, currency INT,
  monthly DECIMAL(16,2), quarterly DECIMAL(16,2), semiannually DECIMAL(16,2), annually DECIMAL(16,2), biennially DECIMAL(16,2), triennially DECIMAL(16,2));

INSERT INTO tblcurrencies VALUES (1, 'USD', 1), (2, 'EUR', 0), (3, 'GBP', 0);

INSERT INTO tblproducts VALUES
 (1, 'Shared Plus', 'recurring', 0),  -- priced in all three: healthy
 (2, 'VPS Small',   'recurring', 0),  -- no GBP row: query 1; EUR annually off and triennially 0.00: query 2
 (3, 'Trial',       'free',      0),  -- Free: left out everywhere
 (4, 'Old Plan',    'recurring', 1),  -- retired, no EUR/GBP: left out
 (5, 'Setup Help',  'onetime',   0),  -- one-time: only Monthly compared, so EUR quarterly -1 is not reported
 (6, 'Migration',   'onetime',   0),  -- one-time, 50.00 in USD and 0.00 in EUR: query 2 free_here Monthly
 (7, 'Dedicated',   'recurring', 0);  -- default currency disables quarterly, EUR too: healthy

INSERT INTO tbladdons VALUES
 (1, 'Backups',   'Monthly',      0),  -- no EUR row: query 1
 (2, 'Free DNS',  'Free',         0),  -- Free: left out
 (3, 'Free Mail', 'Free Account', 0),  -- Free Account: left out
 (4, 'SSL',       'Annually',     0),  -- priced in all three: healthy
 (5, 'Old Tool',  'Monthly',      1);  -- retired: left out

INSERT INTO tbldomainpricing VALUES (1, '.com'), (2, '.net'), (3, '.io');

INSERT INTO tblpricing (type, relid, currency, monthly, quarterly, semiannually, annually, biennially, triennially) VALUES
 ('product', 1, 1, 10.00, 30.00, 60.00, 120.00, 240.00, 360.00),
 ('product', 1, 2,  9.00, 27.00, 54.00, 108.00, 216.00, 324.00),
 ('product', 1, 3,  8.00, 24.00, 48.00,  96.00, 192.00, 288.00),
 ('product', 2, 1, 20.00, 60.00,120.00, 240.00, 480.00, 720.00),
 ('product', 2, 2, 18.00, 54.00,108.00,  -1.00, 432.00,   0.00),
 ('product', 3, 1,  0.00,  0.00,  0.00,   0.00,   0.00,   0.00),
 ('product', 4, 1,  5.00, 15.00, 30.00,  60.00, 120.00, 180.00),
 ('product', 5, 1, 25.00,  0.00,  0.00,   0.00,   0.00,   0.00),
 ('product', 5, 2, 23.00, -1.00, -1.00,  -1.00,  -1.00,  -1.00),
 ('product', 5, 3, 20.00,  0.00,  0.00,   0.00,   0.00,   0.00),
 ('product', 6, 1, 50.00,  0.00,  0.00,   0.00,   0.00,   0.00),
 ('product', 6, 2,  0.00,  0.00,  0.00,   0.00,   0.00,   0.00),
 ('product', 6, 3, 40.00,  0.00,  0.00,   0.00,   0.00,   0.00),
 ('product', 7, 1, 90.00, -1.00,500.00,1000.00,  -1.00,  -1.00),
 ('product', 7, 2, 85.00, -1.00,470.00, 940.00,  -1.00,  -1.00),
 ('product', 7, 3, 75.00, -1.00,420.00, 840.00,  -1.00,  -1.00),
 ('addon',   1, 1,  3.00,  9.00, 18.00,  36.00,  72.00, 108.00),
 ('addon',   1, 3,  2.50,  7.50, 15.00,  30.00,  60.00,  90.00),
 ('addon',   4, 1, 10.00, -1.00, -1.00, 50.00,  -1.00,  -1.00),
 ('addon',   4, 2,  9.00, -1.00, -1.00, 45.00,  -1.00,  -1.00),
 ('addon',   4, 3,  8.00, -1.00, -1.00, 40.00,  -1.00,  -1.00),
 ('domainregister', 1, 1, 12.00, 24.00, 36.00, 48.00, 60.00, 72.00),
 ('domainrenew',    1, 1, 14.00, 28.00, 42.00, 56.00, 70.00, 84.00),
 ('domainregister', 1, 2, 11.00, 22.00, 33.00, 44.00, 55.00, 66.00),
 ('domainrenew',    1, 2, 13.00, 26.00, 39.00, 52.00, 65.00, 78.00),
 ('domainregister', 1, 3, 10.00, 20.00, 30.00, 40.00, 50.00, 60.00),
 ('domainrenew',    1, 3, 12.00, 24.00, 36.00, 48.00, 60.00, 72.00),
 ('domainregister', 2, 1, 13.00, 26.00, 39.00, 52.00, 65.00, 78.00),
 ('domainrenew',    2, 1, 15.00, 30.00, 45.00, 60.00, 75.00, 90.00),
 ('domainregister', 2, 2, 12.00, 24.00, 36.00, 48.00, 60.00, 72.00),
 ('domainregister', 2, 3, 11.00, 22.00, 33.00, 44.00, 55.00, 66.00),
 ('domainrenew',    2, 3, 13.00, 26.00, 39.00, 52.00, 65.00, 78.00),
 ('domainregister', 3, 1, 40.00, 80.00,120.00,160.00,200.00,240.00),
 ('domainrenew',    3, 1, 45.00, 90.00,135.00,180.00,225.00,270.00);
-- Products 2 (EUR only) and 4 (USD only) and addon 1 (no EUR) miss rows on purpose; product 3 has only USD and is Free.
-- .net has no EUR renew price; .io has nothing in EUR or GBP.
