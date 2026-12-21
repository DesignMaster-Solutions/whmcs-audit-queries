-- Synthetic data only: the few WHMCS columns these queries read.
-- tblpricing for domains: msetupfee..bsetupfee = 1 to 5 years, -1 = term off; tsetupfee = client group slab (0 = default).
CREATE TABLE tblcurrencies (id INT PRIMARY KEY, code VARCHAR(5));
CREATE TABLE tbldomainpricing (id INT PRIMARY KEY, extension VARCHAR(20));
CREATE TABLE tblpricing (id INT AUTO_INCREMENT PRIMARY KEY, type VARCHAR(20), currency INT, relid INT,
  msetupfee DECIMAL(16,2), qsetupfee DECIMAL(16,2), ssetupfee DECIMAL(16,2), asetupfee DECIMAL(16,2), bsetupfee DECIMAL(16,2),
  tsetupfee DECIMAL(16,2), monthly DECIMAL(16,2), quarterly DECIMAL(16,2), semiannually DECIMAL(16,2),
  annually DECIMAL(16,2), biennially DECIMAL(16,2));
CREATE TABLE tblclients (id INT PRIMARY KEY, currency INT);
CREATE TABLE tbldomains (id INT PRIMARY KEY, userid INT, domain VARCHAR(100), registrationperiod INT,
  recurringamount DECIMAL(16,2), status VARCHAR(20), donotrenew INT);

INSERT INTO tblcurrencies VALUES (1, 'USD'), (2, 'BRL');
INSERT INTO tbldomainpricing VALUES
 (1, '.com'),    -- healthy in both currencies
 (2, '.net'),    -- registration 0.00: query 1
 (3, '.org'),    -- renewal 0.00: query 1
 (4, '.io'),     -- renewal row with every term off: query 2
 (5, '.dev'),    -- no renewal row at all: query 2
 (6, '.xyz'),    -- renewal 5 against registration 20: query 3
 (7, '.shop'),   -- renewal exactly half: healthy
 (8, '.info'),   -- transfer 0.00: query 4
 (9, '.com.br'), -- free transfer on .br: left out of query 4
 (10, '.co.uk'), -- free transfer on .uk: left out of query 4
 (11, '.app'),   -- registration off: not sold, so its 0.00 renewal and transfer are ignored
 (12, '.club'),  -- 1-year renewal off, 2-year on: still renewable
 (13, '.old');   -- retired: registration and renewal both off, ignored

-- (type, currency, relid, 1y..5y, slab, then the period columns WHMCS leaves at 0 or -1 for domains)
INSERT INTO tblpricing (type, currency, relid, msetupfee, qsetupfee, ssetupfee, asetupfee, bsetupfee, tsetupfee, monthly, quarterly, semiannually, annually, biennially) VALUES
 ('domainregister', 1, 1, 10, 20, 30, -1, -1, 0, 0, 0, 0, 0, 0), ('domainrenew', 1, 1, 12, 24, 36, -1, -1, 0, 0, 0, 0, 0, 0), ('domaintransfer', 1, 1, 10, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0),
 ('domainregister', 1, 1, 0, -1, -1, -1, -1, 1, 0, 0, 0, 0, 0), ('domainrenew', 1, 1, 0, -1, -1, -1, -1, 1, 0, 0, 0, 0, 0),  -- client group slab at 0.00: not the default list, ignored
 ('domainregister', 2, 1, 50, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0), ('domainrenew', 2, 1, 55, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0), ('domaintransfer', 2, 1, 50, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0),
 ('domainregister', 1, 2, 0, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0), ('domainrenew', 1, 2, 15, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0), ('domaintransfer', 1, 2, 12, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0),
 ('domainregister', 1, 3, 12, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0), ('domainrenew', 1, 3, 0, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0), ('domaintransfer', 1, 3, 12, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0),
 ('domainregister', 1, 4, 30, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0), ('domainrenew', 1, 4, -1, -1, -1, -1, -1, 0, -1, -1, -1, -1, -1), ('domaintransfer', 1, 4, 30, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0),
 ('domainregister', 1, 5, 15, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0), ('domaintransfer', 1, 5, 15, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0),
 ('domainregister', 1, 6, 20, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0), ('domainrenew', 1, 6, 5, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0), ('domaintransfer', 1, 6, 20, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0),
 ('domainregister', 1, 7, 20, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0), ('domainrenew', 1, 7, 10, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0), ('domaintransfer', 1, 7, 20, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0),
 ('domainregister', 1, 8, 10, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0), ('domainrenew', 1, 8, 10, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0), ('domaintransfer', 1, 8, 0, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0),
 ('domainregister', 2, 9, 40, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0), ('domainrenew', 2, 9, 40, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0), ('domaintransfer', 2, 9, 0, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0),
 ('domainregister', 1, 10, 9, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0), ('domainrenew', 1, 10, 9, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0), ('domaintransfer', 1, 10, 0, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0),
 ('domainregister', 1, 11, -1, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0), ('domainrenew', 1, 11, 0, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0), ('domaintransfer', 1, 11, 0, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0),
 ('domainregister', 1, 12, 10, 20, -1, -1, -1, 0, 0, 0, 0, 0, 0), ('domainrenew', 1, 12, -1, 18, -1, -1, -1, 0, 0, 0, 0, 0, 0), ('domaintransfer', 1, 12, 10, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0),
 ('domainregister', 1, 13, -1, -1, -1, -1, -1, 0, 0, 0, 0, 0, 0), ('domainrenew', 1, 13, -1, -1, -1, -1, -1, 0, -1, -1, -1, -1, -1);

INSERT INTO tblclients VALUES (1, 1), (2, 2), (3, 1);
INSERT INTO tbldomains VALUES
 (1,  1, 'old.com',        1, 10.00, 'Active',  0), -- 1 year at 10, today 12: query 5
 (2,  1, 'twoyear.com',    2, 20.00, 'Active',  0), -- 2 years at 20, today 24: query 5
 (3,  1, 'current.com',    1, 12.00, 'Active',  0), -- at today's price
 (4,  1, 'cent.com',       1, 11.99, 'Active',  0), -- one cent under: rounding, ignored
 (5,  2, 'loja.com',       1, 50.00, 'Active',  0), -- BRL client, today 55 BRL: query 5
 (6,  3, 'dollar.com',     1, 50.00, 'Active',  0), -- USD client paying more than the USD price: healthy
 (7,  1, 'stopped.com',    1, 10.00, 'Active',  1), -- Do Not Renew: ignored
 (8,  1, 'expired.com',    1, 10.00, 'Expired', 0), -- not active: ignored
 (9,  1, 'free.com',       1,  0.00, 'Active',  0), -- free domain: ignored
 (10, 2, 'site.com.br',    1, 30.00, 'Active',  0), -- two-part extension, today 40 BRL: query 5
 (11, 1, 'tenyear.com',   10, 50.00, 'Active',  0); -- 10-year term has no price column: ignored
