-- Synthetic data only: the few WHMCS columns these queries read.
CREATE TABLE tblclients (id INT PRIMARY KEY, currency INT);
CREATE TABLE tblproducts (id INT PRIMARY KEY, name TEXT);
CREATE TABLE tblpricing (id INT AUTO_INCREMENT PRIMARY KEY, type VARCHAR(20), currency INT, relid INT, monthly DECIMAL(16,2), quarterly DECIMAL(16,2), semiannually DECIMAL(16,2), annually DECIMAL(16,2), biennially DECIMAL(16,2), triennially DECIMAL(16,2));
CREATE TABLE tblpromotions (id INT PRIMARY KEY, code TEXT, type TEXT, recurring INT, value DECIMAL(16,2), cycles TEXT, appliesto TEXT, recurfor INT);
CREATE TABLE tblhosting (id INT PRIMARY KEY, userid INT, packageid INT, promoid INT, domainstatus VARCHAR(20), billingcycle TEXT, nextduedate DATE, amount DECIMAL(16,2), qty INT);
CREATE TABLE tblhostingconfigoptions (id INT PRIMARY KEY, relid INT, configid INT, optionid INT, qty INT);
CREATE TABLE tblinvoices (id INT PRIMARY KEY, userid INT, status VARCHAR(20));
CREATE TABLE tblinvoiceitems (id INT AUTO_INCREMENT PRIMARY KEY, invoiceid INT, type VARCHAR(30), relid INT, description TEXT, amount DECIMAL(16,2));

INSERT INTO tblclients VALUES (1, 1), (2, 2);
INSERT INTO tblproducts VALUES (1, 'Shared Hosting'), (2, 'VPS'), (3, 'Free Plan');
INSERT INTO tblpricing (type, currency, relid, monthly, quarterly, semiannually, annually, biennially, triennially) VALUES
 ('product', 1, 1, 10, 30, 60, 100, 190, 280), ('product', 2, 1, 50, 150, 300, 500, 950, 1400), ('product', 1, 3, 0, 0, 0, 0, 0, 0), ('addon', 1, 1, 1, 1, 1, 1, 1, 1);
INSERT INTO tblpromotions VALUES
 (1, 'THREE20', 'Percentage', 1, 20, '', '1', 3),
 (2, 'FOREVER20', 'Percentage', 1, 20, 'Monthly,Annually', '1,2,3', 0),
 (3, 'WELCOME20', 'Percentage', 0, 20, '', '1', 0),
 (4, 'TWOOFF', 'Fixed Amount', 1, 2, '', '1', 0),
 (5, 'NOSETUP', 'Free Setup', 1, 100, '', '1', 0),
 (6, 'ZERO', 'Percentage', 1, 0, '', '1', 0),
 (7, 'VPSONLY', 'Percentage', 1, 20, '', '2', 0),
 (8, 'YEARLY20', 'Percentage', 1, 20, 'Annually', '1', 0),
 (9, 'ONCE', 'Percentage', 0, 20, '', '1', 1);
