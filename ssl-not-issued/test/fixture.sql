-- Synthetic data. Only the columns the queries read.
CREATE TABLE tblproducts (id INT PRIMARY KEY, name TEXT);
CREATE TABLE tbladdons (id INT PRIMARY KEY, name TEXT);
CREATE TABLE tblhosting (id INT PRIMARY KEY, userid INT, packageid INT, domain TEXT, domainstatus VARCHAR(20));
CREATE TABLE tblhostingaddons (id INT PRIMARY KEY, hostingid INT, addonid INT, name TEXT, status VARCHAR(20));
CREATE TABLE tblsslorders (id INT PRIMARY KEY, userid INT, serviceid INT, addon_id INT NOT NULL DEFAULT 0, module TEXT, status TEXT);
CREATE TABLE tblsslstatus (id INT PRIMARY KEY, user_id INT, domain_name VARCHAR(128), issuer_org VARCHAR(128), expiry_date DATETIME, active TINYINT, last_synced_date DATETIME);
CREATE TABLE tblinvoices (id INT PRIMARY KEY, status VARCHAR(20), datepaid DATETIME);
CREATE TABLE tblinvoiceitems (id INT PRIMARY KEY AUTO_INCREMENT, invoiceid INT, type VARCHAR(30), relid INT, amount DECIMAL(16,2));
CREATE TABLE tblactivitylog (id INT PRIMARY KEY, date DATETIME, description TEXT);

INSERT INTO tblproducts VALUES (1, 'Hosting'), (2, 'SSL Standard');
INSERT INTO tbladdons VALUES (1, 'SSL Basic'), (2, 'Daily backup');

-- 1 and 2. Certificates paid for and not issued, and certificates with no order at all
INSERT INTO tblhosting VALUES
 (10, 1, 2, 'neverconfigured.test', 'Active'),    -- SSL as a product, client never sent the CSR: listed in 1
 (11, 2, 1, 'waiting.test',         'Active'),    -- SSL as an add-on, waiting for validation, paid twice: listed in 1
 (12, 3, 1, 'cancelledorder.test',  'Suspended'), -- order cancelled, add-on still Active: listed in 1, with the service status
 (13, 4, 2, 'issued.test',          'Active'),    -- Completed: healthy
 (14, 5, 2, 'reordered.test',       'Active'),    -- first order cancelled, second one Completed: healthy
 (15, 6, 2, 'neworderopen.test',    'Active'),    -- first order Completed, second one open: listed in 1
 (16, 7, 2, 'unpaidssl.test',       'Active'),    -- open order, invoice not paid: healthy
 (17, 8, 2, 'freessl.test',         'Active'),    -- open order, paid 0.00: healthy
 (18, 9, 2, 'noorder.test',         'Active'),    -- paid, no SSL order: listed in 2
 (19, 10, 1, 'addonnoorder.test',   'Active'),    -- hosting is not an SSL product; its SSL add-on has no order: listed in 2
 (20, 11, 2, 'noorderunpaid.test',  'Active'),    -- no order, invoice not paid: healthy
 (21, 12, 2, 'noorderfree.test',    'Active'),    -- no order, paid 0.00: healthy
 (22, 13, 2, 'noorderclosed.test',  'Terminated'),-- no order, closed: healthy
 (23, 14, 1, 'twocerts.test',       'Active'),    -- one add-on Completed, a newer one still open: only the open one listed in 1
 (24, 15, 2, 'mixed.test',          'Active');    -- SSL product with no order whose backup-numbered add-on has one: listed in 2
INSERT INTO tblhostingaddons VALUES
 (111, 11, 1, '', 'Active'), (112, 12, 1, 'SSL for shop', 'Active'), (119, 19, 1, '', 'Active'), (120, 19, 2, '', 'Active'),
 (121, 19, 1, 'Old SSL', 'Cancelled'), (122, 19, 1, 'Second SSL', 'Active'), (123, 23, 1, 'SSL one', 'Active'), (124, 23, 1, 'SSL two', 'Active'), (125, 24, 1, '', 'Active');
