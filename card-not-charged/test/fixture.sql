-- Synthetic data only: the few WHMCS columns these queries read. Dates are relative to today, like the queries.
CREATE TABLE tblclients (id INT PRIMARY KEY, disableautocc INT);
CREATE TABLE tblpaymentgateways (id INT AUTO_INCREMENT PRIMARY KEY, gateway TEXT, setting TEXT, value TEXT);
CREATE TABLE tblpaymethods (id INT PRIMARY KEY, userid INT, payment_type VARCHAR(50), gateway_name VARCHAR(50), deleted_at TIMESTAMP NULL);
CREATE TABLE tblcreditcards (id INT AUTO_INCREMENT PRIMARY KEY, pay_method_id INT, expiry_date DATETIME);
CREATE TABLE tblhosting (id INT AUTO_INCREMENT PRIMARY KEY, userid INT, paymentmethod TEXT, amount DECIMAL(10,2), billingcycle TEXT, nextduedate DATE, domainstatus VARCHAR(20));
CREATE TABLE tblhostingaddons (id INT AUTO_INCREMENT PRIMARY KEY, userid INT, paymentmethod TEXT, recurring DECIMAL(10,2), billingcycle TEXT, nextduedate DATE, status VARCHAR(20));
CREATE TABLE tbldomains (id INT AUTO_INCREMENT PRIMARY KEY, userid INT, paymentmethod TEXT, recurringamount DECIMAL(10,2), nextduedate DATE, status VARCHAR(20), donotrenew INT);
CREATE TABLE tblinvoices (id INT PRIMARY KEY, userid INT, paymentmethod TEXT, duedate DATE, total DECIMAL(10,2), status VARCHAR(20), last_capture_attempt TIMESTAMP NULL);

SET SESSION sql_mode = ''; -- WHMCS stores an empty date as 0000-00-00
INSERT INTO tblpaymentgateways (gateway, setting, value) VALUES
 ('stripe', 'name', 'Credit Card'), ('stripe', 'type', 'CC'), ('stripe', 'note', 'CC'),
 ('banktransfer', 'name', 'Bank Transfer'), ('banktransfer', 'type', 'Invoices');

INSERT INTO tblclients VALUES
 (1, 0),   -- no card, never had one: query 1
 (2, 0),   -- expired card deleted: query 1, last_card_removed
 (3, 0),   -- card saved on the old gateway only: query 1, cards_on_other_gateways
 (4, 0),   -- healthy card
 (5, 0),   -- pays by bank transfer, no card: ignored
 (6, 0),   -- card expires before the renewal: query 2
 (7, 0),   -- two cards, both too short: query 2, longest expiry
 (8, 0),   -- default card too short, second one lasts: ignored
 (9, 0),   -- card too short, bank account saved too: ignored
 (10, 0),  -- card expires on the due date itself: ignored
 (11, 0),  -- card expires before a renewal 61 days away: ignored
 (12, 0),  -- card with no expiry date stored: ignored
 (13, 1),  -- auto charge off, card saved, invoice overdue: query 3
 (14, 1),  -- auto charge off, no card: query 3, not 1
 (15, 1),  -- auto charge off, card too short: query 3, not 2
 (16, 1),  -- auto charge off, pays by bank transfer: ignored
 (17, 0),  -- no card, nothing that renews: ignored
 (18, 0),  -- card stored in WHMCS itself (gateway name empty or NULL), too short: query 2
 (19, 0),  -- card already expired, invoice overdue: query 2, not 4
 (20, 1),  -- auto charge off, nothing that renews: ignored
 (21, 0),  -- card too short, nothing that renews: ignored
 (22, 0),  -- pays by bank transfer, short card stored in WHMCS: ignored
 (23, 0),  -- good card, but deleted: query 4 ignores it
 (24, 0);  -- bank account only, invoice overdue: query 4