INSERT INTO tblhosting VALUES
 -- query 1: the code is gone
 (101, 1, 1, 0, 'Active', 'Monthly', '2027-01-05', 8, 1),       -- removed, still at 8: listed
 (102, 1, 1, 99, 'Suspended', 'Monthly', '2027-01-06', 0, 1),   -- deleted 100% code, still free: listed first
 (103, 1, 1, 0, 'Active', 'Monthly', '2027-01-05', 10, 1),      -- removed and set back to 10
 (104, 1, 1, 0, 'Cancelled', 'Monthly', '2027-01-05', 8, 1),
 (105, 1, 1, 0, 'Active', 'One Time', '2027-01-05', 8, 1),
 (106, 1, 1, 0, 'Active', 'Free Account', '2027-01-05', 0, 1),
 (107, 1, 1, 0, 'Active', 'Monthly', '2027-01-05', 8, 1),       -- its only discounted invoice was cancelled
 (108, 1, 1, 0, 'Active', 'Monthly', '2027-01-05', 25, 1),      -- moved from yearly to monthly: another price, not this trap
 (109, 1, 1, 0, 'Active', 'Monthly', '2027-01-05', 8, 1),       -- a positive promo line is not a discount
 -- queries 2 and 4: the limit
 (201, 1, 1, 1, 'Active', 'Monthly', '2027-01-07', 8, 1),       -- 3 of 3, then billed 8 with no discount line: query 2
 (202, 1, 1, 3, 'Suspended', 'Monthly', '2027-01-08', 7, 1),    -- first payment only, renewed at 7: query 2, loses more
 (203, 1, 1, 1, 'Active', 'Monthly', '2027-01-07', 10, 1),      -- 3 of 3, back to 10
 (204, 1, 1, 1, 'Active', 'Monthly', '2027-02-09', 8, 1),       -- 3 of 3, nothing billed since: query 4
 (205, 1, 1, 1, 'Active', 'Monthly', '2027-01-07', 8, 1),       -- 2 of 3, one of them billed without the discount
 (206, 1, 1, 1, 'Cancelled', 'Monthly', '2027-01-07', 8, 1),
 (207, 1, 1, 1, 'Active', 'One Time', '2027-01-07', 8, 1),
 (208, 1, 1, 1, 'Active', 'Free Account', '2027-01-07', 8, 1),
 (209, 1, 1, 2, 'Active', 'Monthly', '2027-01-07', 8, 1),       -- no limit: the discount is for life
 (210, 1, 1, 1, 'Active', 'Monthly', '2027-01-20', 8, 1),       -- 3 of 3, the later invoice was cancelled: query 4, due first
 (211, 1, 1, 1, 'Suspended', 'Monthly', '2027-01-07', 8, 1),    -- 3 of 3, suspended: nobody to warn
 (212, 1, 1, 1, 'Cancelled', 'Monthly', '2027-01-07', 8, 1),
 (213, 1, 1, 1, 'Active', 'One Time', '2027-01-07', 8, 1),
 (214, 1, 1, 1, 'Active', 'Free Account', '2027-01-07', 8, 1),
 (215, 1, 1, 3, 'Active', 'Monthly', '2027-01-07', 10, 1),      -- first payment only, no renewal yet: price is already 10
 (216, 1, 1, 1, 'Active', 'Monthly', '2027-01-07', 8, 1),       -- three discounts, but from another code
 (217, 1, 1, 1, 'Active', 'Monthly', '2027-01-07', 8, 1),       -- 2 of 3: the third line was a surcharge, not a discount
 (218, 1, 1, 1, 'Active', 'Monthly', '2027-01-07', 8, 1),       -- same, nothing billed since
 (220, 1, 1, 1, 'Active', 'Monthly', '2027-01-07', 9, 1),       -- 3 of 3, then somebody chose another price
 (221, 1, 1, 1, 'Active', 'Monthly', '2027-01-07', 8, 1),       -- three discounts from another code, then none
 (222, 1, 1, 1, 'Active', 'Monthly', '2027-01-07', 8, 1),       -- 2 of 3, two lines on the first invoice
 (223, 1, 1, 1, 'Active', 'Monthly', '2027-01-07', 8, 1),       -- same, nothing billed since
 (224, 1, 1, 9, 'Active', 'Monthly', '2027-01-07', 10, 1),      -- not recurring, a Recur For left behind
 -- query 3: more than allowed
 (301, 1, 1, 1, 'Active', 'Monthly', '2027-01-10', 8, 1),       -- 4 of 3
 (306, 1, 1, 1, 'Cancelled', 'Monthly', '2027-01-10', 8, 1),    -- 3 of 3 plus one surcharge line
 (302, 1, 1, 0, 'Cancelled', 'Monthly', '2027-01-10', 10, 1),   -- 5 of 1, code already off the service
 (303, 1, 1, 1, 'Active', 'Monthly', '2027-01-10', 8, 1),       -- the 4th was cancelled: query 4
 (304, 1, 1, 2, 'Active', 'Monthly', '2027-01-10', 8, 1),       -- no limit, 4 times
 (305, 1, 1, 3, 'Active', 'Monthly', '2027-01-10', 10, 1),      -- two lines on one invoice count once
 -- query 5: attached and never recalculated
 (401, 1, 1, 2, 'Active', 'Monthly', '2027-01-12', 10, 1),      -- listed
 (402, 2, 1, 4, 'Suspended', 'Annually', '2027-01-11', 1000, 2), -- listed: second currency, quantity 2
 (403, 1, 1, 2, 'Active', 'Monthly', '2027-01-12', 8, 1),       -- recalculated
 (404, 1, 1, 2, 'Active', 'Monthly', '2027-01-12', 14, 1),      -- has configurable options
 (405, 1, 1, 5, 'Active', 'Monthly', '2027-01-12', 10, 1),      -- setup only
 (406, 1, 1, 6, 'Active', 'Monthly', '2027-01-12', 10, 1),      -- worth nothing
 (407, 1, 1, 7, 'Active', 'Monthly', '2027-01-12', 10, 1),      -- not for this product
 (408, 1, 1, 8, 'Active', 'Monthly', '2027-01-12', 10, 1),      -- not for this cycle
 (409, 1, 1, 3, 'Active', 'Monthly', '2027-01-12', 10, 1),      -- first payment only
 (410, 1, 1, 2, 'Cancelled', 'Monthly', '2027-01-12', 10, 1),
 (411, 2, 1, 2, 'Active', 'Monthly', '2027-01-12', 40, 1),      -- 40 of 50 in its own currency
 (412, 1, 1, 1, 'Active', 'Monthly', '2027-01-13', 10, 1),      -- 2 used, 1 cancelled, of 3: listed
 (413, 1, 1, 2, 'Active', 'Free Account', '2027-01-12', 0, 1),
 (414, 1, 3, 2, 'Active', 'Monthly', '2027-01-12', 0, 1),       -- costs nothing anyway
 (415, 1, 2, 2, 'Active', 'Monthly', '2027-01-12', 40, 1);      -- recalculated, dearer product