INSERT INTO tblsslorders VALUES
 (1, 1, 10, 0, 'certmodule', 'Awaiting Configuration'), (2, 2, 11, 111, 'marketconnect', 'Awaiting Issuance'), (3, 3, 12, 112, 'marketconnect', 'Cancelled'),
 (4, 4, 13, 0, 'certmodule', 'Completed'), (5, 5, 14, 0, 'certmodule', 'Cancelled'), (6, 5, 14, 0, 'certmodule', 'Completed'),
 (7, 6, 15, 0, 'certmodule', 'Completed'), (8, 6, 15, 0, 'certmodule', 'Configuration Submitted'), (9, 7, 16, 0, 'certmodule', 'Awaiting Configuration'),
 (10, 8, 17, 0, 'certmodule', 'Awaiting Configuration'), (11, 14, 23, 124, 'marketconnect', 'Awaiting Issuance'), (12, 14, 23, 123, 'marketconnect', 'Completed'),
 (13, 15, 24, 125, 'marketconnect', 'Completed');
INSERT INTO tblinvoices VALUES
 (1010, 'Paid', '2026-03-05 10:00:00'), (1011, 'Paid', '2025-02-01 10:00:00'), (1111, 'Paid', '2026-02-01 10:00:00'), (1012, 'Paid', '2026-04-01 10:00:00'),
 (1013, 'Paid', '2026-04-02 10:00:00'), (1014, 'Paid', '2026-04-03 10:00:00'), (1015, 'Paid', '2026-04-04 10:00:00'), (1016, 'Unpaid', NULL), (1017, 'Paid', '2026-04-05 10:00:00'),
 (1018, 'Paid', '2026-05-02 10:00:00'), (1118, 'Paid', '2025-05-02 10:00:00'), (1019, 'Paid', '2026-05-01 10:00:00'), (1020, 'Unpaid', NULL), (1021, 'Paid', '2026-05-03 10:00:00'),
 (1022, 'Paid', '2026-05-04 10:00:00'), (1023, 'Paid', '2026-05-05 10:00:00'), (1024, 'Paid', '2025-01-02 10:00:00');
INSERT INTO tblinvoiceitems (invoiceid, type, relid, amount) VALUES
 (1010, 'Hosting', 10, 60), (1010, 'Addon', 10, 7), (1010, 'Hosting', 111, 9), (1011, 'Addon', 111, 18), (1111, 'Addon', 111, 18), (1111, 'Hosting', 11, 100), (1012, 'Addon', 112, 25),
 (1013, 'Hosting', 13, 60), (1014, 'Hosting', 14, 60), (1015, 'Hosting', 15, 60), (1016, 'Hosting', 16, 60), (1017, 'Hosting', 17, 0),
 (1018, 'Hosting', 18, 60), (1118, 'Hosting', 18, 55), (1018, 'Addon', 18, 8), (1019, 'Hosting', 19, 100), (1019, 'Addon', 119, 18), (1019, 'Addon', 120, 5),
 (1019, 'Addon', 121, 18), (1019, 'Addon', 122, 20), (1019, 'Hosting', 119, 3), (1020, 'Hosting', 20, 60), (1021, 'Hosting', 21, 0), (1022, 'Hosting', 22, 60),
 (1023, 'Addon', 123, 30), (1023, 'Addon', 124, 31), (1024, 'Hosting', 24, 60), (1024, 'Addon', 125, 18);

-- 3. Orders left open after the service or add-on was closed
INSERT INTO tblhosting VALUES
 (31, 31, 2, 'terminated.test', 'Terminated'), -- closed service, open order: listed
 (32, 32, 1, 'addoncancelled.test', 'Active'), -- add-on cancelled, service still Active: listed
 (33, 33, 2, 'fraud.test', 'Fraud'),           -- listed
 (34, 34, 2, 'allclosed.test', 'Cancelled'),   -- order Cancelled too: healthy
 (35, 35, 2, 'delivered.test', 'Cancelled'),   -- order Completed before it was closed: healthy
 (36, 36, 2, 'orderexpired.test', 'Cancelled'),-- order Expired: healthy
 (37, 37, 2, 'cancelled.test', 'Cancelled'),   -- listed
 (38, 38, 1, 'addonopen.test', 'Terminated'),  -- service closed, add-on still Active: not here (paid ones are in 1)
 (39, 39, 2, 'pending.test', 'Pending');       -- not set up yet: healthy
