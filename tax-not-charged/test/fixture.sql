-- Synthetic data only: the few WHMCS columns these queries read.
CREATE TABLE tblconfiguration (setting VARCHAR(64) PRIMARY KEY, value TEXT);
CREATE TABLE tbltax (id INT PRIMARY KEY, level INT, name VARCHAR(50), state VARCHAR(64), country VARCHAR(64), taxrate DECIMAL(10,3));
CREATE TABLE tblproducts (id INT PRIMARY KEY, name VARCHAR(50), tax TINYINT, paytype VARCHAR(20), hidden TINYINT, retired TINYINT);
CREATE TABLE tbladdons (id INT PRIMARY KEY, name VARCHAR(50), tax TINYINT, hidden TINYINT, billingcycle VARCHAR(20));

INSERT INTO tblconfiguration VALUES
 ('TaxEnabled', 'on'), ('TaxDomains', ''), ('TaxType', 'Exclusive'),
 ('CompanyName', 'Example Hosting');                                -- not a tax setting: left out

INSERT INTO tbltax VALUES
 (1, 1, 'MA Sales Tax', 'MA',            'US',             6.250),  -- healthy
 (2, 1, 'VAT',          '',              'gb',            20.000),  -- healthy: lower case code still matches
 (3, 1, 'VAT all',      '',              '',              17.000),  -- healthy: empty country is every country
 (4, 1, 'ICMS',         '',              'Brazil',        17.000),  -- query 2: country as a word
 (5, 1, 'GST',          '',              'AU',          1000.000),  -- query 2: 1000 typed for 10
 (6, 1, 'Zero',         '',              'CA',             0.000),  -- query 2: 0%
 (7, 1, ' ',            '',              'DE',            19.000),  -- query 2: no name
 (8, 1, 'MA again',     'ma ',           'us',             6.250),  -- query 3: same place as rule 1, written another way
 (9, 2, 'MA level 2',   'MA',            'US',             1.000);  -- healthy: level 2 stacks, it is not a duplicate

INSERT INTO tblproducts VALUES
 (1, 'Shared Basic',  1, 'recurring', 0, 0),   -- healthy
 (2, 'Shared Plus',   0, 'recurring', 0, 0),   -- query 4: copied from an untaxed product
 (3, 'Free Trial',    0, 'free',      0, 0),   -- free: left out
 (4, 'Old VPS',       0, 'recurring', 1, 0),   -- hidden: left out
 (5, 'Legacy',        0, 'onetime',   0, 1),   -- retired: left out
 (6, 'Setup Service', 0, 'onetime',   0, 0);   -- query 4: one-time is still paid

INSERT INTO tbladdons VALUES
 (1, 'Backups',       1, 0, 'Monthly'),        -- healthy
 (2, 'Dedicated IP',  0, 0, 'Monthly'),        -- query 4
 (3, 'SSL included',  0, 0, 'Free Account'),   -- free: left out
 (4, 'Old Addon',     0, 1, 'Annually');       -- hidden: left out
