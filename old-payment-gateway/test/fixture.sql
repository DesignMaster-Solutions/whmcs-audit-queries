-- Synthetic data only: the few WHMCS columns these queries read.
CREATE TABLE tblpaymentgateways (id INT AUTO_INCREMENT PRIMARY KEY, gateway TEXT NOT NULL, setting TEXT NOT NULL, value TEXT NOT NULL);
CREATE TABLE tblclients (id INT PRIMARY KEY, status VARCHAR(20), defaultgateway TEXT NOT NULL);
CREATE TABLE tblinvoices (id INT PRIMARY KEY, userid INT, duedate DATE, total DECIMAL(16,2), status VARCHAR(20), paymentmethod TEXT NOT NULL);
CREATE TABLE tblhosting (id INT PRIMARY KEY, userid INT, domain TEXT, domainstatus VARCHAR(20), billingcycle TEXT, nextduedate DATE, amount DECIMAL(16,2), paymentmethod TEXT NOT NULL, subscriptionid TEXT);
CREATE TABLE tbladdons (id INT PRIMARY KEY, name TEXT);
CREATE TABLE tblhostingaddons (id INT PRIMARY KEY, userid INT, addonid INT, name TEXT, status VARCHAR(20), billingcycle TEXT, nextduedate DATE, recurring DECIMAL(16,2), paymentmethod TEXT NOT NULL, subscriptionid TEXT);
CREATE TABLE tbldomains (id INT PRIMARY KEY, userid INT, domain TEXT, status VARCHAR(20), nextduedate DATE, recurringamount DECIMAL(16,2), donotrenew INT, paymentmethod TEXT NOT NULL, subscriptionid TEXT);
CREATE TABLE tblpaymethods (id INT PRIMARY KEY, userid INT, payment_type VARCHAR(255), gateway_name VARCHAR(255) NOT NULL, created_at DATETIME, deleted_at DATETIME NULL);

INSERT INTO tblpaymentgateways (gateway, setting, value) VALUES
 ('stripe', 'name', 'Credit Card'), ('stripe', 'type', 'CC'), ('stripe', 'visible', 'on'),
 ('banktransfer', 'name', 'Bank Transfer'), ('banktransfer', 'visible', ''),       -- hidden but active: still works
 ('paypal', 'name', 'PayPal'),                                                    -- not offered, no PayPal Payments: query 6
 ('paypal_ppcpv', 'visible', ''),                                                  -- PayPal Payments without a name: not active
 ('paypalcheckout', 'name', 'PayPal Checkout'), ('paypalcheckout', 'visible', 'on'), -- still offered: query 6
 ('oldgate', 'convertto', '');                                                     -- a setting left behind, no name: not active
INSERT INTO tblclients VALUES
 (1, 'Active', 'stripe'), (2, 'Active', 'oldgate'), (3, 'Inactive', 'gone'), (4, 'Closed', 'gone'),
 (5, 'Active', ''),             -- no default: normal
 (6, 'Active', 'banktransfer'), (7, 'Active', 'gone'), (8, 'Active', 'stripe');
INSERT INTO tblinvoices VALUES
 (101, 1, '2026-06-20', 10, 'Unpaid', 'stripe'),
 (102, 2, '2026-06-15', 20, 'Unpaid', 'oldgate'),       -- query 1
 (103, 3, '2026-06-10', 30, 'Unpaid', 'gone'),          -- query 1
 (104, 5, '2026-06-12', 40, 'Unpaid', ''),              -- no gateway at all: query 1
 (105, 3, '2026-06-01', 50, 'Paid', 'gone'),            -- history: ignored
 (106, 3, '2026-06-01', 0, 'Unpaid', 'gone'),           -- nothing to pay: ignored
 (107, 6, '2026-06-01', 60, 'Unpaid', 'banktransfer'),
 (108, 7, '2026-06-05', 70, 'Unpaid', 'paypal'),        -- query 5
 (109, 7, '2026-05-05', 70, 'Paid', 'paypal'),          -- ignored
 (110, 7, '2026-05-01', 0, 'Unpaid', 'paypal');         -- ignored
INSERT INTO tblhosting VALUES
 (1, 1, 'fine.example', 'Active', 'Monthly', '2026-07-01', 10, 'stripe', ''),
 (2, 2, 'removed.example', 'Active', 'Monthly', '2026-07-09', 10, 'oldgate', ''),       -- query 2
 (3, 2, 'suspended.example', 'Suspended', 'Annually', '2026-07-02', 90, 'gone', ''),    -- query 2
 (4, 2, 'closed.example', 'Cancelled', 'Monthly', '2026-07-01', 10, 'gone', ''),
 (5, 2, 'free.example', 'Active', 'Free Account', '2026-07-01', 5, 'gone', ''),
 (6, 2, 'once.example', 'Active', 'One Time', '2026-07-01', 5, 'gone', ''),
 (7, 2, 'zero.example', 'Active', 'Monthly', '2026-07-01', 0, 'gone', ''),
 (8, 7, 'basic.example', 'Active', 'Monthly', '2026-07-05', 10, 'paypal', 'I-AAA1'),    -- query 5
 (9, 7, 'checkout.example', 'Suspended', 'Monthly', '2026-07-06', 10, 'paypalcheckout', NULL), -- query 5, its own row
 (10, 8, 'closedpaypal.example', 'Terminated', 'Monthly', '2026-07-01', 10, 'paypal', 'I-AAA2'),
 (11, 8, 'freepaypal.example', 'Active', 'Free Account', '2026-07-01', 5, 'paypal', ''),
 (12, 8, 'oncepaypal.example', 'Active', 'One Time', '2026-07-01', 5, 'paypal', ''),
 (13, 8, 'zeropaypal.example', 'Active', 'Monthly', '2026-07-01', 0, 'paypal', '');