INSERT INTO tblhostingaddons VALUES (132, 32, 1, '', 'Cancelled'), (138, 38, 1, '', 'Active'), (139, 32, 1, 'Extra SSL', 'Terminated');
INSERT INTO tblsslorders VALUES
 (31, 31, 31, 0, 'certmodule', 'Awaiting Configuration'), (32, 32, 32, 132, 'marketconnect', 'Awaiting Issuance'), (33, 33, 33, 0, 'certmodule', 'Awaiting Configuration'),
 (34, 34, 34, 0, 'certmodule', 'Cancelled'), (35, 35, 35, 0, 'certmodule', 'Completed'), (36, 36, 36, 0, 'certmodule', 'Expired'), (37, 37, 37, 0, 'certmodule', 'Configuration Submitted'),
 (38, 38, 38, 138, 'marketconnect', 'Awaiting Issuance'), (39, 39, 39, 0, 'certmodule', 'Awaiting Configuration'),
 (40, 40, 940, 0, 'certmodule', 'Awaiting Configuration'), -- service deleted: listed
 (41, 41, 32, 941, 'marketconnect', 'Awaiting Issuance'),  -- add-on deleted, service still there: listed
 (42, 32, 32, 139, 'marketconnect', 'Awaiting Configuration');

-- 4. Issued, and the site shows something else
INSERT INTO tblhosting VALUES
 (51, 51, 2, 'novalid.test', 'Active'),    -- no valid certificate: listed
 (52, 52, 1, 'letsencrypt.test', 'Active'),-- SSL add-on, site on Let's Encrypt: listed
 (53, 53, 2, 'stale.test', 'Active'),      -- expired since the last check: listed
 (54, 54, 2, 'good.test', 'Active'),       -- the paid certificate is on the site: healthy
 (55, 55, 2, 'fixed.test', 'Active'),      -- old check failed, latest one is fine: healthy
 (56, 56, 2, 'closedsite.test', 'Cancelled'), -- closed: healthy
 (57, 57, 2, 'cpanelfree.test', 'Active'), (58, 58, 2, 'google.test', 'Active'), (59, 59, 2, 'cloudflare.test', 'Active'), (60, 60, 2, 'zerossl.test', 'Active'), -- listed
 (61, 61, 2, 'secondorder.test', 'Active'),-- Completed order replaced by a newer Cancelled one, never paid: not here
 (62, 62, 1, 'addongone.test', 'Active'),  -- SSL add-on closed, service Active: healthy
 (63, 63, 2, 'good.test', 'Active'),       -- same domain on another client, no valid certificate there: listed once
 (64, 64, 2, 'badlater.test', 'Active');   -- first check fine, latest one failed: listed once
INSERT INTO tblhostingaddons VALUES (152, 52, 1, '', 'Active'), (162, 62, 1, '', 'Cancelled');
INSERT INTO tblsslorders VALUES
 (51, 51, 51, 0, 'certmodule', 'Completed'), (52, 52, 52, 152, 'marketconnect', 'Completed'), (53, 53, 53, 0, 'certmodule', 'Completed'), (54, 54, 54, 0, 'certmodule', 'Completed'),
 (55, 55, 55, 0, 'certmodule', 'Completed'), (56, 56, 56, 0, 'certmodule', 'Completed'), (57, 57, 57, 0, 'certmodule', 'Completed'), (58, 58, 58, 0, 'certmodule', 'Completed'),
 (59, 59, 59, 0, 'certmodule', 'Completed'), (60, 60, 60, 0, 'certmodule', 'Completed'), (61, 61, 61, 0, 'certmodule', 'Completed'), (62, 61, 61, 0, 'certmodule', 'Cancelled'),
 (63, 62, 62, 162, 'marketconnect', 'Completed'), (64, 63, 63, 0, 'certmodule', 'Completed'), (65, 64, 64, 0, 'certmodule', 'Completed');
INSERT INTO tblsslstatus VALUES
 (1, 51, 'novalid.test', '', NULL, 0, '2026-06-01 09:00:00'), (2, 52, 'letsencrypt.test', 'Let''s Encrypt', '2099-01-01 00:00:00', 1, '2026-06-02 09:00:00'),
 (3, 53, 'stale.test', 'DigiCert Inc', '2026-01-10 00:00:00', 1, '2025-12-01 09:00:00'), (4, 54, 'good.test', 'DigiCert Inc', '2099-01-01 00:00:00', 1, '2026-06-01 09:00:00'),
 (5, 55, 'fixed.test', '', NULL, 0, '2026-01-01 09:00:00'), (6, 55, 'fixed.test', 'DigiCert Inc', '2099-01-01 00:00:00', 1, '2026-06-01 09:00:00'),
 (7, 56, 'closedsite.test', '', NULL, 0, '2026-06-01 09:00:00'), (8, 57, 'cpanelfree.test', 'cPanel, Inc.', '2099-01-01 00:00:00', 1, '2026-06-01 09:00:00'),
 (9, 58, 'google.test', 'Google Trust Services', '2099-01-01 00:00:00', 1, '2026-06-01 09:00:00'), (10, 59, 'cloudflare.test', '"Cloudflare', '2099-01-01 00:00:00', 1, '2026-06-01 09:00:00'),
 (11, 60, 'zerossl.test', 'ZeroSSL', '2099-01-01 00:00:00', 1, '2026-06-01 09:00:00'), (12, 61, 'secondorder.test', '', NULL, 0, '2026-06-01 09:00:00'),
 (13, 62, 'addongone.test', '', NULL, 0, '2026-06-01 09:00:00'), (14, 63, 'good.test', '', NULL, 0, '2026-06-01 09:00:00'),
 (15, 64, 'badlater.test', 'DigiCert Inc', '2099-01-01 00:00:00', 1, '2026-05-01 09:00:00'), (16, 64, 'badlater.test', '', NULL, 0, '2026-06-01 09:00:00'),
 (17, 10, 'neverconfigured.test', '', NULL, 0, '2026-06-01 09:00:00');

