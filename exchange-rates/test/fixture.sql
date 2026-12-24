-- Synthetic data only: the few WHMCS columns these queries read.
CREATE TABLE tblcurrencies (id INT PRIMARY KEY, code TEXT, rate DECIMAL(10,5), `default` INT);
CREATE TABLE tblconfiguration (setting VARCHAR(64), value TEXT);
CREATE TABLE tblactivitylog (id INT PRIMARY KEY AUTO_INCREMENT, date DATETIME, description TEXT);
CREATE TABLE tblclients (id INT PRIMARY KEY, currency INT);
CREATE TABLE tblproducts (id INT PRIMARY KEY, name TEXT, paytype VARCHAR(20), retired INT);
CREATE TABLE tbladdons (id INT PRIMARY KEY, name TEXT, retired INT);
CREATE TABLE tblproductconfigoptionssub (id INT PRIMARY KEY, optionname TEXT, hidden INT);
CREATE TABLE tbldomainpricing (id INT PRIMARY KEY, extension TEXT);
CREATE TABLE tblpricing (id INT PRIMARY KEY AUTO_INCREMENT, type VARCHAR(20), relid INT, currency INT, msetupfee DECIMAL(16,2) DEFAULT 0, tsetupfee DECIMAL(16,2) DEFAULT 0,
  monthly DECIMAL(16,2) DEFAULT -1, quarterly DECIMAL(16,2) DEFAULT -1, semiannually DECIMAL(16,2) DEFAULT -1, annually DECIMAL(16,2) DEFAULT -1, biennially DECIMAL(16,2) DEFAULT -1, triennially DECIMAL(16,2) DEFAULT -1);
CREATE TABLE tblhosting (id INT PRIMARY KEY, userid INT, packageid INT, domain TEXT, billingcycle TEXT, amount DECIMAL(16,2), domainstatus VARCHAR(20));
CREATE TABLE tbldomains (id INT PRIMARY KEY, userid INT, domain TEXT, registrationperiod INT, recurringamount DECIMAL(16,2), status VARCHAR(20));
CREATE TABLE tblaccounts (id INT PRIMARY KEY, userid INT, currency INT, gateway TEXT, date DATETIME, amountin DECIMAL(16,2), amountout DECIMAL(16,2), rate DECIMAL(16,5), invoiceid INT);
CREATE TABLE tblpaymentgateways (gateway TEXT, setting TEXT, value TEXT);

INSERT INTO tblcurrencies VALUES
 (1, 'USD', 1.00000, 1),
 (2, 'EUR', 0.90000, 0),  -- healthy
 (3, 'GBP', 1.00000, 0),  -- never given a rate: query 1
 (4, 'BRL', 5.00000, 0),  -- rate old: query 2
 (5, 'JPY', 0.00000, 0);  -- zero: query 1
INSERT INTO tblconfiguration VALUES ('CurrencyAutoUpdateExchangeRates', 'on'), ('CurrencyAutoUpdateProductPrices', 'zz');
INSERT INTO tblactivitylog (date, description) VALUES
 ('2026-12-01 09:00:00', 'Updated EUR Exchange Rate to 0.88000'),
 ('2026-12-10 09:00:00', 'Updated BRL Exchange Rate to 5.00000'),
 ('2026-12-13 12:00:00', 'Updated JPY Exchange Rate to 0.00000'),  -- exactly 7 days: not listed
 ('2026-12-20 09:00:00', 'Updated EUR Exchange Rate to 0.90000'),
 ('2026-12-20 09:00:00', 'Exchange Rate for GBP looked at'),       -- not an update
 ('2026-12-20 12:00:00', 'Client logged in');
INSERT INTO tblclients VALUES (1, 1), (2, 2), (3, 2), (4, 3), (5, 4);

INSERT INTO tblproducts VALUES
 (1, 'Shared',    'recurring', 0), (2, 'VPS',      'recurring', 0), (3, 'Reseller', 'recurring', 0),
 (4, 'Old Plan',  'recurring', 1),  -- retired
 (5, 'Setup',     'onetime',   0),  -- one-time: only Monthly counts
 (6, 'Trial',     'free',      0),  -- free
 (7, 'Tiny',      'recurring', 0),  -- 2 cents away: rounding
 (8, 'Edge',      'recurring', 0),  -- exactly 10%: not listed
 (9, 'Same',      'recurring', 0);  -- same number in both currencies
INSERT INTO tbladdons VALUES (1, 'Backup', 0), (2, 'Old Addon', 1);
INSERT INTO tblproductconfigoptionssub VALUES (1, '4 GB RAM', 0), (2, 'Hidden RAM', 1);
INSERT INTO tbldomainpricing VALUES (1, '.com'), (2, '.net'), (3, '.co.uk'), (4, '.free'), (5, '.org');