INSERT INTO tblpaymethods VALUES
 (1,  2,  'RemoteCreditCard', 'stripe', TIMESTAMP(CURDATE() - INTERVAL 80 DAY, '09:00:00')),
 (2,  2,  'RemoteCreditCard', 'stripe', TIMESTAMP(CURDATE() - INTERVAL 20 DAY, '09:00:00')),
 (3,  3,  'RemoteCreditCard', 'oldgateway', NULL),
 (4,  4,  'RemoteCreditCard', 'stripe', NULL),
 (6,  6,  'RemoteCreditCard', 'stripe', NULL),
 (60, 6,  'RemoteCreditCard', 'stripe', TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '09:00:00')),   -- lasts longer, but deleted
 (61, 6,  'RemoteCreditCard', 'oldgateway', NULL),                                            -- lasts longer, but on the old gateway
 (7,  7,  'RemoteCreditCard', 'stripe', NULL),
 (70, 7,  'RemoteCreditCard', 'stripe', NULL),
 (8,  8,  'RemoteCreditCard', 'stripe', NULL),
 (80, 8,  'RemoteCreditCard', 'stripe', NULL),
 (9,  9,  'RemoteCreditCard', 'stripe', NULL),
 (90, 9,  'RemoteBankAccount', 'stripe', NULL),
 (10, 10, 'RemoteCreditCard', 'stripe', NULL),
 (11, 11, 'RemoteCreditCard', 'stripe', NULL),
 (12, 12, 'RemoteCreditCard', 'stripe', NULL),
 (13, 13, 'RemoteCreditCard', 'stripe', NULL),
 (130, 13, 'RemoteCreditCard', 'stripe', TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '09:00:00')),
 (131, 13, 'RemoteCreditCard', 'oldgateway', NULL),
 (15, 15, 'RemoteCreditCard', 'stripe', NULL),
 (18, 18, 'CreditCard', '', NULL),
 (180, 18, 'CreditCard', NULL, NULL),
 (19, 19, 'RemoteCreditCard', 'stripe', NULL),
 (21, 21, 'RemoteCreditCard', 'stripe', NULL),
 (22, 22, 'CreditCard', '', NULL),
 (23, 23, 'RemoteCreditCard', 'stripe', TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '09:00:00')),
 (24, 24, 'RemoteBankAccount', 'stripe', NULL);

INSERT INTO tblcreditcards (pay_method_id, expiry_date) VALUES
 (1, CURDATE() - INTERVAL 81 DAY), (2, CURDATE() - INTERVAL 21 DAY), (3, CURDATE() + INTERVAL 900 DAY), (4, CURDATE() + INTERVAL 900 DAY),
 (6, CURDATE() + INTERVAL 10 DAY), (60, CURDATE() + INTERVAL 900 DAY), (61, CURDATE() + INTERVAL 900 DAY),
 (7, CURDATE() + INTERVAL 5 DAY), (70, CURDATE() + INTERVAL 15 DAY),
 (8, CURDATE() + INTERVAL 5 DAY), (80, CURDATE() + INTERVAL 900 DAY),
 (9, CURDATE() + INTERVAL 5 DAY), (10, CURDATE() + INTERVAL 30 DAY), (11, CURDATE() + INTERVAL 5 DAY), (12, '0000-00-00'),
 (13, CURDATE() + INTERVAL 900 DAY), (130, CURDATE() + INTERVAL 900 DAY), (131, CURDATE() + INTERVAL 900 DAY),
 (15, CURDATE() + INTERVAL 5 DAY), (18, CURDATE() + INTERVAL 8 DAY), (180, CURDATE() + INTERVAL 9 DAY), (19, CURDATE() - INTERVAL 1 DAY),
 (21, CURDATE() + INTERVAL 5 DAY), (22, CURDATE() + INTERVAL 5 DAY), (23, CURDATE() + INTERVAL 900 DAY);

