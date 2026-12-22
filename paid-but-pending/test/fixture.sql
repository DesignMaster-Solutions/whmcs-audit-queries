-- Synthetic data only: the few WHMCS columns these queries read. Dates are relative to today, like the queries.
CREATE TABLE tblproducts (id INT PRIMARY KEY, name VARCHAR(50), autosetup VARCHAR(10));
CREATE TABLE tbladdons (id INT PRIMARY KEY, name VARCHAR(50), autoactivate VARCHAR(10));
CREATE TABLE tblorders (id INT PRIMARY KEY, status VARCHAR(20));
CREATE TABLE tblhosting (id INT PRIMARY KEY, userid INT, orderid INT, packageid INT, domain VARCHAR(100), domainstatus VARCHAR(20));
CREATE TABLE tblhostingaddons (id INT PRIMARY KEY, userid INT, hostingid INT, addonid INT, name VARCHAR(50), status VARCHAR(20));
CREATE TABLE tbldomains (id INT PRIMARY KEY, userid INT, domain VARCHAR(100), type VARCHAR(10), status VARCHAR(20), registrar VARCHAR(20));
CREATE TABLE tblinvoices (id INT PRIMARY KEY, status VARCHAR(20), datepaid DATETIME);
CREATE TABLE tblinvoiceitems (id INT AUTO_INCREMENT PRIMARY KEY, invoiceid INT, type VARCHAR(30), relid INT, amount DECIMAL(10,2));
CREATE TABLE tblactivitylog (id INT PRIMARY KEY, date DATETIME, description TEXT);

INSERT INTO tblproducts VALUES (1, 'Shared Basic', 'payment'), (2, 'VPS Small', 'on');
INSERT INTO tbladdons VALUES (1, 'SSL Certificate', 'payment');
INSERT INTO tblorders VALUES (51, 'Active'), (52, 'Pending');

INSERT INTO tblhosting VALUES
 (1,  1, 51, 1, 'failed.example',    'Pending'),   -- paid 5 days ago, create failed twice: queries 1 and 4 (latest error)
 (2,  1, 52, 2, 'waiting.example',   'Pending'),   -- paid 9 days ago, order never accepted; renewal paid too: query 1, first invoice
 (3,  2, 0,  9, 'noorder.example',   'Pending'),   -- paid, order and product deleted: query 1
 (4,  2, 52, 1, 'unpaid.example',    'Pending'),   -- not paid yet: ignored
 (5,  2, 52, 1, 'today.example',     'Pending'),   -- paid today: ignored
 (6,  3, 51, 1, 'fixed.example',     'Active'),    -- failed once, created since: ignored
 (7,  3, 52, 1, 'free.example',      'Pending'),   -- 0.00 line: ignored
 (8,  3, 52, 1, 'refunded.example',  'Pending'),   -- refunded: ignored
 (9,  3, 52, 1, 'oldfail.example',   'Pending'),   -- unpaid, failed 90 days ago: ignored
 (10, 3, 52, 1, 'onorder.example',   'Pending'),   -- unpaid, set up at order time, failed without a reason: query 4
 (11, 3, 52, 1, 'addonline.example', 'Pending');   -- only the add-on line with the same ID is paid: ignored

INSERT INTO tblhostingaddons VALUES
 (11, 3, 6, 1, '',          'Pending'),   -- paid 4 days ago on an Active service, no own name: query 2
 (12, 3, 6, 0, 'Extra IP',  'Pending'),   -- paid 6 days ago, custom add-on; renewal paid too: query 2, first invoice
 (13, 3, 6, 1, '',          'Active'),    -- delivered: ignored
 (14, 3, 6, 1, '',          'Pending'),   -- 0.00 line: ignored
 (15, 3, 6, 1, '',          'Pending'),   -- paid today: ignored
 (16, 3, 6, 1, '',          'Pending'),   -- unpaid: ignored
 (1,  3, 6, 1, '',          'Pending');   -- only the service line with the same ID is paid: ignored

INSERT INTO tbldomains VALUES
 (1, 4, 'neversent.example',   'Register', 'Pending',              'enom'),  -- paid 3 days ago, registration failed: queries 3 and 4
 (2, 4, 'unconfirmed.example', 'Register', 'Pending Registration', 'enom'),  -- paid 4 days ago, not confirmed: query 3
 (3, 4, 'slow.example',        'Transfer', 'Pending Transfer',     'enom'),  -- transfer paid 10 days ago: query 3
 (4, 4, 'normal.example',      'Transfer', 'Pending Transfer',     'enom'),  -- transfer paid 5 days ago: ignored
 (5, 4, 'notsent.example',     'Transfer', 'Pending',              ''),      -- transfer paid 2 days ago, never sent; renewal paid too: query 3
 (6, 4, 'done.example',        'Register', 'Active',               'enom'),  -- registered, failed before: ignored
 (7, 4, 'unpaid.example',      'Register', 'Pending',              'enom'),  -- unpaid: ignored
 (8, 4, 'freewithplan.example','Register', 'Pending',              'enom'),  -- free with hosting, 0.00 line: ignored
 (9, 4, 'today.example',       'Register', 'Pending',              'enom'),  -- paid today: ignored
 (10,4, 'renewal.example',     'Register', 'Pending',              'enom'),  -- only a renewal line is paid: ignored
 (11,4, 'retry.example',       'Register', 'Pending Registration', 'enom'),  -- unpaid, registration failed: query 4
 (12,4, 'oldfail.example',     'Register', 'Pending',              'enom');  -- unpaid, failed 90 days ago: ignored

