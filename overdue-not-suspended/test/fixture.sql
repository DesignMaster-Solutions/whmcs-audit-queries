-- Synthetic data. Suspend Days = 5.
SET SESSION sql_mode = '';
CREATE TABLE tblconfiguration (setting TEXT, value TEXT);
INSERT INTO tblconfiguration VALUES ('AutoSuspension', 'on'), ('AutoSuspensionDays', '5'), ('AutoTermination', 'on'), ('AutoTerminationDays', '30');
CREATE TABLE tblhosting (id INT, userid INT, domain TEXT, amount DECIMAL(16,2), billingcycle TEXT, nextduedate DATE NULL,
  domainstatus VARCHAR(20), overideautosuspend TINYINT NOT NULL, overidesuspenduntil DATE NOT NULL);
INSERT INTO tblhosting VALUES
 (1, 11, 'nouser.test', 10, 'Monthly', CURDATE() - INTERVAL 18 DAY, 'Active', 0, '0000-00-00'),   -- 1 (off), 2: module refuses
 (12, 12, 'silent.test', 10, 'Monthly', CURDATE() - INTERVAL 7 DAY, 'Active', 0, '0000-00-00'),   -- 2: first day past the limit, no log
 (3, 13, 'expired.test', 10, 'Monthly', CURDATE() - INTERVAL 8 DAY, 'Active', 1, CURDATE() - INTERVAL 1 DAY),  -- 1, 2: extra time ended yesterday
 (4, 14, 'vip.test', 350, 'Monthly', CURDATE(), 'Active', 1, '0000-00-00'),                       -- 3: never suspended, due today, not late
 (5, 15, 'viplate.test', 50, 'Monthly', CURDATE() - INTERVAL 40 DAY, 'Active', 1, '0000-00-00'),  -- 1, 3: never suspended, late
 (6, 16, 'faraway.test', 50, 'Annually', CURDATE() - INTERVAL 10 DAY, 'Active', 1, CURDATE() + INTERVAL 91 DAY), -- 1, 3: first day past 90, so not in 4
 (7, 17, 'extra.test', 20, 'Monthly', CURDATE() - INTERVAL 20 DAY, 'Active', 1, CURDATE() + INTERVAL 90 DAY),   -- 1, 4: last day of the 90
 (8, 18, 'today.test', 20, 'Monthly', CURDATE() - INTERVAL 6 DAY, 'Active', 1, CURDATE()),        -- 4: ends today, first day past 5
 (9, 19, 'moved.test', 30, 'Monthly', CURDATE(), 'Active', 0, '0000-00-00'),                      -- 5: due today, two late invoices
 (10, 20, 'nodate.test', 30, 'Monthly', '0000-00-00', 'Active', 1, '0000-00-00'),                 -- 3: no due date
 (11, 21, 'lastday.test', 20, 'Monthly', CURDATE() - INTERVAL 9 DAY, 'Active', 1, CURDATE()),      -- 1, 4: ends today, so not in 2
 -- must not match
 (20, 30, 'onemoreday.test', 10, 'Monthly', CURDATE() - INTERVAL 6 DAY, 'Active', 0, '0000-00-00'), -- cron may not have run yet
 (21, 31, 'suspended.test', 10, 'Monthly', CURDATE() - INTERVAL 30 DAY, 'Suspended', 1, '0000-00-00'),
 (22, 32, 'free.test', 0, 'Free Account', CURDATE() - INTERVAL 30 DAY, 'Active', 1, '0000-00-00'),
 (23, 33, 'once.test', 90, 'One Time', CURDATE() - INTERVAL 30 DAY, 'Active', 0, '0000-00-00'),
 (24, 34, 'zero.test', 10, 'Monthly', '0000-00-00', 'Active', 0, '0000-00-00'),
 (25, 35, 'null.test', 10, 'Monthly', NULL, 'Active', 0, '0000-00-00'),
 (26, 36, 'paid.test', 10, 'Monthly', CURDATE() + INTERVAL 10 DAY, 'Active', 0, '0000-00-00'),
 (27, 37, 'shortextra.test', 10, 'Monthly', CURDATE() - INTERVAL 5 DAY, 'Active', 1, CURDATE() + INTERVAL 10 DAY), -- not past 5 days yet
 (28, 38, 'freeextra.test', 0, 'Free Account', CURDATE() - INTERVAL 30 DAY, 'Active', 1, CURDATE() + INTERVAL 10 DAY),
 (29, 39, 'suspextra.test', 10, 'Monthly', CURDATE() - INTERVAL 30 DAY, 'Suspended', 1, CURDATE() + INTERVAL 10 DAY),
 (30, 40, 'zeroextra.test', 10, 'Monthly', '0000-00-00', 'Active', 1, CURDATE() + INTERVAL 10 DAY),
 (31, 41, 'tickoff.test', 10, 'Monthly', CURDATE() + INTERVAL 5 DAY, 'Active', 0, CURDATE() + INTERVAL 300 DAY),  -- date left, box not ticked
 (32, 42, 'cancelled.test', 10, 'Monthly', CURDATE() + INTERVAL 5 DAY, 'Cancelled', 0, '0000-00-00'),
 (33, 43, 'tickofflate.test', 10, 'Monthly', CURDATE() - INTERVAL 6 DAY, 'Active', 0, CURDATE() + INTERVAL 30 DAY),
 (34, 44, 'done.test', 10, 'Monthly', CURDATE() - INTERVAL 30 DAY, 'Suspended', 0, '0000-00-00'),   -- WHMCS did its job
 (35, 45, 'freelate.test', 0, 'Free Account', CURDATE() - INTERVAL 30 DAY, 'Active', 0, '0000-00-00'),
 (36, 46, 'onceforever.test', 90, 'One Time', CURDATE() - INTERVAL 30 DAY, 'Active', 1, '0000-00-00'),
 (37, 47, 'onceextra.test', 90, 'One Time', CURDATE() - INTERVAL 30 DAY, 'Active', 1, CURDATE() + INTERVAL 10 DAY);