INSERT INTO tblhosting (userid, paymentmethod, amount, billingcycle, nextduedate, domainstatus) VALUES
 (1,  'stripe', 10.00, 'Monthly',      CURDATE() + INTERVAL 12 DAY, 'Active'),
 (1,  'stripe', 20.00, 'Annually',     CURDATE() + INTERVAL 200 DAY, 'Suspended'),
 (2,  'stripe', 10.00, 'Monthly',      CURDATE() - INTERVAL 3 DAY,  'Active'),
 (3,  'stripe', 10.00, 'Monthly',      CURDATE() + INTERVAL 12 DAY, 'Active'),
 (4,  'stripe', 10.00, 'Monthly',      CURDATE() + INTERVAL 12 DAY, 'Active'),
 (5,  'banktransfer', 10.00, 'Monthly', CURDATE() + INTERVAL 12 DAY, 'Active'),
 (6,  'stripe', 10.00, 'Monthly',      CURDATE() + INTERVAL 20 DAY, 'Active'),
 (6,  'stripe', 4.00,  'Monthly',      CURDATE() + INTERVAL 21 DAY, 'Suspended'),
 (6,  'stripe', 5.00,  'Monthly',      CURDATE() + INTERVAL 9 DAY,  'Active'),   -- renews while the card still works: not counted
 (6,  'stripe', 99.00, 'Annually',     CURDATE() + INTERVAL 300 DAY, 'Active'),  -- too far away: not counted
 (7,  'stripe', 10.00, 'Monthly',      CURDATE() + INTERVAL 60 DAY, 'Active'),
 (8,  'stripe', 10.00, 'Monthly',      CURDATE() + INTERVAL 20 DAY, 'Active'),
 (9,  'stripe', 10.00, 'Monthly',      CURDATE() + INTERVAL 20 DAY, 'Active'),
 (10, 'stripe', 10.00, 'Monthly',      CURDATE() + INTERVAL 30 DAY, 'Active'),
 (11, 'stripe', 10.00, 'Monthly',      CURDATE() + INTERVAL 61 DAY, 'Active'),
 (12, 'stripe', 10.00, 'Monthly',      CURDATE() + INTERVAL 20 DAY, 'Active'),
 (13, 'stripe', 10.00, 'Monthly',      CURDATE() + INTERVAL 7 DAY,  'Active'),
 (13, 'stripe', 4.00,  'Monthly',      CURDATE() + INTERVAL 9 DAY,  'Suspended'),
 (14, 'stripe', 10.00, 'Monthly',      CURDATE() + INTERVAL 3 DAY,  'Active'),
 (15, 'stripe', 10.00, 'Monthly',      CURDATE() + INTERVAL 20 DAY, 'Active'),
 (16, 'banktransfer', 10.00, 'Monthly', CURDATE() + INTERVAL 20 DAY, 'Active'),
 (17, 'stripe', 10.00, 'Monthly',      CURDATE() + INTERVAL 20 DAY, 'Terminated'),
 (22, 'banktransfer', 10.00, 'Monthly', CURDATE() + INTERVAL 20 DAY, 'Active'),
 (17, 'stripe', 10.00, 'One Time',     CURDATE() + INTERVAL 20 DAY, 'Active'),
 (17, 'stripe', 10.00, 'Free Account', CURDATE() + INTERVAL 20 DAY, 'Active'),
 (17, 'stripe', 0.00,  'Monthly',      CURDATE() + INTERVAL 20 DAY, 'Active'),
 (18, 'stripe', 10.00, 'Monthly',      CURDATE() + INTERVAL 40 DAY, 'Active'),
 (19, 'stripe', 10.00, 'Monthly',      CURDATE() - INTERVAL 2 DAY,  'Active');
INSERT INTO tblhostingaddons (userid, paymentmethod, recurring, billingcycle, nextduedate, status) VALUES
 (1,  'stripe', 3.00, 'Monthly',  CURDATE() + INTERVAL 11 DAY, 'Active'),
 (6,  'stripe', 3.00, 'Monthly',  CURDATE() + INTERVAL 19 DAY, 'Suspended'),
 (13, 'stripe', 3.00, 'Monthly',  CURDATE() + INTERVAL 5 DAY,  'Suspended'),
 (17, 'stripe', 3.00, 'Monthly',  CURDATE() + INTERVAL 20 DAY, 'Cancelled'),
 (17, 'stripe', 3.00, 'One Time', CURDATE() + INTERVAL 20 DAY, 'Active'),
 (17, 'stripe', 3.00, 'Free',     CURDATE() + INTERVAL 20 DAY, 'Active'),
 (17, 'stripe', 0.00, 'Monthly',  CURDATE() + INTERVAL 20 DAY, 'Active');
