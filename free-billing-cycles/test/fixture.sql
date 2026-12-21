-- Synthetic data only: the few WHMCS columns these queries read.
CREATE TABLE tblcurrencies (id INT PRIMARY KEY, code VARCHAR(5));
CREATE TABLE tblproducts (id INT PRIMARY KEY, name VARCHAR(100), paytype VARCHAR(20), hidden INT, retired INT);
CREATE TABLE tbladdons (id INT PRIMARY KEY, name VARCHAR(100), billingcycle VARCHAR(30), hidden INT, retired INT);
CREATE TABLE tblpricing (id INT PRIMARY KEY AUTO_INCREMENT, type VARCHAR(20), relid INT, currency INT,
  msetupfee DECIMAL(16,2), qsetupfee DECIMAL(16,2), ssetupfee DECIMAL(16,2), asetupfee DECIMAL(16,2), bsetupfee DECIMAL(16,2), tsetupfee DECIMAL(16,2),
  monthly DECIMAL(16,2), quarterly DECIMAL(16,2), semiannually DECIMAL(16,2), annually DECIMAL(16,2), biennially DECIMAL(16,2), triennially DECIMAL(16,2));

INSERT INTO tblcurrencies VALUES (1, 'USD'), (2, 'EUR');

INSERT INTO tblproducts VALUES
 (1, 'Shared Plus',  'recurring', 0, 0),  -- USD monthly left at 0.00: query 1; EUR fully priced: healthy
 (2, 'Promo Starter','recurring', 0, 0),  -- quarterly 0.00: query 1; annually 0.00 with a setup fee charges once: healthy
 (3, 'VPS Large',    'recurring', 1, 0),  -- hidden, triennially 0.00: query 1, listed last
 (4, 'VPS Small',    'recurring', 0, 0),  -- every cycle disabled (-1.00) except monthly: healthy
 (5, 'Trial',        'free',      0, 0),  -- set to Free: left out
 (6, 'Old Plan',     'recurring', 0, 1),  -- retired: left out
 (7, 'Setup Help',   'onetime',   0, 0),  -- one-time at 0.00: query 1 says onetime, never the other cycles
 (8, 'Migration',    'onetime',   0, 0),  -- one-time at 25.00, other cycles 0.00 but unused: healthy
 (9, 'Site Builder', 'recurring', 0, 0);  -- 0.00 monthly with a 15.00 setup fee: charges once, healthy

INSERT INTO tbladdons VALUES
 (1, 'Backups',      'Monthly',      0, 0),  -- monthly 0.00: query 2; annually 0.00 is not its cycle
 (2, 'SSL',          'Annually',     1, 0),  -- hidden, annually 0.00: query 2, listed after the visible ones; monthly 0.00 is not its cycle
 (3, 'Priority',     'recurring',    0, 0),  -- Recurring: every cycle checked, quarterly and semiannually 0.00
 (4, 'Free DNS',     'Free',         0, 0),  -- set to Free: left out
 (5, 'Free Mail',    'Free Account', 0, 0),  -- Free Account: left out
 (6, 'Install',      'One Time',     0, 0),  -- written with a space: still onetime, 0.00: query 2
 (7, 'IP',           'Semi-Annually',0, 0),  -- written with a dash, priced on its cycle: healthy
 (8, 'Staff Tool',   'Monthly',      1, 0),  -- hidden, 0.00: query 2, listed last
 (9, 'Retired Tool', 'Monthly',      0, 1),  -- retired: left out
 (10,'cPanel Setup', 'Monthly',      0, 0);  -- 0.00 monthly with a 5.00 setup fee: charges once, healthy

INSERT INTO tblpricing (type, relid, currency, msetupfee, qsetupfee, ssetupfee, asetupfee, bsetupfee, tsetupfee, monthly, quarterly, semiannually, annually, biennially, triennially) VALUES
 ('product', 1, 1, 0, 0, 0, 0, 0, 0,   0.00, 27.00, 54.00, 108.00, 216.00, 324.00),
 ('product', 1, 2, 0, 0, 0, 0, 0, 0,   8.00, 24.00, 48.00,  96.00, 192.00, 288.00),
 ('product', 2, 1, 0, 0, 0, 10, 0, 0,  5.00,  0.00, 30.00,   0.00, 120.00, 180.00),
 ('product', 3, 1, 0, 0, 0, 0, 0, 0,  40.00,120.00,240.00, 480.00, 960.00,   0.00),
 ('product', 4, 1, 0, 0, 0, 0, 0, 0,  10.00, -1.00, -1.00,  -1.00,  -1.00,  -1.00),
 ('product', 5, 1, 0, 0, 0, 0, 0, 0,   0.00,  0.00,  0.00,   0.00,   0.00,   0.00),
 ('product', 6, 1, 0, 0, 0, 0, 0, 0,   0.00,  0.00,  0.00,   0.00,   0.00,   0.00),
 ('product', 7, 1, 0, 0, 0, 0, 0, 0,   0.00,  0.00,  0.00,   0.00,   0.00,   0.00),
 ('product', 8, 1, 0, 0, 0, 0, 0, 0,  25.00,  0.00,  0.00,   0.00,   0.00,   0.00),
 ('product', 9, 1,15, 0, 0, 0, 0, 0,   0.00, 30.00, 60.00, 120.00, 240.00, 360.00),
 ('addon',   1, 1, 0, 0, 0, 0, 0, 0,   0.00,  3.00,  6.00,   0.00,  24.00,  36.00),
 ('addon',   2, 1, 0, 0, 0, 0, 0, 0,   0.00,  0.00,  0.00,   0.00,  -1.00,  -1.00),
 ('addon',   3, 1, 0, 0, 0, 0, 0, 0,   2.00,  0.00,  0.00,  20.00,  40.00,  60.00),
 ('addon',   4, 1, 0, 0, 0, 0, 0, 0,   0.00,  0.00,  0.00,   0.00,   0.00,   0.00),
 ('addon',   5, 1, 0, 0, 0, 0, 0, 0,   0.00,  0.00,  0.00,   0.00,   0.00,   0.00),
 ('addon',   6, 1, 0, 0, 0, 0, 0, 0,   0.00,  0.00,  0.00,   0.00,   0.00,   0.00),
 ('addon',   7, 1, 0, 0, 0, 0, 0, 0,   0.00,  0.00,  9.00,   0.00,   0.00,   0.00),
 ('addon',   8, 1, 0, 0, 0, 0, 0, 0,   0.00,  5.00, 10.00,  20.00,  40.00,  60.00),
 ('addon',   9, 1, 0, 0, 0, 0, 0, 0,   0.00,  0.00,  0.00,   0.00,   0.00,   0.00),
 ('addon',  10, 1, 5, 0, 0, 0, 0, 0,   0.00, -1.00, -1.00,  -1.00,  -1.00,  -1.00);
