-- Synthetic data only: the few WHMCS columns these queries read.
-- tblpricing for domains: msetupfee..bsetupfee = 1 to 5 years, -1 = term off; tsetupfee = client group slab (0 = default).
CREATE TABLE tblclients (id INT PRIMARY KEY, currency INT);
CREATE TABLE tbldomainpricing (id INT PRIMARY KEY, extension VARCHAR(20));
CREATE TABLE tblpricing (id INT AUTO_INCREMENT PRIMARY KEY, type VARCHAR(20), currency INT, relid INT,
  msetupfee DECIMAL(16,2), qsetupfee DECIMAL(16,2), ssetupfee DECIMAL(16,2), asetupfee DECIMAL(16,2), bsetupfee DECIMAL(16,2),
  tsetupfee DECIMAL(16,2));
CREATE TABLE tblproducts (id INT PRIMARY KEY, name VARCHAR(50), freedomain VARCHAR(10), freedomainpaymentterms TEXT, freedomaintlds TEXT);
CREATE TABLE tblhosting (id INT PRIMARY KEY, userid INT, packageid INT, domain VARCHAR(100), billingcycle VARCHAR(20), domainstatus VARCHAR(20));
CREATE TABLE tbldomains (id INT PRIMARY KEY, userid INT, domain VARCHAR(100), registrationperiod INT, recurringamount DECIMAL(16,2),
  nextduedate DATE, status VARCHAR(20), donotrenew INT, promoid INT);
CREATE TABLE tblconfiguration (setting VARCHAR(64), value TEXT);

INSERT INTO tblclients VALUES (1, 1), (2, 2), (3, 1);
INSERT INTO tbldomainpricing VALUES (1, '.com'), (2, '.co.uk'), (3, '.free');
INSERT INTO tblpricing (type, currency, relid, msetupfee, qsetupfee, ssetupfee, asetupfee, bsetupfee, tsetupfee) VALUES
 ('domainrenew', 1, 1, 15, 28, -1, -1, -1, 0), ('domainrenew', 2, 1, 60, 110, -1, -1, -1, 0),
 ('domainrenew', 1, 1, 9, 18, -1, -1, -1, 1),     -- client group slab: must not add a second row
 ('domainrenew', 1, 2, 12, -1, -1, -1, -1, 0), ('domainrenew', 1, 3, 0, -1, -1, -1, -1, 0);
INSERT INTO tblproducts VALUES
 (1, 'Business', 'on', 'semiannually,annually', '.com, .co.uk'),
 (2, 'Starter', 'once', 'annually', '.com'),      -- free the first year only
 (3, 'Basic', '', '', '');                        -- no free domain
INSERT INTO tblhosting VALUES
 (1, 1, 1, 'covered.com',   'Annually',      'Active'),
 (2, 1, 1, 'Half.co.uk ',   'Semi-Annually', 'Active'),    -- cycle, capitals and spaces written another way
 (3, 1, 1, 'monthly.com',   'Monthly',       'Active'),    -- cycle outside the offer
 (4, 1, 1, 'cancelled.com', 'Annually',      'Cancelled'),
 (5, 2, 2, 'once.com',      'Annually',      'Active'),    -- free the first year only
 (6, 1, 3, 'basic.com',     'Annually',      'Active'),    -- product with no free domain
 (7, 3, 1, 'other.com',     'Annually',      'Active'),    -- plan of another client
 (8, 1, 1, 'tld.net',       'Annually',      'Active');    -- extension outside the offer, and not in Domain Pricing
INSERT INTO tbldomains VALUES
 (1,  1, 'covered.com',   1, 0.00,  '2027-01-01', 'Active',    0, 0),
 (2,  1, 'half.co.uk',    1, 0.00,  '2027-01-02', 'Active',    0, 0),
 (3,  1, 'monthly.com',   2, 0.00,  '2027-01-03', 'Active',    0, 0),   -- query 1, 2-year price
 (4,  1, 'cancelled.com', 1, 0.00,  '2027-01-04', 'Active',    0, 0),   -- query 1, no active service left
 (5,  2, 'once.com',      1, 0.00,  '2027-01-05', 'Active',    0, 0),   -- query 1, price in the client's currency
 (6,  1, 'basic.com',     1, 0.00,  '2027-01-06', 'Active',    0, 0),   -- query 1
 (7,  1, 'other.com',     1, 0.00,  '2027-01-07', 'Active',    0, 0),   -- query 1: the plan belongs to client 3
 (8,  1, 'tld.net',       1, 0.00,  '2027-01-08', 'Active',    0, 0),   -- query 1, price unknown
 (9,  1, 'gift.free',     1, 0.00,  '2027-01-09', 'Active',    0, 0),   -- extension that renews at 0.00 for everyone: left out of query 1
 (10, 1, 'paid.com',      1, 15.00, '2027-01-10', 'Active',    0, 0),   -- billed
 (11, 1, 'stop.com',      1, 0.00,  '2027-01-11', 'Active',    1, 0),   -- Do Not Renew
 (12, 1, 'promo.com',     1, 0.00,  '2027-01-12', 'Active',    0, 5),   -- 0.00 because of a promo code: left out of query 1
 (13, 1, 'gone.com',      1, 0.00,  '2025-01-13', 'Cancelled', 0, 0);
INSERT INTO tblconfiguration VALUES ('FreeDomainAutoRenewRequiresProduct', 'on'), ('DomainSyncNextDueDate', ''), ('CompanyName', 'Example Host');