INSERT INTO tblhostingconfigoptions VALUES (1, 404, 1, 1, 1);
-- (service, code, full price, discount, status) x how many invoices, in order; code '' = billed with no discount line
CREATE TABLE seed (id INT AUTO_INCREMENT PRIMARY KEY, sid INT, code VARCHAR(20), full DECIMAL(16,2), off DECIMAL(16,2), status VARCHAR(20));
INSERT INTO seed (sid, code, full, off, status) VALUES
 (101, 'FOREVER20', 10, -5, 'Paid'), (101, 'FOREVER20', 10, -2, 'Paid'), (101, '', 8, 0, 'Paid'), (102, 'GONE', 10, -10, 'Paid'), (103, 'GONE', 10, -2, 'Paid'),
 (104, 'GONE', 10, -2, 'Paid'), (105, 'GONE', 10, -2, 'Paid'), (106, 'GONE', 10, -10, 'Paid'), (107, 'GONE', 10, -2, 'Cancelled'),
 (108, 'GONE', 100, -20, 'Paid'), (109, 'GONE', 5, 3, 'Paid'),
 (201, 'THREE20', 10, -2, 'Paid'), (201, 'THREE20', 10, -2, 'Paid'), (201, 'THREE20', 10, -2, 'Paid'), (201, '', 8, 0, 'Unpaid'),
 (202, 'WELCOME20', 10, -3, 'Paid'), (202, '', 7, 0, 'Paid'),
 (203, 'THREE20', 10, -2, 'Paid'), (203, 'THREE20', 10, -2, 'Paid'), (203, 'THREE20', 10, -2, 'Paid'), (203, '', 10, 0, 'Paid'),
 (204, 'THREE20', 10, -2, 'Paid'), (204, 'THREE20', 10, -2, 'Paid'), (204, 'THREE20', 10, -2, 'Unpaid'),
 (205, 'THREE20', 10, -2, 'Paid'), (205, 'THREE20', 10, -2, 'Paid'), (205, '', 8, 0, 'Paid'),
 (206, 'THREE20', 10, -2, 'Paid'), (206, 'THREE20', 10, -2, 'Paid'), (206, 'THREE20', 10, -2, 'Paid'), (206, '', 8, 0, 'Paid'),
 (207, 'THREE20', 10, -2, 'Paid'), (207, 'THREE20', 10, -2, 'Paid'), (207, 'THREE20', 10, -2, 'Paid'), (207, '', 8, 0, 'Paid'),
 (208, 'THREE20', 10, -2, 'Paid'), (208, 'THREE20', 10, -2, 'Paid'), (208, 'THREE20', 10, -2, 'Paid'), (208, '', 8, 0, 'Paid'),
 (209, 'FOREVER20', 10, -2, 'Paid'), (209, 'FOREVER20', 10, -2, 'Paid'), (209, '', 8, 0, 'Paid'),
 (210, 'THREE20', 10, -2, 'Paid'), (210, 'THREE20', 10, -2, 'Paid'), (210, 'THREE20', 10, -2, 'Paid'), (210, '', 8, 0, 'Cancelled'),
 (211, 'THREE20', 10, -2, 'Paid'), (211, 'THREE20', 10, -2, 'Paid'), (211, 'THREE20', 10, -2, 'Paid'),
 (212, 'THREE20', 10, -2, 'Paid'), (212, 'THREE20', 10, -2, 'Paid'), (212, 'THREE20', 10, -2, 'Paid'),
 (213, 'THREE20', 10, -2, 'Paid'), (213, 'THREE20', 10, -2, 'Paid'), (213, 'THREE20', 10, -2, 'Paid'),
 (214, 'THREE20', 10, -2, 'Paid'), (214, 'THREE20', 10, -2, 'Paid'), (214, 'THREE20', 10, -2, 'Paid'),
 (215, 'WELCOME20', 10, -2, 'Paid'),
 (216, 'FOREVER20', 10, -2, 'Paid'), (216, 'FOREVER20', 10, -2, 'Paid'), (216, 'FOREVER20', 10, -2, 'Paid'),
 (301, 'THREE20', 10, -2, 'Paid'), (301, 'THREE20', 10, -2, 'Paid'), (301, 'THREE20', 10, -2, 'Paid'), (301, 'THREE20', 10, -2, 'Paid'), (301, '', 10, 0, 'Paid'),
 (217, 'THREE20', 10, -2, 'Paid'), (217, 'THREE20', 10, -2, 'Paid'), (217, 'THREE20', 5, 3, 'Paid'), (217, '', 8, 0, 'Paid'),
 (218, 'THREE20', 10, -2, 'Paid'), (218, 'THREE20', 10, -2, 'Paid'), (218, 'THREE20', 5, 3, 'Paid'),
 (220, 'THREE20', 10, -2, 'Paid'), (220, 'THREE20', 10, -2, 'Paid'), (220, 'THREE20', 10, -2, 'Paid'), (220, '', 9, 0, 'Paid'),
 (221, 'FOREVER20', 10, -2, 'Paid'), (221, 'FOREVER20', 10, -2, 'Paid'), (221, 'FOREVER20', 10, -2, 'Paid'), (221, '', 8, 0, 'Paid'),
 (222, 'THREE20', 10, -2, 'Paid'), (222, 'THREE20', 10, -2, 'Paid'), (222, '', 8, 0, 'Paid'),
 (223, 'THREE20', 10, -2, 'Paid'), (223, 'THREE20', 10, -2, 'Paid'),
 (224, 'ONCE', 10, -2, 'Paid'),
 (306, 'THREE20', 10, -2, 'Paid'), (306, 'THREE20', 10, -2, 'Paid'), (306, 'THREE20', 10, -2, 'Paid'), (306, 'THREE20', 5, 3, 'Paid'),
 (302, 'WELCOME20', 10, -2, 'Paid'), (302, 'WELCOME20', 10, -2, 'Paid'), (302, 'WELCOME20', 10, -2, 'Paid'), (302, 'WELCOME20', 10, -2, 'Paid'), (302, 'WELCOME20', 10, -2, 'Paid'),
 (303, 'THREE20', 10, -2, 'Paid'), (303, 'THREE20', 10, -2, 'Paid'), (303, 'THREE20', 10, -2, 'Paid'), (303, 'THREE20', 10, -2, 'Cancelled'),
 (304, 'FOREVER20', 10, -2, 'Paid'), (304, 'FOREVER20', 10, -2, 'Paid'), (304, 'FOREVER20', 10, -2, 'Paid'), (304, 'FOREVER20', 10, -2, 'Paid'),
 (305, 'WELCOME20', 10, -1, 'Paid'),
 (412, 'THREE20', 10, -2, 'Paid'), (412, 'THREE20', 10, -2, 'Paid'), (412, 'THREE20', 10, -2, 'Cancelled');
