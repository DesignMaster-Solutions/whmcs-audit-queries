-- Synthetic data only. Columns WHMCS always has get a healthy default, so each row shows just what is wrong with it.
CREATE TABLE tblconfiguration (setting VARCHAR(64), value TEXT);
INSERT INTO tblconfiguration VALUES ('TaxEnabled', 'on'), ('TaxDomains', 'on');
CREATE TABLE tblcurrencies (id INT, code TEXT);
INSERT INTO tblcurrencies VALUES (1, 'EUR'), (2, 'USD');
CREATE TABLE tblclients (id INT PRIMARY KEY, firstname VARCHAR(50) NOT NULL DEFAULT 'Ana', lastname VARCHAR(50) NOT NULL DEFAULT 'Sample', companyname VARCHAR(80) NOT NULL DEFAULT '',
  address1 VARCHAR(80) NOT NULL DEFAULT '1 Main Street', city VARCHAR(50) NOT NULL DEFAULT 'Springfield', postcode VARCHAR(20) NOT NULL DEFAULT '10115', country VARCHAR(10) NOT NULL DEFAULT 'DE',
  currency INT NOT NULL DEFAULT 1, tax_id VARCHAR(128) NOT NULL DEFAULT '', taxexempt TINYINT NOT NULL DEFAULT 0, billingcid INT NOT NULL DEFAULT 0, status VARCHAR(10) NOT NULL DEFAULT 'Active');

-- Query 1
INSERT INTO tblclients (id, companyname, country, tax_id, status) VALUES
 (1, 'Empty GmbH', 'DE', '', 'Active'),
 (2, 'Filler GmbH', 'DE', 'N/A - none', 'Active'),
 (3, 'Zeros SA', 'FR', '000000000', 'Active'),
 (4, 'Four SA', 'CH', '1234', 'Active'),
 (5, 'Five SA', 'CH', ' 12345 ', 'Active'),                       -- healthy: 5 characters
 (6, 'Twenty SA', 'CH', '12345678901234567890', 'Active'),        -- healthy: 20 characters
 (7, 'Twenty One SA', 'CH', '123456789012345678901', 'Active'),
 (8, 'Note SRL', 'IT', 'IT12345678901 (old)', 'Active'),
 (9, 'Campo Ltda', 'BR', '', 'Active'),                           -- number in a custom field, and a second one
 (10, '', 'ES', '', 'Active'),                                    -- no company name, number in a custom field
 (11, 'Plain Inc', 'US', '', 'Active'),                           -- US company: left out
 (12, 'Field Inc', 'US', '', 'Active'),                           -- US company with the number in a custom field
 (13, 'Gone GmbH', 'DE', '', 'Inactive'),
 (14, 'Old GmbH', 'DE', '', 'Active'),                            -- last billed 13 months and a day ago
 (15, 'Edge GmbH', 'DE', '', 'Active'),                           -- last billed exactly 13 months ago
 (16, 'Draft GmbH', 'DE', '', 'Active'),                          -- only a draft, a cancelled and a 0.00 invoice
 (17, '', 'DE', '', 'Active'),                                    -- a person: nothing to ask for
 (18, '', 'DE', '', 'Active'),                                    -- custom fields that are not a tax ID
 (19, 'Moved Ltda', 'BR', '12.345.678/0001-90', 'Active'),        -- healthy: in the Tax ID field, old custom field still filled
 (20, 'Spaces SA', 'CH', ' 1234 ', 'Active'),
 (22, 'Space SA', 'CH', ' ', 'Active'),
 (21, '', 'PT', '', 'Active');                                    -- every other name a tax ID field goes by
CREATE TABLE tblcustomfields (id INT, type VARCHAR(10), fieldname VARCHAR(80));
INSERT INTO tblcustomfields VALUES (1, 'client', 'CNPJ'), (2, 'client', 'VATNumber|Your VAT number'), (3, 'client', 'Private code'), (4, 'product', 'Tax ID'), (5, 'client', 'Taxes since'), (6, 'client', 'EU Tax ID'),
 (11, 'client', 'TVA'), (12, 'client', 'BTW nr'), (13, 'client', 'MVA'), (14, 'client', 'Moms'), (15, 'client', 'USt-IdNr'), (16, 'client', 'Steuernummer'), (17, 'client', 'P.IVA'), (18, 'client', 'NIF'), (19, 'client', 'CIF'), (20, 'client', 'NIP'), (21, 'client', 'SIREN'), (22, 'client', 'SIRET'), (23, 'client', 'CPF'), (24, 'client', 'GST'), (25, 'client', 'ABN'), (26, 'client', 'CUIT'), (27, 'client', 'RFC'), (28, 'client', 'RUT'), (29, 'client', 'NIT'), (30, 'client', 'KvK'), (31, 'client', 'VATid'), (32, 'client', 'VATno'), (33, 'client', 'VATnr');