-- 5. Renewals paid and refused by the module
INSERT INTO tblhosting VALUES
 (71, 71, 1, 'servicefailed.test', 'Active'),  -- failed twice, paid both times: listed
 (72, 72, 1, 'backupfailed.test', 'Active'),   -- add-on refused once: listed
 (73, 73, 1, 'renewedlater.test', 'Active'),   -- failed, then renewed: healthy
 (74, 74, 1, 'failedagain.test', 'Active'),    -- renewed, failed after that: listed, counting only the last failure
 (75, 75, 1, 'closedafter.test', 'Cancelled'), -- closed: healthy
 (76, 76, 1, 'refunded.test', 'Active'),       -- failed, invoice refunded: healthy
 (77, 77, 1, 'freebie.test', 'Active'),        -- failed, line at 0.00: healthy
 (78, 78, 1, 'addonok.test', 'Active');        -- add-on 178 failed, renewed later; add-on 179 closed; add-on 180 renewed, then failed: 180 listed
INSERT INTO tblhostingaddons VALUES (71, 72, 2, '', 'Active'), (178, 78, 2, '', 'Active'), (179, 78, 2, '', 'Cancelled'), (180, 78, 2, 'Big backup', 'Active');
INSERT INTO tblactivitylog VALUES
 (1, '2025-07-01 09:00:05', 'Module Renew Failed - Service ID: 71 - Error: Provider timeout'), (2, '2026-07-01 09:00:05', 'Module Renew Failed - Service ID: 71 - Error: This order has expired'),
 (3, '2026-07-02 09:00:05', 'Module Renew Failed - Addon ID: 71 - Error: No balance'), (4, '2026-07-03 09:00:05', 'Module Renew Failed - Service ID: 73 - Error: Timeout'),
 (5, '2026-07-03 11:00:00', 'Module Renew Successful - Service ID: 73'), (6, '2025-07-04 09:00:05', 'Module Renew Failed - Service ID: 74 - Error: Timeout'),
 (7, '2025-07-04 11:00:00', 'Module Renew Successful - Service ID: 74'), (8, '2026-07-04 09:00:05', 'Module Renew Failed - Service ID: 74 - Error: Card declined at provider'),
 (9, '2026-07-05 09:00:05', 'Module Renew Failed - Service ID: 75 - Error: Timeout'), (10, '2026-07-06 09:00:05', 'Module Renew Failed - Service ID: 76 - Error: Timeout'),
 (11, '2026-07-07 09:00:05', 'Module Renew Failed - Service ID: 77 - Error: Timeout'), (12, '2026-07-08 09:00:05', 'Module Renew Failed - Addon ID: 178 - Error: Timeout'),
 (13, '2026-07-08 11:00:00', 'Module Renew Successful - Addon ID: 178'), (14, '2026-07-09 09:00:05', 'Module Renew Failed - Addon ID: 179 - Error: Timeout'),
 (15, '2025-07-10 09:00:05', 'Module Renew Failed - Addon ID: 180 - Error: Old error'), (16, '2025-07-10 11:00:00', 'Module Renew Successful - Addon ID: 180'),
 (17, '2026-07-10 09:00:05', 'Module Renew Failed - Addon ID: 180 - Error: Plan removed'), (18, '2026-07-11 09:00:05', 'Module Suspend Failed - Service ID: 54 - Error: Timeout'),
 (19, '2026-07-12 09:00:00', 'Module Renew Successful - Service ID: 180'), (20, '2026-07-12 09:00:01', 'Module Renew Successful - Addon ID: 74');