INSERT INTO tblinvoices VALUES
 (101, 'Paid',     TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '10:00:00')),
 (102, 'Paid',     TIMESTAMP(CURDATE() - INTERVAL 9 DAY, '10:00:00')),
 (103, 'Paid',     TIMESTAMP(CURDATE() - INTERVAL 2 DAY, '10:00:00')),
 (104, 'Unpaid',   TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '10:00:00')),   -- set back to Unpaid after a payment
 (105, 'Paid',     TIMESTAMP(CURDATE(), '00:00:01')),
 (108, 'Refunded', TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '10:00:00')),
 (111, 'Paid',     TIMESTAMP(CURDATE() - INTERVAL 4 DAY, '10:00:00')),
 (112, 'Paid',     TIMESTAMP(CURDATE() - INTERVAL 6 DAY, '10:00:00')),
 (121, 'Paid',     TIMESTAMP(CURDATE() - INTERVAL 3 DAY, '10:00:00')),
 (123, 'Paid',     TIMESTAMP(CURDATE() - INTERVAL 10 DAY, '10:00:00'));

INSERT INTO tblinvoiceitems (invoiceid, type, relid, amount) VALUES
 (101, 'Hosting', 1, 10.00), (102, 'Hosting', 2, 20.00), (103, 'Hosting', 2, 20.00), (103, 'Hosting', 3, 10.00),
 (104, 'Hosting', 4, 10.00), (105, 'Hosting', 5, 10.00), (101, 'Hosting', 6, 10.00), (101, 'Hosting', 7, 0.00),
 (108, 'Hosting', 8, 10.00),
 (111, 'Addon', 11, 15.00), (112, 'Addon', 12, 3.00), (103, 'Addon', 12, 3.00), (111, 'Addon', 13, 15.00),
 (111, 'Addon', 14, 0.00), (105, 'Addon', 15, 15.00), (104, 'Addon', 16, 15.00),
 (121, 'DomainRegister', 1, 12.00), (111, 'DomainRegister', 2, 12.00), (123, 'DomainTransfer', 3, 12.00),
 (101, 'DomainTransfer', 4, 12.00), (103, 'DomainTransfer', 5, 12.00), (101, 'Domain', 5, 12.00), (121, 'DomainRegister', 6, 12.00),
 (104, 'DomainRegister', 7, 12.00), (121, 'DomainRegister', 8, 0.00), (105, 'DomainRegister', 9, 12.00),
 (121, 'Domain', 10, 12.00);

INSERT INTO tblactivitylog VALUES
 (1, TIMESTAMP(CURDATE() - INTERVAL 90 DAY, '10:00:00'), 'Module Create Failed - Service ID: 9 - Error: Server not found'),
 (2, TIMESTAMP(CURDATE() - INTERVAL 90 DAY, '10:00:00'), 'Domain Registration Failed - Domain ID: 12 - Domain: oldfail.example - Error: Login failed'),
 (3, TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '10:00:00'),  'Module Create Failed - Service ID: 1 - Error: Connection timed out'),
 (4, TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '11:00:00'),  'Module Create Failed - Service ID: 1 - Error: Domain already exists'),
 (5, TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '12:00:00'),  'Module Create Failed - Service ID: 20 - Error: Not service 2'),
 (6, TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '12:00:00'),  'Module Create Failed - Service ID: 6 - Error: Connection timed out'),
 (7, TIMESTAMP(CURDATE() - INTERVAL 4 DAY, '12:00:00'),  'Module Create Failed - Service ID: 10'),
 (8, TIMESTAMP(CURDATE() - INTERVAL 3 DAY, '10:00:00'),  'Domain Registration Failed - Domain ID: 1 - Domain: neversent.example - Error: Registrant Address1 is required.'),
 (9, TIMESTAMP(CURDATE() - INTERVAL 3 DAY, '10:00:00'),  'Domain Registration Failed - Domain ID: 6 - Domain: done.example - Error: Login failed'),
 (10,TIMESTAMP(CURDATE() - INTERVAL 2 DAY, '10:00:00'),  'Domain Registration Failed - Domain ID: 11 - Domain: retry.example - Error: Insufficient balance'),
 (11,TIMESTAMP(CURDATE() - INTERVAL 1 DAY, '10:00:00'),  'Module Suspend Failed - Service ID: 1 - Error: Not a create failure');