CREATE TABLE tblactivitylog (id INT, date DATETIME, description TEXT);
INSERT INTO tblactivitylog VALUES
 (1, CURDATE() - INTERVAL 2 DAY, 'Module Suspend Failed - Service ID: 1 - Error: Connection timed out'),
 (2, CURDATE() - INTERVAL 1 DAY, 'Module Suspend Failed - Service ID: 1 - Error: Cannot perform action without accounts username'),
 (3, CURDATE() - INTERVAL 1 DAY, 'Module Suspend Failed - Service ID: 21 - Error: other service'),
 (4, CURDATE(), 'Module Suspend Successful - Service ID: 1 - Error: none'),
 (5, CURDATE(), 'Module Create Failed - Service ID: 12 - Error: not a suspension');
CREATE TABLE tblinvoices (id INT, status VARCHAR(20), duedate DATE);
CREATE TABLE tblinvoiceitems (invoiceid INT, type VARCHAR(20), relid INT);
INSERT INTO tblinvoices VALUES
 (101, 'Unpaid', CURDATE() - INTERVAL 60 DAY), (102, 'Unpaid', CURDATE() - INTERVAL 8 DAY),
 (103, 'Paid', CURDATE() - INTERVAL 90 DAY), (104, 'Unpaid', CURDATE() - INTERVAL 7 DAY), (105, 'Unpaid', '0000-00-00'),
 (106, 'Unpaid', CURDATE() - INTERVAL 70 DAY), (107, 'Unpaid', CURDATE() - INTERVAL 70 DAY), (108, 'Unpaid', CURDATE() - INTERVAL 18 DAY);
INSERT INTO tblinvoiceitems VALUES
 (101, 'Hosting', 9), (102, 'Hosting', 9), (102, 'Hosting', 9), -- 5
 (103, 'Hosting', 9), (104, 'Hosting', 26), (105, 'Hosting', 26), -- paid, 7 days late only, no due date
 (106, 'Addon', 26), (107, 'Hosting', 32),                        -- another item type, cancelled service
 (108, 'Hosting', 1);                                             -- service overdue too: query 2 has it
CREATE TABLE tbladdons (id INT, name TEXT, suspendproduct TINYINT);
INSERT INTO tbladdons VALUES (1, 'Daily backup', 0), (2, 'Extra IP', 1);
CREATE TABLE tblhostingaddons (id INT, hostingid INT, addonid INT, userid INT, name TEXT, recurring DECIMAL(16,2), billingcycle TEXT, status VARCHAR(20), nextduedate DATE NULL);
INSERT INTO tblhostingaddons VALUES
 (1, 26, 1, 36, '', 5, 'Monthly', 'Suspended', CURDATE() - INTERVAL 30 DAY),      -- 6
 (2, 26, 2, 36, 'Second IP', 3, 'Monthly', 'Active', CURDATE() - INTERVAL 8 DAY), -- 6: first day past 7
 (3, 9, 0, 19, 'Custom work', 7, 'Monthly', 'Active', CURDATE() - INTERVAL 9 DAY), -- 6: not in the catalog, service due today
 (4, 22, 1, 32, '', 5, 'Monthly', 'Active', CURDATE() - INTERVAL 10 DAY),         -- 6: on a free service
 (5, 23, 1, 33, '', 5, 'Monthly', 'Active', CURDATE() - INTERVAL 11 DAY),         -- 6: on a one-time service
 -- must not match
 (20, 26, 1, 36, '', 5, 'Monthly', 'Active', CURDATE() - INTERVAL 7 DAY),
 (21, 26, 1, 36, '', 0, 'Free Account', 'Active', CURDATE() - INTERVAL 30 DAY),
 (22, 26, 1, 36, '', 5, 'One Time', 'Active', CURDATE() - INTERVAL 30 DAY),
 (23, 26, 1, 36, '', 5, 'Monthly', 'Cancelled', CURDATE() - INTERVAL 30 DAY),
 (24, 26, 1, 36, '', 5, 'Monthly', 'Active', '0000-00-00'),
 (25, 1, 1, 11, '', 5, 'Monthly', 'Active', CURDATE() - INTERVAL 18 DAY),         -- its service is overdue too
 (26, 21, 1, 31, '', 5, 'Monthly', 'Suspended', CURDATE() - INTERVAL 30 DAY),     -- its service is already suspended
 (27, 32, 1, 42, '', 5, 'Monthly', 'Active', CURDATE() - INTERVAL 30 DAY),        -- its service is cancelled
 (28, 26, 1, 36, '', 0, 'Free', 'Active', CURDATE() - INTERVAL 30 DAY);