INSERT INTO tbladdons VALUES (1, 'Daily backup');
INSERT INTO tblhostingaddons VALUES
 (1, 2, 1, '', 'Active', 'Monthly', '2026-07-03', 3, 'gone', ''),                       -- query 2, named by its product add-on
 (2, 2, 0, 'Extra IP', 'Suspended', 'Monthly', '2026-07-03', 4, 'gone', ''),            -- query 2, name typed by hand
 (3, 2, 1, '', 'Cancelled', 'Monthly', '2026-07-01', 3, 'gone', ''),
 (4, 2, 1, '', 'Active', 'Free', '2026-07-01', 3, 'gone', ''),
 (5, 2, 1, '', 'Active', 'One Time', '2026-07-01', 3, 'gone', ''),
 (6, 2, 1, '', 'Active', 'Free Account', '2026-07-01', 3, 'gone', ''),
 (7, 2, 1, '', 'Active', 'Monthly', '2026-07-01', 0, 'gone', ''),
 (8, 6, 1, '', 'Active', 'Monthly', '2026-07-08', 3, 'paypal', NULL),                   -- query 5
 (9, 6, 1, '', 'Suspended', 'Monthly', '2026-07-09', 3, 'paypal', 'I-AAA3'),            -- query 5
 (10, 8, 1, '', 'Cancelled', 'Monthly', '2026-07-01', 3, 'paypal', ''),
 (11, 8, 1, '', 'Active', 'Free', '2026-07-01', 3, 'paypal', ''),
 (12, 8, 1, '', 'Active', 'One Time', '2026-07-01', 3, 'paypal', ''),
 (13, 8, 1, '', 'Active', 'Free Account', '2026-07-01', 3, 'paypal', ''),
 (14, 8, 1, '', 'Active', 'Monthly', '2026-07-01', 0, 'paypal', '');
INSERT INTO tbldomains VALUES
 (1, 3, 'domain.example', 'Active', '2026-07-01', 15, 0, 'gone', ''),                   -- query 2
 (2, 3, 'leaving.example', 'Active', '2026-07-01', 15, 1, 'gone', ''),                  -- Do Not Renew: ignored
 (3, 3, 'expired.example', 'Expired', '2026-07-01', 15, 0, 'gone', ''),
 (4, 3, 'freedomain.example', 'Active', '2026-07-01', 0, 0, 'gone', ''),
 (5, 5, 'paypaldomain.example', 'Active', '2026-07-04', 15, 0, 'paypal', NULL),         -- query 5
 (6, 8, 'leavingpaypal.example', 'Active', '2026-07-01', 15, 1, 'paypal', ''),
 (7, 8, 'expiredpaypal.example', 'Expired', '2026-07-01', 15, 0, 'paypal', ''),
 (8, 8, 'freepaypal.example', 'Active', '2026-07-01', 0, 0, 'paypal', ''),
 (9, 5, 'okdomain.example', 'Active', '2026-07-20', 15, 0, 'stripe', '');
INSERT INTO tblpaymethods VALUES
 (1, 1, 'RemoteCreditCard', 'stripe', '2026-01-01 10:00:00', NULL),
 (2, 1, 'RemoteCreditCard', 'gone', '2024-01-02 10:00:00', NULL),   -- query 4, has a card that works
 (3, 2, 'RemoteCreditCard', 'oldgate', '2024-01-03 10:00:00', NULL), -- query 4, nothing else
 (4, 2, 'RemoteCreditCard', 'stripe', '2024-01-04 10:00:00', '2025-01-01 10:00:00'), -- deleted: does not count as other_saved
 (5, 4, 'RemoteCreditCard', 'gone', '2024-01-05 10:00:00', NULL),   -- closed client: ignored
 (6, 5, 'CreditCard', '', '2024-01-06 10:00:00', NULL),             -- stored in WHMCS itself, no gateway: ignored
 (7, 5, 'RemoteBankAccount', 'gone', '2024-01-07 10:00:00', NULL),  -- query 4, has a local card
 (8, 6, 'RemoteCreditCard', 'gone', '2024-01-08 10:00:00', '2025-01-01 10:00:00'); -- deleted: ignored