INSERT INTO tblpricing (type, relid, currency, monthly, quarterly, semiannually, annually, biennially, triennially) VALUES
 ('product', 1, 1,  10, 30, 60, 100, 200, 300),
 ('product', 1, 2,   9, 27, 54,  45, 180, 270),  -- Annually at half: query 3
 ('product', 1, 3,   2, -1, -1,  -1,  -1,  -1),  -- GBP has no rate: query 1 says it, not query 3
 ('product', 1, 5, 900, -1, -1,  -1,  -1,  -1),
 ('product', 2, 1,  20, -1, 100,  0,  -1,  -1),
 ('product', 2, 2,  22, 50, -1,   0,  -1,  -1),  -- Monthly 22%: query 3. The rest has one side off or free
 ('product', 2, 4, 108, -1, -1,   5,  -1,  -1),  -- 8%: fine
 ('product', 3, 1,  11, 31, 61, 101, 201, 301),
 ('product', 3, 4,  12, 33, 64, 105, 206, 307),  -- never converted: query 3, every cycle
 ('product', 4, 1,  10, -1, -1,  -1,  -1,  -1),
 ('product', 4, 2,  50, -1, -1,  -1,  -1,  -1),
 ('product', 5, 1,  50, 10, -1,  -1,  -1,  -1),
 ('product', 5, 2,  90, 99, -1,  -1,  -1,  -1),
 ('product', 6, 1,  10, -1, -1,  -1,  -1,  -1),
 ('product', 6, 2,  50, -1, -1,  -1,  -1,  -1),
 ('product', 7, 1, 0.10, -1, -1, -1,  -1,  -1),
 ('product', 7, 2, 0.07, -1, -1, -1,  -1,  -1),
 ('product', 8, 1, 100, -1, -1,  -1,  -1,  -1),
 ('product', 8, 2,  99, -1, -1,  -1,  -1,  -1),
 ('product', 9, 1,  15, 40, -1,  -1,  -1,  -1),
 ('product', 9, 2,  15,  0, -1,  -1,  -1,  -1),
 ('addon',   1, 1,   3, -1, -1,  -1,  -1,  -1),
 ('addon',   1, 2,   5, -1, -1,  -1,  -1,  -1),
 ('addon',   2, 1,   3, -1, -1,  -1,  -1,  -1),
 ('addon',   2, 2,   9, -1, -1,  -1,  -1,  -1),
 ('configoptions', 1, 1, 5, -1, -1, -1, -1, -1),
 ('configoptions', 1, 2, 2, -1, -1, -1, -1, -1),
 ('configoptions', 2, 1, 5, -1, -1, -1, -1, -1),
 ('configoptions', 2, 2, 2, -1, -1, -1, -1, -1);
UPDATE tblpricing SET tsetupfee = 50 WHERE type = 'product' AND relid = 1 AND currency = 2;  -- on products it is a setup fee
-- On domains msetupfee is the 1-year price, monthly the 6-year one, and tsetupfee the client group.
INSERT INTO tblpricing (type, relid, currency, msetupfee, tsetupfee, monthly) VALUES
 ('domainregister', 1, 1, 10.00, 0, 60), ('domainregister', 1, 2,  9.00, 0, 20),
 ('domainregister', 1, 1,  5.00, 7, 30), ('domainregister', 1, 2,  4.50, 7, 27),
 ('domainrenew',    1, 1, 10.00, 0, 60), ('domainrenew',    1, 2, 20.00, 0, 54),
 ('domainrenew',    1, 1,  5.00, 7, 30), ('domainrenew',    1, 2,  4.50, 7, 27),
 ('domainregister', 2, 1, 10.00, 0, -1), ('domainregister', 2, 2,  5.00, 0, -1),
 ('domaintransfer', 2, 1, 10.00, 0, -1), ('domaintransfer', 2, 2, 30.00, 0, -1),
 ('domainrenew',    2, 1, 11.00, 0, -1), ('domainrenew',    2, 2, 11.00, 0, -1),
 ('domainrenew',    2, 4, 55.00, 0, -1),
 ('domainrenew',    3, 1, 12.00, 0, -1),
 ('domainrenew',    5, 1, 13.00, 0, -1), ('domainrenew',    5, 2,  0.00, 0, -1),
 ('domainrenew',    4, 1,  0.00, 0, -1),
 ('domainaddons',   1, 1,  5.00, 0, -1), ('domainaddons',   1, 2, 50.00, 0, -1);