CREATE TABLE tblcustomfieldsvalues (id INT, fieldid INT, relid INT, value VARCHAR(80));
INSERT INTO tblcustomfieldsvalues VALUES (1, 1, 9, '12.345.678/0001-90'), (2, 2, 9, 'none yet: 98765'), (3, 2, 10, 'ESX1234567X'), (4, 6, 12, '12-3456789'),
 (5, 3, 18, '1234567'), (6, 4, 18, '1234567'), (7, 5, 18, '20250101'), (8, 6, 18, 'none 2024'), (9, 1, 17, ''), (10, 1, 19, '12.345.678/0001-90');
INSERT INTO tblcustomfieldsvalues SELECT id, id, 21, '10001' FROM tblcustomfields WHERE id > 10;

-- Query 2: one valid number per country and format, then the wrong ones
INSERT INTO tblclients (id, companyname, country, tax_id) VALUES
 (101, 'Valid AT', 'AT', 'ATU12345678'),
 (102, 'Valid BE', 'BE', 'BE0123456789'),
 (103, 'Valid BE', 'BE', 'be1.234.567.890'),
 (104, 'Valid BG', 'BG', 'BG123456789'),
 (105, 'Valid BG', 'BG', 'BG1234567890'),
 (106, 'Valid CY', 'CY', 'CY12345678X'),
 (107, 'Valid CZ', 'CZ', 'CZ12345678'),
 (108, 'Valid CZ', 'CZ', 'CZ1234567890'),
 (109, 'Valid DE', 'DE', 'DE 123 456 789'),
 (110, 'Valid DK', 'DK', 'DK12 34 56 78'),
 (111, 'Valid EE', 'EE', 'EE123456789'),
 (112, 'Valid ES', 'ES', 'ESB1234567X'),
 (113, 'Valid FI', 'FI', 'FI12345678'),
 (114, 'Valid FR', 'FR', 'FR12 345678901'),
 (115, 'Valid GB', 'GB', 'GB123456789'),
 (116, 'Valid GB', 'GB', 'XI123456789'),
 (117, 'Valid GB', 'GB', 'GB123456789012'),
 (118, 'Valid GB', 'GB', 'GBGD123'),
 (119, 'Valid GB', 'GB', 'GBHA599'),
 (120, 'Valid GR', 'GR', 'EL123456789'),
 (121, 'Valid HR', 'HR', 'HR12345678901'),
 (122, 'Valid HU', 'HU', 'HU12345678'),
 (123, 'Valid IE', 'IE', 'IE1234567WA'),
 (124, 'Valid IE', 'IE', 'IE1A23456B'),
 (125, 'Valid IT', 'IT', 'IT12345678901'),
 (126, 'Valid LT', 'LT', 'LT123456789'),
 (127, 'Valid LT', 'LT', 'LT123456789012'),
 (128, 'Valid LU', 'LU', 'LU12345678'),
 (129, 'Valid LV', 'LV', 'LV12345678901'),
 (130, 'Valid MT', 'MT', 'MT12345678'),
 (131, 'Valid NL', 'NL', 'NL123456789B01'),
 (132, 'Valid PL', 'PL', 'PL1234567890'),
 (133, 'Valid PT', 'PT', 'PT123456789'),
 (134, 'Valid RO', 'RO', 'RO1234'),
 (135, 'Valid RO', 'RO', 'RO1234567890'),
 (136, 'Valid SE', 'SE', 'SE123456789012'),
 (137, 'Valid SI', 'SI', 'SI12345678'),
 (138, 'Valid SK', 'SK', 'SK1234567890');