INSERT INTO tbldomains (userid, paymentmethod, recurringamount, nextduedate, status, donotrenew) VALUES
 (1,  'stripe', 15.00, CURDATE() + INTERVAL 90 DAY, 'Active', 0),
 (6,  'stripe', 15.00, CURDATE() + INTERVAL 25 DAY, 'Active', 0),
 (13, 'stripe', 15.00, CURDATE() + INTERVAL 25 DAY, 'Active', 0),
 (17, 'stripe', 15.00, CURDATE() + INTERVAL 25 DAY, 'Active', 1),
 (17, 'stripe', 0.00,  CURDATE() + INTERVAL 25 DAY, 'Active', 0),
 (17, 'stripe', 15.00, CURDATE() + INTERVAL 25 DAY, 'Cancelled', 0);

-- Clients 20 and 21 hold the same items that never renew as client 17.
INSERT INTO tblhosting (userid, paymentmethod, amount, billingcycle, nextduedate, domainstatus)
  SELECT c.id, h.paymentmethod, h.amount, h.billingcycle, h.nextduedate, h.domainstatus FROM tblhosting h JOIN tblclients c ON c.id IN (20, 21) WHERE h.userid = 17;
INSERT INTO tblhostingaddons (userid, paymentmethod, recurring, billingcycle, nextduedate, status)
  SELECT c.id, a.paymentmethod, a.recurring, a.billingcycle, a.nextduedate, a.status FROM tblhostingaddons a JOIN tblclients c ON c.id IN (20, 21) WHERE a.userid = 17;
INSERT INTO tbldomains (userid, paymentmethod, recurringamount, nextduedate, status, donotrenew)
  SELECT c.id, d.paymentmethod, d.recurringamount, d.nextduedate, d.status, d.donotrenew FROM tbldomains d JOIN tblclients c ON c.id IN (20, 21) WHERE d.userid = 17;

INSERT INTO tblinvoices VALUES
 (101, 4,  'stripe', CURDATE() - INTERVAL 3 DAY, 10.00, 'Unpaid', TIMESTAMP(CURDATE() - INTERVAL 1 DAY, '09:00:00')),  -- declined: query 4
 (102, 9,  'stripe', CURDATE() - INTERVAL 9 DAY, 10.00, 'Unpaid', '0000-00-00 00:00:00'),                              -- never tried: query 4
 (103, 12, 'stripe', CURDATE() - INTERVAL 1 DAY, 10.00, 'Unpaid', NULL),                                               -- never tried, expiry unknown: query 4
 (104, 4,  'stripe', CURDATE(),                  10.00, 'Unpaid', NULL),                                               -- due today: ignored
 (105, 4,  'stripe', CURDATE() - INTERVAL 3 DAY, 10.00, 'Paid',   NULL),
 (106, 4,  'stripe', CURDATE() - INTERVAL 3 DAY, 0.00,  'Unpaid', NULL),
 (107, 22, 'banktransfer', CURDATE() - INTERVAL 3 DAY, 10.00, 'Unpaid', NULL),
 (113, 23, 'stripe', CURDATE() - INTERVAL 3 DAY, 10.00, 'Unpaid', NULL),
 (114, 24, 'stripe', CURDATE() - INTERVAL 2 DAY, 10.00, 'Unpaid', NULL),
 (108, 13, 'stripe', CURDATE() - INTERVAL 3 DAY, 10.00, 'Unpaid', NULL),                                               -- auto charge off: ignored
 (109, 2,  'stripe', CURDATE() - INTERVAL 3 DAY, 10.00, 'Unpaid', NULL),                                               -- card deleted: ignored
 (110, 3,  'stripe', CURDATE() - INTERVAL 3 DAY, 10.00, 'Unpaid', NULL),                                               -- card on the old gateway: ignored
 (111, 19, 'stripe', CURDATE() - INTERVAL 2 DAY, 10.00, 'Unpaid', NULL),                                               -- card expired: ignored
 (112, 18, 'stripe', CURDATE() - INTERVAL 4 DAY, 10.00, 'Unpaid', NULL);                                               -- card stored in WHMCS itself: query 4