INSERT INTO tblhosting VALUES
 (1,  2, 1, 'one.test',    'Monthly',       10.00, 'Active'),     -- 10 USD billed as 10 EUR
 (2,  2, 1, 'two.test',    'Monthly',        9.00, 'Active'),     -- own price
 (3,  1, 1, 'three.test',  'Monthly',       10.00, 'Active'),     -- default currency
 (4,  2, 1, 'four.test',   'Monthly',       10.00, 'Cancelled'),
 (5,  5, 3, 'five.test',   'Monthly',       11.00, 'Suspended'),
 (6,  5, 3, 'six.test',    'Quarterly',     31.00, 'Active'),
 (7,  5, 3, 'seven.test',  'Semi-Annually', 61.00, 'Active'),
 (8,  5, 3, 'eight.test',  'Annually',     101.00, 'Active'),
 (9,  5, 3, 'nine.test',   'Biennially',   201.00, 'Active'),
 (10, 5, 3, 'ten.test',    'Triennially',  301.00, 'Active'),
 (11, 3, 3, 'eleven.test', 'Monthly',       11.00, 'Active'),     -- no EUR price at all
 (12, 2, 9, 'twelve.test', 'Monthly',       15.00, 'Active'),     -- same number on purpose
 (13, 5, 2, 'free.test',   'Annually',       0.00, 'Active'),
 (14, 2, 2, 'half.test',   'Semi-Annually',100.00, 'Active'),     -- cycle off in EUR
 (15, 5, 3, 'own.test',    'Quarterly',     33.00, 'Active'), (16, 5, 3, 'own.test', 'Semi-Annually', 64.00, 'Active'),
 (17, 5, 3, 'own.test',    'Annually',     105.00, 'Active'), (18, 5, 3, 'own.test', 'Biennially',   206.00, 'Active'),
 (19, 5, 3, 'own.test',    'Triennially',  307.00, 'Active'), (20, 2, 1, 'promo.test', 'Monthly',      7.00, 'Active'),
 (21, 2, 3, 'third.test',  'Monthly',       12.00, 'Active'),     -- the BRL number, not the default one
 (22, 2, 1, 'addon.test',  'Monthly',        3.00, 'Active'),     -- the number of an add-on
 (23, 2, 9, 'zero.test',   'Quarterly',     40.00, 'Active');     -- own price is 0.00
INSERT INTO tbldomains VALUES
 (1, 2, 'one.com',    1, 10.00, 'Active'),
 (2, 2, 'two.com',    1, 20.00, 'Active'),
 (3, 2, 'three.com',  2, 10.00, 'Active'),
 (4, 2, 'four.com',   1, 10.00, 'Expired'),
 (5, 1, 'five.com',   1, 10.00, 'Active'),
 (6, 3, 'six.co.uk',  1, 12.00, 'Active'),  -- no EUR price
 (7, 2, 'seven.com',  1,  5.00, 'Active'),  -- a client group price
 (8, 2, 'eight.net',  1, 11.00, 'Active'),  -- same number on purpose
 (9, 2, 'nine.free',  1,  0.00, 'Active'),
 (10, 2, 'ten.com',   1, 11.00, 'Active'),  -- the .net number
 (11, 2, 'eleven.net',1, 55.00, 'Active'),  -- the BRL number
 (12, 2, 'twelve.org',1, 13.00, 'Active');  -- own price is 0.00

INSERT INTO tblaccounts VALUES
 (1,  2, 0, 'stripe', '2026-12-01 10:00:00',  9.00, 0.00, 0.90000, 101),
 (2,  2, 0, 'stripe', '2026-12-02 10:00:00',  9.00, 0.00, 1.00000, 102),  -- EUR saved as USD
 (3,  1, 0, 'stripe', '2026-12-03 10:00:00', 10.00, 0.00, 1.00000, 103),
 (4,  1, 0, 'stripe', '2026-12-04 10:00:00', 10.00, 0.00, 0.90000, 104),  -- USD with a rate
 (5,  0, 2, '',       '2026-12-05 10:00:00', 50.00, 0.00, 1.00000, 0),    -- manual entry, no client
 (6,  0, 1, '',       '2026-12-06 10:00:00', 50.00, 0.00, 1.00000, 0),
 (7,  4, 0, 'stripe', '2026-12-07 10:00:00',  8.00, 0.00, 1.00000, 107),  -- GBP itself is at 1: query 1
 (8,  2, 0, 'stripe', '2026-12-08 10:00:00',  0.00, 0.00, 1.00000, 108),
 (9,  2, 0, 'stripe', '2026-12-02 10:00:00',  0.00, 9.00, 1.00000, 102),  -- refund
 (10, 2, 1, 'stripe', '2026-12-10 10:00:00',  9.00, 0.00, 0.90000, 110);

INSERT INTO tblpaymentgateways VALUES
 ('ok_eur', 'convertto', '2'), ('ok_default', 'convertto', '1'), ('ok_none', 'convertto', ''), ('ok_zero', 'convertto', '0'),
 ('deleted', 'convertto', '99'), ('no_rate', 'convertto', '3'), ('zero_rate', 'convertto', '5'), ('other', 'name', '99');