INSERT INTO tblclients (id, companyname, country, tax_id) VALUES
 (201, 'Wrong DE', 'DE', '123456789'),  -- no prefix
 (202, 'Wrong GR', 'GR', '123456789'),  -- no prefix, Greece uses EL
 (203, 'Wrong AT', 'AT', 'u12345678'),  -- no prefix
 (204, 'Wrong GB', 'GB', '123 4567 89'),  -- no prefix
 (205, 'Wrong AT', 'AT', 'DE123456789'),  -- another country
 (206, 'Wrong IE', 'IE', 'GB123456789'),  -- another country
 (207, 'Wrong DE', 'DE', 'EL123456789'),  -- another country
 (208, 'Wrong DE', 'DE', 'XI123456789'),  -- another country
 (209, 'Wrong FR', 'FR', 'FR123456789'),  -- SIREN with FR in front, the two-character key is missing
 (210, 'Wrong NL', 'NL', 'NL1234567890'),  -- ten characters after the prefix, not twelve
 (211, 'Wrong BE', 'BE', 'BE123456789'),  -- old nine-digit number
 (212, 'Wrong HU', 'HU', '12345678-1-42'),  -- domestic tax number
 (213, 'Wrong DE', 'DE', '12/345/67890'),  -- Steuernummer, not a VAT number
 (214, 'Wrong GR', 'GR', 'GR123456789'),  -- GR in place of EL
 (215, 'Wrong CZ', 'CZ', 'CZ12345678901');  -- too long
INSERT INTO tblclients (id, companyname, country, tax_id, status) VALUES
 (230, '', 'IT', 'RSSMRA80A01H501U', 'Active'),          -- a person with a personal tax code
 (231, 'Outside AG', 'CH', 'CHE-123.456.789', 'Active'), -- country not in the VIES table
 (232, 'Left GmbH', 'DE', '123456789', 'Closed'),
 (233, 'Short GmbH', 'DE', ' DE12 ', 'Active'),            -- too short and too long: query 1 has them
 (234, 'Long GmbH', 'DE', 'DE1234567890123456789', 'Active'),
 (235, 'Twenty GmbH', 'DE', 'DE123456789012345678', 'Active'), -- 20 characters: listed here
 (236, 'Lower GmbH', 'DE', ' de123456789 ', 'Active'),    -- healthy
 (237, ' ', 'DE', '123456789', 'Active');                  -- a person: the company name is a space
INSERT INTO tblclients (id, companyname, country, tax_id) VALUES -- five characters, wrong everywhere but in Romania, where only the prefix is missing
 (241, 'Five AT', 'AT', '99999'), (242, 'Five BE', 'BE', '99999'), (243, 'Five BG', 'BG', '99999'), (244, 'Five CY', 'CY', '99999'), (245, 'Five CZ', 'CZ', '99999'), (246, 'Five DE', 'DE', '99999'), (247, 'Five DK', 'DK', '99999'), (248, 'Five EE', 'EE', '99999'), (249, 'Five ES', 'ES', '99999'), (250, 'Five FI', 'FI', '99999'), (251, 'Five FR', 'FR', '99999'), (252, 'Five GB', 'GB', '99999'), (253, 'Five GR', 'GR', '99999'), (254, 'Five HR', 'HR', '99999'), (255, 'Five HU', 'HU', '99999'), (256, 'Five IE', 'IE', '99999'), (257, 'Five IT', 'IT', '99999'), (258, 'Five LT', 'LT', '99999'), (259, 'Five LU', 'LU', '99999'), (260, 'Five LV', 'LV', '99999'), (261, 'Five MT', 'MT', '99999'), (262, 'Five NL', 'NL', '99999'), (263, 'Five PL', 'PL', '99999'), (264, 'Five PT', 'PT', '99999'), (265, 'Five RO', 'RO', '99999'), (266, 'Five SE', 'SE', '99999'), (267, 'Five SI', 'SI', '99999'), (268, 'Five SK', 'SK', '99999');

-- Query 3
INSERT INTO tblclients (id, firstname, companyname, country, currency, tax_id, taxexempt, status) VALUES
 (30, 'Eva', '', 'DE', 1, '', 1, 'Active'),
 (31, 'Leo', '', 'DE', 1, 'pending', 1, 'Active'),
 (32, 'Mia', '', 'US', 2, '', 1, 'Active'),
 (33, 'Noa', 'Proof GmbH', 'DE', 1, 'DE123456789', 1, 'Active'), -- healthy: exempt with a VAT number
 (34, 'Oli', '', 'DE', 1, '', 0, 'Active'),                      -- not exempt
 (35, 'Pia', '', 'DE', 1, '', 1, 'Inactive'),
 (36, 'Rui', '', 'DE', 1, '', 1, 'Active');                      -- every recent invoice had tax, or repeats others