INSERT INTO tblinvoices VALUES
 (1070, 'Paid', '2024-07-01 09:00:00'), (1071, 'Paid', '2025-07-01 09:00:00'), (1171, 'Paid', '2026-07-01 09:00:00'), (1072, 'Paid', '2026-07-02 09:00:00'), (1073, 'Paid', '2026-07-03 09:00:00'),
 (1174, 'Paid', '2025-07-04 09:00:00'), (1074, 'Paid', '2026-07-04 09:00:00'), (1075, 'Paid', '2026-07-05 09:00:00'), (1076, 'Refunded', '2026-07-06 09:00:00'), (1077, 'Paid', '2026-07-07 09:00:00'),
 (1078, 'Paid', '2026-07-08 09:00:00'), (1079, 'Paid', '2026-07-09 09:00:00'), (1180, 'Paid', '2025-07-10 09:00:00'), (1080, 'Paid', '2026-07-10 09:00:00');
INSERT INTO tblinvoiceitems (invoiceid, type, relid, amount) VALUES
 (1070, 'Hosting', 71, 40), (1071, 'Hosting', 71, 50), (1171, 'Hosting', 71, 52), (1072, 'Addon', 71, 15), (1073, 'Hosting', 73, 50), (1174, 'Hosting', 74, 50), (1074, 'Hosting', 74, 53),
 (1075, 'Hosting', 75, 50), (1076, 'Hosting', 76, 50), (1077, 'Hosting', 77, 0), (1078, 'Addon', 178, 15), (1079, 'Addon', 179, 15), (1180, 'Addon', 180, 26), (1080, 'Addon', 180, 27), (1080, 'Hosting', 180, 4);

-- Look-alikes: deleted products, lines with no item number, two orders on one service, one domain on two clients
INSERT INTO tblhosting VALUES
 (81, 81, 99, 'productgone.test', 'Active'),   -- product deleted, open SSL order: listed in 1; renewal refused: listed in 5
 (82, 82, 99, 'productgone2.test', 'Active'),  -- product deleted, Completed order, no valid certificate: listed in 4
 (83, 83, 1, 'twoaddons.test', 'Active'),      -- first SSL add-on Completed and not on the site, second one newer: listed in 4
 (84, 84, 2, 'shared.test', 'Active'),         -- no valid certificate here; a later check of the same domain on another client is fine: listed in 4
 (85, 85, 1, 'addongone2.test', 'Active');     -- its backup add-on was deleted from the setup and refused twice: listed in 5
INSERT INTO tblhostingaddons VALUES (183, 83, 1, '', 'Active'), (184, 83, 1, '', 'Active'), (185, 85, 99, '', 'Active');
INSERT INTO tblsslorders VALUES
 (81, 81, 81, 0, 'certmodule', 'Awaiting Configuration'), (82, 82, 82, 0, 'certmodule', 'Completed'), (83, 83, 83, 183, 'marketconnect', 'Completed'),
 (84, 83, 83, 184, 'marketconnect', 'Cancelled'), (85, 84, 84, 0, 'certmodule', 'Completed');
INSERT INTO tblsslstatus VALUES
 (81, 82, 'productgone2.test', '', NULL, 0, '2026-06-01 09:00:00'), (82, 83, 'twoaddons.test', '', NULL, 0, '2026-06-01 09:00:00'),
 (83, 84, 'shared.test', '', NULL, 0, '2026-06-01 09:00:00'), (84, 99, 'shared.test', 'DigiCert Inc', '2099-01-01 00:00:00', 1, '2026-06-02 09:00:00'),
 (85, 5, 'reordered.test', 'Let''s Encrypt', '2099-01-01 00:00:00', 1, '2026-06-01 09:00:00'); -- second order of service 14: listed in 4
INSERT INTO tblactivitylog VALUES
 (81, '2025-08-01 09:00:05', 'Module Renew Failed - Addon ID: 185 - Error: Timeout'), (82, '2026-08-01 09:00:05', 'Module Renew Failed - Addon ID: 185 - Error: Plan removed'),
 (83, '2025-09-01 09:00:05', 'Module Renew Failed - Service ID: 81 - Error: Timeout');
INSERT INTO tblinvoices VALUES (1081, 'Paid', '2025-08-01 09:00:00'), (1082, 'Paid', '2026-08-01 09:00:00'), (1083, 'Paid', '2025-09-01 09:00:00');
INSERT INTO tblinvoiceitems (invoiceid, type, relid, amount) VALUES
 (1081, 'Addon', 185, 12), (1082, 'Addon', 185, 13), (1082, 'Hosting', 85, 99), (1083, 'Hosting', 81, 60), (1083, 'Addon', 0, 6);
