-- Synthetic data only: the few WHMCS columns these queries read. Invoices are dated relative to today, like query 5.
CREATE TABLE tblhosting (id INT PRIMARY KEY, userid INT, domain VARCHAR(100), domainstatus VARCHAR(20), amount DECIMAL(16,2), paymentmethod TEXT, subscriptionid TEXT);
CREATE TABLE tbladdons (id INT PRIMARY KEY, name VARCHAR(100));
CREATE TABLE tblhostingaddons (id INT PRIMARY KEY, userid INT, addonid INT, name VARCHAR(100), status VARCHAR(20), recurring DECIMAL(16,2), paymentmethod TEXT, subscriptionid VARCHAR(128));
CREATE TABLE tbldomains (id INT PRIMARY KEY, userid INT, domain VARCHAR(100), status VARCHAR(20), recurringamount DECIMAL(16,2), paymentmethod TEXT, subscriptionid TEXT);
CREATE TABLE tblinvoices (id INT PRIMARY KEY, userid INT, status VARCHAR(20), duedate DATE, total DECIMAL(16,2));
CREATE TABLE tblinvoiceitems (id INT AUTO_INCREMENT PRIMARY KEY, invoiceid INT, type VARCHAR(30), relid INT);
CREATE TABLE tblaccounts (id INT PRIMARY KEY, userid INT, gateway VARCHAR(50), date DATETIME, transid VARCHAR(50), amountin DECIMAL(16,2), amountout DECIMAL(16,2), invoiceid INT);

INSERT INTO tblhosting VALUES
 (1,  1, 'cancelled.example',   'Cancelled',  10, 'stripe',         'I-AAA1'),    -- closed, ID still stored: query 1
 (2,  1, 'cleared.example',     'Cancelled',  10, 'paypal',         ''),          -- closed, WHMCS cleared the ID: ignored
 (3,  2, 'halfclosed.example',  'Active',     20, 'paypalcheckout', 'I-BBB2'),    -- open, shares its subscription with a closed add-on and a pending domain
 (4,  3, 'nowcard.example',     'Active',     30, 'stripe',         'I-CCC3'),    -- moved to a card, ID still stored: query 2
 (5,  3, 'stripesub.example',   'Active',     30, 'stripe',         'sub_1Example'), -- the card gateway's own subscription: ignored
 (6,  4, 'priceup.example',     'Active',     15, 'paypal',         'I-DDD4'),    -- subscription pays the old 10.00: query 4
 (7,  5, 'stopped.example',     'Suspended',  40, 'paypal',         'S-EEE5'),    -- overdue, nothing arrived: query 5
 (8,  9, 'terminated.example',  'Terminated', 12, '2checkout',      '9093000001'), -- another gateway, closed: query 1
 (9,  4, 'second.example',      'Active',      5, 'paypal',         'I-DDD5'),    -- on the same part-paid invoice as service 6
 (10, 5, 'nosub.example',       'Active',     40, 'paypal',         ''),          -- pays each invoice by hand: ignored
 (11, 5, 'closedowing.example', 'Fraud',      40, 'paypal',         'I-FFF6'),    -- closed with an open invoice: query 1, not query 5
 (12, 3, 'pendingcard.example', 'Pending',    30, 'banktransfer',   'S-GGG7'),    -- legacy S- profile, moved to bank transfer: query 2
 (13, 10, 'newclient.example',  'Active',     40, 'paypal',         'I-QQQ6');    -- overdue, never had a PayPal payment: query 5
INSERT INTO tbladdons VALUES (1, 'Backup');
INSERT INTO tblhostingaddons VALUES
 (1, 2, 1, '',         'Cancelled', 4, 'paypalcheckout', 'I-BBB2'),  -- closed, its subscription still pays for service 3: query 1
 (2, 3, 0, 'Extra IP', 'Active',    2, 'stripe',         'I-CCC3'),  -- typed by hand, not a catalogue add-on: query 2
 (3, 3, 1, '',         'Active',    2, 'stripe',         ''),
 (4, 6, 0, 'Old seat', 'Terminated', 2, 'stripe',        'I-HHH8'),  -- query 1
 (5, 8, 1, '',         'Active',    4, 'stripe',         'I-NNN4'),  -- client with no PayPal payment on record: query 2
 (6, 6, 1, 'Seat',     'Fraud',     2, 'stripe',         'I-PPP5');  -- has its own name, shown instead of Backup: query 1
INSERT INTO tbldomains VALUES
 (1, 7, 'expired.example',     'Expired',              11, 'stripe',         'I-JJJ9'), -- query 1
 (2, 7, 'transferred.example', 'Transferred Away',     11, 'stripe',         'I-KKK1'), -- query 1
 (3, 2, 'soon.example',        'Pending Registration', 11, 'paypalcheckout', 'I-BBB2'), -- open, same subscription as service 3
 (4, 3, 'grace.example',       'Grace',                11, 'stripe',         'I-LLL2'), -- can still be renewed: query 2
 (5, 7, 'done.example',        'Completed',            11, 'stripe',         'I-MMM3'), -- query 1
 (6, 7, 'wrongfield.example',  'Cancelled',            11, 'paypal',         'ns1.example.com'); -- a nameserver typed in the ID field: ignored