INSERT INTO tblclients (id, tax_id, taxexempt) VALUES (37, ' 1234 ', 1), (38, '12345', 1), (39, '12345678901234567890', 1), (29, '123456789012345678901', 1); -- 38 and 39 are healthy

-- Query 4
INSERT INTO tblclients (id, firstname, lastname, companyname, address1, city, postcode, country, tax_id, status) VALUES
 (40, '', '', '', '1 Main Street', 'Bonn', '53111', 'DE', '', 'Active'),
 (41, '-', '.', '', 'n/a', 'N/A ', '', 'DE', '', 'Active'),
 (42, '', '', 'Named GmbH', '1 Main Street', 'Bonn', '53111', 'DE', 'DE123456789', 'Active'), -- healthy: the company is the name
 (43, 'Ana', 'Sample', '', '-', 'Bonn', '00000', 'DE', '', 'Active'),
 (44, 'Ana', 'Sample', '', '1 Main Street', '', '123', 'AT', '', 'Active'),
 (45, 'Ana', 'Sample', '', '1 Main Street', 'Dubai', '', 'AE', '', 'Active'),                 -- healthy: no postcodes there
 (46, 'Ana', 'Sample', '', '1 Main Street', 'Bonn', '53111', '', '', 'Active'),
 (47, 'Ana', 'Sample', '', '1 Main Street', 'Bonn', '53111', 'Germany', '', 'Active'),
 (48, 'Ana', 'Sample', '', '', '', '', '', '', 'Inactive'),
 (49, 'Ana', 'Sample', '', '1 Main Street', 'Reykjavik', '101', 'IS', '', 'Active'),          -- healthy: three digits is right in Iceland
 (50, 'Ana', 'Sample', '', '1 Main Street', 'Oslo', ' 1010 ', 'AT', '', 'Active');            -- healthy
INSERT INTO tblclients (id, address1, city) VALUES -- fillers
 (80, '.', '.'), (81, '-', '-'), (82, '--', '--'), (83, 'x', 'x'), (84, 'xx', 'xx'), (85, 'xxx', 'xxx'), (86, 'N/A', 'N/A'), (87, 'na', 'na'), (88, 'none', 'none'), (89, 'test', 'test'), (90, '0', '0'), (91, ' - ', ' - ');
INSERT INTO tblclients (id, address1, postcode) VALUES (92, '1 Main Street', ' 12 '), (93, '', '10115');
UPDATE tblclients SET postcode = '' WHERE id BETWEEN 241 AND 268; -- one client per country with a postcode check

-- Query 5
INSERT INTO tblclients (id, companyname, country, tax_id, billingcid, status) VALUES
 (60, 'Blank GmbH', 'DE', 'DE123456789', 1, 'Active'),
 (61, 'Other GmbH', 'DE', 'DE123456789', 2, 'Active'),
 (62, 'Same GmbH', 'DE', 'DE123456789', 3, 'Active'),  -- healthy: same number, written another way
 (63, '', 'DE', '', 4, 'Active'),                      -- healthy: the contact has more than the profile
 (64, 'Stray GmbH', 'DE', 'DE123456789', 5, 'Active'), -- contact of another client
 (65, 'Unset GmbH', 'DE', 'DE123456789', 0, 'Active'), -- has a contact, not used for billing
 (66, 'Left GmbH', 'DE', 'DE123456789', 7, 'Inactive'),
 (67, 'Dots GmbH', 'DE', 'DE 987.654.321', 8, 'Active'), -- healthy, dots on the profile this time
 (68, 'Space GmbH', 'DE', 'DE123456789', 9, 'Active'), -- a space is not a Tax ID nor a name
 (69, ' ', 'DE', ' ', 10, 'Active'),                   -- healthy: nothing on the profile to lose
 (76, '', 'DE', '', 11, 'Active'), (77, '', 'DE', ' ', 12, 'Active'); -- healthy: no Tax ID on either side
CREATE TABLE tblcontacts (id INT, userid INT, companyname VARCHAR(80), tax_id VARCHAR(128), country VARCHAR(10));
INSERT INTO tblcontacts VALUES (1, 60, '', '', 'DE'), (2, 61, 'Other SAS', 'FR12345678901', 'FR'), (3, 62, 'Same GmbH', 'de 123.456.789', 'DE'), (4, 63, 'Payer GmbH', 'DE987654321', 'DE'),
 (5, 60, '', '', 'FR'), (6, 65, '', '', 'FR'), (7, 66, '', '', 'FR'), (8, 67, 'Dots GmbH', 'DE987654321', 'DE'), (9, 68, ' ', ' ', 'DE'), (10, 69, '', 'DE987654321', 'DE'), (11, 76, '', '', 'DE'), (12, 77, '', '', 'DE');

