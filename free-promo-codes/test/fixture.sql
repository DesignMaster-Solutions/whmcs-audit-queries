-- Synthetic data only: the few WHMCS columns these queries read. Dates are relative to today, like the queries.
SET SESSION sql_mode = ''; -- WHMCS stores an empty date as 0000-00-00, which strict mode refuses to insert
CREATE TABLE tblpromotions (id INT PRIMARY KEY, code VARCHAR(50), type VARCHAR(20), recurring INT, value DECIMAL(16,2), recurfor INT, maxuses INT, uses INT, expirationdate DATE, requires TEXT);
CREATE TABLE tblhosting (id INT PRIMARY KEY, userid INT, domainstatus VARCHAR(20), billingcycle VARCHAR(20), amount DECIMAL(16,2), promoid INT);

INSERT INTO tblpromotions VALUES
 (1,  'TEST100',  'Percentage',    1, 100.00, 0, 0,  4, '0000-00-00',                 ''),  -- 100% recurring, no limit: query 1
 (2,  'FREE2099', 'Percentage',    0, 100.00, 0, 0,  0, '2099-12-31',                 ''),  -- far-off end date: still query 1
 (3,  'BUNDLE',   'Percentage',    0, 100.00, 0, 0,  2, NULL,                         '5'), -- needs product 5 in the cart: query 1, check its price
 (4,  'USEDUP',   'Percentage',    0, 100.00, 0, 10, 3, '0000-00-00',                 ''),  -- use limit: healthy
 (5,  'GONE100',  'Percentage',    0, 100.00, 0, 0,  9, CURDATE() - INTERVAL 1 DAY,   ''),  -- expired yesterday: healthy
 (6,  'HALFLIFE', 'Percentage',    1,  50.00, 0, 0,  7, '0000-00-00',                 ''),  -- 50% for life: query 2
 (7,  'HALF3',    'Percentage',    1,  60.00, 3, 0,  1, '0000-00-00',                 ''),  -- 60% for 3 renewals only: healthy
 (8,  'FIRST60',  'Percentage',    0,  60.00, 0, 0,  1, '0000-00-00',                 ''),  -- first payment only: healthy
 (9,  'TEN',      'Percentage',    1,  10.00, 0, 0, 30, '0000-00-00',                 ''),  -- small lifetime discount: healthy
 (10, 'FIXED5',   'Fixed Amount',  1,   5.00, 0, 0,  2, '0000-00-00',                 ''),  -- fixed amount: compare with prices by hand
 (11, 'SPRING',   'Percentage',    1,  70.00, 0, 0,  0, CURDATE(),                    ''),  -- ends today, still valid: query 2
 (12, 'STAFF',    'Price Override',1,   0.00, 0, 0,  1, '0000-00-00',                 '');  -- override to 0: SQL alone cannot price it

INSERT INTO tblhosting VALUES
 (1, 1, 'Active',    'Monthly',      0.00, 1),  -- TEST100 renewing at zero
 (2, 2, 'Suspended', 'Monthly',      0.00, 1),  -- TEST100, suspended still counts
 (3, 3, 'Active',    'Monthly',     10.00, 1),  -- TEST100 but price set back by hand: live, not at zero
 (4, 4, 'Active',    'Annually',     0.00, 12), -- STAFF override renewing at zero
 (5, 5, 'Active',    'Monthly',      5.00, 6),  -- HALFLIFE at half price: not zero
 (6, 6, 'Active',    'Free Account', 0.00, 8),  -- free plan ordered with a code: never renews, ignored
 (7, 7, 'Active',    'One Time',     0.00, 2),  -- one time: never renews, ignored
 (8, 8, 'Cancelled', 'Monthly',      0.00, 1),  -- cancelled: ignored
 (9, 9, 'Active',    'Monthly',      0.00, 0);  -- no code: not this query (see unbilled-services for zero-priced items)