INSERT INTO tblinvoices VALUES
 (101, 4, 'Unpaid',    CURDATE() - INTERVAL 10 DAY, 20),  -- two services, 10.00 of 20.00 paid by PayPal: query 4
 (102, 5, 'Unpaid',    CURDATE() - INTERVAL 4 DAY,  40),  -- query 5
 (103, 5, 'Unpaid',    CURDATE() - INTERVAL 3 DAY,  40),  -- exactly 3 days: ignored
 (104, 5, 'Unpaid',    CURDATE() - INTERVAL 30 DAY, 40),  -- no subscription: ignored
 (105, 5, 'Unpaid',    CURDATE() - INTERVAL 30 DAY, 40),  -- service closed: ignored
 (106, 5, 'Cancelled', CURDATE() - INTERVAL 30 DAY, 40),  -- ignored
 (107, 4, 'Paid',      CURDATE() - INTERVAL 40 DAY, 15),  -- paid with 10.00 plus credit: ignored
 (108, 4, 'Unpaid',    CURDATE() - INTERVAL 11 DAY, 15),  -- part paid by card, not by PayPal: ignored
 (109, 4, 'Unpaid',    CURDATE() - INTERVAL 12 DAY, 15),  -- PayPal payment fully refunded: ignored
 (110, 3, 'Unpaid',    CURDATE() - INTERVAL 20 DAY, 30),  -- subscribed at PayPal but billed to the card: query 2, not query 5
 (111, 5, 'Unpaid',    CURDATE() - INTERVAL 50 DAY, 40),  -- part paid by PayPal, no subscription: ignored
 (112, 5, 'Unpaid',    CURDATE() - INTERVAL 60 DAY, 40),  -- an add-on with the number of service 7: ignored
 (113, 4, 'Unpaid',    CURDATE() - INTERVAL 13 DAY, 15),  -- PayPal and card together paid all of it: ignored
 (114, 4, 'Unpaid',    CURDATE() - INTERVAL 5 DAY,  15),  -- PayPal paid 10.00, then a late fee was debited: query 4, the fee is not a refund
 (115, 5, 'Unpaid',    CURDATE() - INTERVAL 70 DAY, 40),  -- an add-on with the number of service 7, part paid: ignored
 (116, 10, 'Unpaid',   CURDATE() - INTERVAL 5 DAY,  40);  -- query 5
INSERT INTO tblinvoiceitems (invoiceid, type, relid) VALUES
 (101, 'Hosting', 9), (101, 'Hosting', 6), (101, 'Hosting', 6), (101, 'Addon', 1), (102, 'Hosting', 7), (103, 'Hosting', 7), (104, 'Hosting', 10), (105, 'Hosting', 11), (106, 'Hosting', 7),
 (107, 'Hosting', 6), (108, 'Hosting', 6), (109, 'Hosting', 6), (110, 'Hosting', 4), (111, 'Hosting', 10), (112, 'Addon', 7), (113, 'Hosting', 6), (114, 'Hosting', 6), (115, 'Addon', 7), (116, 'Hosting', 13);
INSERT INTO tblaccounts VALUES
 (1,  1, 'paypal', '2026-05-01 10:00:00', 'TX1',  10, 0, 0),    -- arrived after the service closed, client has nothing open: query 3
 (2,  2, 'paypalcheckout', '2026-06-01 10:00:00', 'TX2', 24, 0, 0), -- no invoice, two open items: query 3
 (3,  2, 'paypalcheckout', '2026-05-01 10:00:00', 'TX3', 24, 0, 900),
 (4,  3, 'stripe', '2026-07-01 10:00:00', 'TX4',  30, 0, 0),    -- not PayPal: ignored
 (5,  3, 'paypal', '2026-01-15 10:00:00', 'TX5',  30, 0, 901),
 (6,  3, 'paypal', '2026-08-01 10:00:00', 'TX5R',  0, 30, 0),   -- a refund, no money in: ignored
 (7,  4, 'paypal', '2026-03-01 10:00:00', 'TX7',  10, 0, 101),
 (8,  4, 'paypal', '2026-02-01 10:00:00', 'TX8',  10, 0, 107),
 (9,  4, 'stripe', '2026-02-02 10:00:00', 'TX9',   5, 0, 108),
 (10, 4, 'paypal', '2026-02-03 10:00:00', 'TX10', 10, 0, 109),
 (11, 4, 'paypal', '2026-02-04 10:00:00', 'TX10R', 0, 10, 109),
 (12, 5, 'paypal', '2025-11-01 10:00:00', 'TX12', 10, 0, 111),
 (13, 4, 'paypal', '2026-02-05 10:00:00', 'TX13', 10, 0, 113),
 (14, 4, 'stripe', '2026-02-06 10:00:00', 'TX14',  5, 0, 113),
 (15, 4, 'paypal', '2026-02-07 10:00:00', 'TX15', 10, 0, 114),
 (16, 4, '',       '2026-02-08 10:00:00', '',      0, 3, 114),
 (17, 5, 'paypal', '2025-10-01 10:00:00', 'TX17', 10, 0, 115),
 (18, 1, 'stripe', '2026-09-01 10:00:00', 'TX18', 10, 0, 903),  -- newer, but not PayPal
 (19, 1, 'paypal', '2026-09-02 10:00:00', 'TX1R',  0, 10, 0),   -- newer, but a refund
 (20, 7, 'paypal', '2026-04-01 10:00:00', 'TX20', 11, 0, 0),    -- every domain of the client is closed: query 3
 (21, 6, 'paypal', '2026-03-15 10:00:00', 'TX21',  2, 0, 0),    -- every add-on of the client is closed: query 3
 (22, 3, 'paypal', '2025-12-15 10:00:00', 'TX22', 30, 0, 904),  -- older than TX5
 (23, 5, '',       '2026-02-09 10:00:00', '',      0, 3, 102);  -- a late fee debited on invoice 102 is not a payment