-- Wrong in queries 2, 4 and 5 alike, and billed at the limits: only 70 and 75 are listed
INSERT INTO tblclients (id, companyname, country, tax_id, city, billingcid) VALUES (70, 'Limit GmbH', 'DE', '123456789', '', 70), (71, 'Day Before GmbH', 'DE', '123456789', '', 71), (72, 'Draft GmbH', 'DE', '123456789', '', 72),
 (73, 'Cancelled GmbH', 'DE', '123456789', '', 73), (74, 'Zero GmbH', 'DE', '123456789', '', 74), (75, 'Twice GmbH', 'DE', '123456789', '', 75);
INSERT INTO tblcontacts SELECT id, id, companyname, '', 'DE' FROM tblclients WHERE id BETWEEN 70 AND 75;

-- Everyone was billed 10 days ago, with tax, unless a line below says otherwise
CREATE TABLE tblinvoices (id INT PRIMARY KEY, userid INT, date DATE, subtotal DECIMAL(16,2), tax DECIMAL(16,2), tax2 DECIMAL(16,2), status VARCHAR(20));
INSERT INTO tblinvoices SELECT id, id, CURDATE() - INTERVAL 10 DAY, 100, 19, 0, 'Paid' FROM tblclients;
UPDATE tblinvoices SET date = CURDATE() - INTERVAL 13 MONTH - INTERVAL 1 DAY WHERE id = 14;
UPDATE tblinvoices SET date = CURDATE() - INTERVAL 13 MONTH WHERE id = 15;
UPDATE tblinvoices SET status = 'Draft' WHERE id = 16;
UPDATE tblinvoices SET tax = 0 WHERE id BETWEEN 29 AND 39 AND id <> 36;
UPDATE tblinvoices SET date = CURDATE() - INTERVAL 13 MONTH WHERE id = 70;
UPDATE tblinvoices SET date = CURDATE() - INTERVAL 13 MONTH - INTERVAL 1 DAY WHERE id = 71;
UPDATE tblinvoices SET status = 'Draft' WHERE id = 72;
UPDATE tblinvoices SET status = 'Cancelled' WHERE id = 73;
UPDATE tblinvoices SET subtotal = 0 WHERE id = 74;
INSERT INTO tblinvoices VALUES
 (301, 16, CURDATE(), 100, 19, 0, 'Cancelled'), (302, 16, CURDATE(), 0, 0, 0, 'Paid'),
 (303, 1, CURDATE() - INTERVAL 40 DAY, 100, 19, 0, 'Paid'), (313, 75, CURDATE() - INTERVAL 40 DAY, 100, 19, 0, 'Paid'), (314, 30, CURDATE(), 0, 0, 0, 'Paid'),
 (304, 30, CURDATE() - INTERVAL 40 DAY, 50, 0, 0, 'Unpaid'),
 (305, 30, CURDATE() - INTERVAL 5 DAY, 70, 7, 0, 'Paid'),                                    -- with tax
 (306, 30, CURDATE() - INTERVAL 5 DAY, 80, 0, 0, 'Cancelled'), (307, 30, CURDATE() - INTERVAL 5 DAY, 80, 0, 0, 'Draft'),
 (308, 30, CURDATE() - INTERVAL 14 MONTH, 90, 0, 0, 'Paid'),                                 -- too old
 (309, 31, CURDATE() - INTERVAL 13 MONTH, 500, 0, 0, 'Paid'),
 (310, 36, CURDATE() - INTERVAL 5 DAY, 60, 0, 6, 'Paid'),                                    -- only the second tax
 (311, 36, CURDATE() - INTERVAL 5 DAY, 60, 0, 0, 'Paid'), (312, 36, CURDATE() - INTERVAL 5 DAY, 60, 0, 0, 'Paid'); -- Mass Payment, Add Funds
CREATE TABLE tblinvoiceitems (id INT, invoiceid INT, type VARCHAR(20));
INSERT INTO tblinvoiceitems VALUES (1, 30, 'Hosting'), (2, 304, 'Hosting'), (3, 309, 'Domain'), (4, 311, 'Invoice'), (5, 312, 'AddFunds');