INSERT INTO tblinvoices SELECT id, 1, status FROM seed;
INSERT INTO tblinvoiceitems (invoiceid, type, relid, description, amount) SELECT id, 'Hosting', sid, 'Shared Hosting', full FROM seed;
INSERT INTO tblinvoiceitems (invoiceid, type, relid, description, amount) SELECT id, 'PromoHosting', sid, CONCAT('Promotional Code: ', code, ' - 20.00% Recurring Discount'), off FROM seed WHERE code <> '';
-- Setup fees and an add-on with the same number as a service must not be mixed in; and a second promo line on one invoice.
INSERT INTO tblinvoiceitems (invoiceid, type, relid, description, amount) SELECT id, 'Setup', sid, 'Setup Fee', 50 FROM seed WHERE sid IN (101, 201, 204);
INSERT INTO tblinvoiceitems (invoiceid, type, relid, description, amount) SELECT id, 'Addon', sid, 'Addon', 3 FROM seed WHERE sid IN (101, 201, 204);
INSERT INTO tblinvoiceitems (invoiceid, type, relid, description, amount) SELECT id, 'PromoHosting', sid, 'Promotional Code: WELCOME20 - 20.00% One Time Discount', -1 FROM seed WHERE sid = 305;
INSERT INTO tblinvoiceitems (invoiceid, type, relid, description, amount) SELECT MIN(id), 'PromoHosting', sid, 'Promotional Code: THREE20 - 20.00% Recurring Discount', -1 FROM seed WHERE sid IN (222, 223, 412) GROUP BY sid;
-- Two later invoices for an add-on and a discounted domain whose numbers are the same as a service's: they say nothing about the service.
INSERT INTO tblinvoices VALUES (900, 1, 'Paid'), (901, 1, 'Paid');
INSERT INTO tblinvoiceitems (invoiceid, type, relid, description, amount) VALUES (900, 'Addon', 204, 'Addon', 3);
INSERT INTO tblinvoiceitems (invoiceid, type, relid, description, amount)
 SELECT i.id, 'PromoDomain', h.id, 'Promotional Code: THREE20 - 20.00% Recurring Discount', -3 FROM tblinvoices i JOIN tblhosting h WHERE i.id >= 900 AND h.id IN (101, 201, 204, 205, 412);
DROP TABLE seed;
