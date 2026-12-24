-- Synthetic data. Only the columns the queries read. Each site or service has one job, named in the comment.
CREATE TABLE tblproducts (id INT PRIMARY KEY, gid INT, name VARCHAR(60), servertype VARCHAR(30));
CREATE TABLE tblhosting (id INT PRIMARY KEY, userid INT, packageid INT, domain VARCHAR(80), domainstatus VARCHAR(20), amount DECIMAL(16,2), billingcycle VARCHAR(20), regdate DATE, nextduedate DATE);
CREATE TABLE tbldomains (id INT PRIMARY KEY, userid INT, domain VARCHAR(80), status VARCHAR(30), registrar VARCHAR(30), recurringamount DECIMAL(16,2), nextduedate DATE, donotrenew TINYINT DEFAULT 0);
CREATE TABLE tbladdons (id INT PRIMARY KEY, name VARCHAR(60));
CREATE TABLE tblhostingaddons (id INT PRIMARY KEY, hostingid INT, addonid INT, name VARCHAR(60), status VARCHAR(20), recurring DECIMAL(16,2), billingcycle VARCHAR(20), regdate DATE, nextduedate DATE);
CREATE TABLE tblinvoices (id INT PRIMARY KEY, status VARCHAR(20), duedate DATE, total DECIMAL(16,2));
CREATE TABLE tblinvoiceitems (id INT PRIMARY KEY AUTO_INCREMENT, invoiceid INT, type VARCHAR(30), relid INT);

INSERT INTO tblproducts VALUES (1, 1, 'Starter', 'cpanel'), (2, 1, 'Business', 'cpanel'), (3, 2, 'Reseller', 'cpanel'), (4, 1, 'Mailbox', 'mailmodule'),
 (5, 3, 'Care Basic', ''), (6, 3, 'Care Plus', ''), (7, 4, 'SEO', '');

INSERT INTO tblhosting VALUES
 (1, 1, 1, 'twice.example', 'Active', 10, 'Monthly', '2025-01-05', '2026-02-05'),      -- same plan ordered again, www, capitals and a space: query 1
 (2, 1, 1, ' WWW.Twice.example', 'Suspended', 10, 'Monthly', '2025-01-06', '2026-02-06'),
 (3, 2, 1, 'thrice.example', 'Active', 10, 'Monthly', '2025-03-01', '2026-02-01'),     -- three times: query 1
 (4, 2, 1, 'thrice.example', 'Active', 100, 'Annually', '2025-03-02', '2026-03-02'),
 (5, 2, 1, 'thrice.example', 'Active', 10, 'Monthly', '2025-03-03', '2026-02-03'),
 (6, 3, 1, 'upgraded.example', 'Active', 10, 'Monthly', '2024-01-01', '2026-02-01'),   -- new plan in another group, same module: query 2
 (7, 3, 3, 'upgraded.example', 'Suspended', 30, 'Monthly', '2025-06-01', '2026-02-01'),
 (8, 3, 5, 'care.example', 'Active', 20, 'Monthly', '2024-01-01', '2026-02-01'),       -- no module, same group: query 2
 (9, 3, 6, ' WWW.care.example', 'Active', 40, 'Monthly', '2025-05-01', '2026-02-01'),
 (10, 4, 1, 'moved.example', 'Active', 10, 'Monthly', '2024-01-01', '2026-02-01'),     -- two clients, different plans of one module: query 3
 (11, 5, 2, ' WWW.moved.example', 'Suspended', 25, 'Monthly', '2025-07-01', '2026-02-01'),
 (12, 4, 5, 'carried.example', 'Active', 20, 'Monthly', '2024-01-01', '2026-02-01'),   -- two clients, no module, same group: query 3
 (13, 5, 5, 'carried.example', 'Active', 20, 'Monthly', '2025-04-01', '2026-02-01'),
 (14, 4, 2, 'moved.example', 'Active', 25, 'Monthly', '2024-02-01', '2026-02-01'),     -- and one of the two has two plans there: query 2 as well
 -- healthy from here: none of these pairs may be listed
 (20, 6, 1, 'closed.example', 'Active', 10, 'Monthly', '2024-01-01', '2026-02-01'),    -- the other ones are closed
 (21, 6, 1, 'closed.example', 'Cancelled', 10, 'Monthly', '2024-01-01', '2026-02-01'),
 (22, 6, 2, 'closed.example', 'Terminated', 10, 'Monthly', '2024-01-01', '2026-02-01'),
 (23, 7, 1, 'closed.example', 'Fraud', 10, 'Monthly', '2024-01-01', '2026-02-01'),
 (24, 7, 1, 'free.example', 'Active', 10, 'Monthly', '2024-01-01', '2026-02-01'),      -- the other ones are never billed
 (25, 7, 1, 'free.example', 'Active', 0, 'Monthly', '2024-01-01', '2026-02-01'),
 (26, 7, 2, 'free.example', 'Active', 9, 'Free Account', '2024-01-01', NULL),
 (27, 8, 1, 'free.example', 'Active', 9, 'One Time', '2024-01-01', NULL),
 (38, 7, 1, 'free.example', 'Active', 9, 'Free Account', '2024-01-01', NULL),
 (39, 7, 1, 'free.example', 'Active', 9, 'One Time', '2024-01-01', NULL),
 (40, 7, 2, 'free.example', 'Active', 0, 'Monthly', '2024-01-01', '2026-02-01'),
 (41, 7, 2, 'free.example', 'Active', 9, 'One Time', '2024-01-01', NULL),
 (43, 8, 1, 'free.example', 'Active', 0, 'Monthly', '2024-01-01', '2026-02-01'),
 (44, 8, 1, 'free.example', 'Active', 9, 'Free Account', '2024-01-01', NULL),
 (28, 8, 1, '', 'Active', 10, 'Monthly', '2024-01-01', '2026-02-01'),                  -- no domain: nothing to compare
 (29, 8, 1, '', 'Active', 10, 'Monthly', '2024-01-01', '2026-02-01'),
 (30, 8, 2, '', 'Active', 10, 'Monthly', '2024-01-01', '2026-02-01'),
 (31, 9, 1, '', 'Active', 10, 'Monthly', '2024-01-01', '2026-02-01'),
 (32, 9, 1, 'mixed.example', 'Active', 10, 'Monthly', '2024-01-01', '2026-02-01'),     -- hosting, mailbox, care and SEO: different things
 (33, 9, 4, 'mixed.example', 'Active', 10, 'Monthly', '2024-01-01', '2026-02-01'),
 (34, 9, 5, 'mixed.example', 'Active', 10, 'Monthly', '2024-01-01', '2026-02-01'),
 (35, 10, 7, 'mixed.example', 'Active', 10, 'Monthly', '2024-01-01', '2026-02-01'),
 (36, 10, 1, 'one.example', 'Active', 10, 'Monthly', '2024-01-01', '2026-02-01'),      -- one plan per site, three sites
 (37, 10, 1, 'two.example', 'Active', 10, 'Monthly', '2024-01-01', '2026-02-01'),
 (42, 10, 2, 'three.example', 'Active', 25, 'Monthly', '2024-01-01', '2026-02-01'),
 -- query 6: live services and their pending copies
 (50, 11, 1, ' WWW.again.example', 'Active', 10, 'Monthly', '2024-01-01', '2026-02-01'),
 (51, 11, 1, 'again.example', 'Active', 0, 'Free Account', '2024-01-01', NULL),
 (52, 11, 1, 'Again.example', 'Pending', 10, 'Monthly', '2026-01-02', '2026-01-02'),   -- unpaid copy: query 6, live_id is the oldest
 (53, 11, 1, ' WWW.held.example', 'Pending', 10, 'Monthly', '2026-01-02', '2026-01-02'),-- payment pending copy of a suspended service: query 6
 (54, 11, 1, 'held.example', 'Suspended', 10, 'Monthly', '2024-01-01', '2026-02-01'),
 (55, 11, 1, 'again.example', 'Pending', 10, 'Monthly', '2026-01-02', '2026-01-02'),   -- its invoice is cancelled: healthy
 (56, 11, 2, 'again.example', 'Pending', 10, 'Monthly', '2026-01-02', '2026-01-02'),   -- another plan: healthy
 (57, 12, 1, 'again.example', 'Pending', 10, 'Monthly', '2026-01-02', '2026-01-02'),   -- another client: healthy
 (58, 12, 1, 'gone.example', 'Terminated', 10, 'Monthly', '2024-01-01', '2026-01-01'), -- came back after the old one closed: healthy
 (59, 12, 1, 'gone.example', 'Pending', 10, 'Monthly', '2026-01-02', '2026-01-02'),
 (60, 12, 1, '', 'Active', 10, 'Monthly', '2024-01-01', '2026-01-01'),
 (61, 12, 1, '', 'Pending', 10, 'Monthly', '2026-01-02', '2026-01-02'),                -- no domain: healthy
 (62, 12, 1, 'new.example', 'Pending', 10, 'Monthly', '2026-01-02', '2026-01-02'),     -- nothing live: healthy
 (63, 13, 1, 'late.example', 'Active', 10, 'Monthly', '2024-01-01', '2026-02-01'),     -- live service with an open renewal: healthy
 (70, 13, 1, 'addons.example', 'Active', 10, 'Monthly', '2024-01-01', '2026-02-01'),
 (71, 13, 1, 'addons-two.example', 'Active', 10, 'Monthly', '2024-01-01', '2026-02-01');

INSERT INTO tbldomains VALUES
 (1, 1, ' Listed.example', 'Active', 'enom', 15, '2026-05-01', 0),                      -- twice for one client, one with no registrar: query 4
 (2, 1, 'listed.example', 'Active', '', 15, '2026-06-01', 0),
 (3, 2, 'grace.example', 'Grace', 'enom', 15, '2026-01-01', 0),                        -- two clients: query 4
 (4, 3, 'grace.example', 'Redemption', 'enom', 15, '2026-01-01', 0),
 (5, 4, 'norenew.example', 'Active', 'enom', 15, '2026-05-01', 0),                     -- the copy does not renew: healthy
 (6, 4, 'norenew.example', 'Active', 'enom', 15, '2026-05-01', 1),
 (7, 4, 'left.example', 'Active', 'enom', 15, '2026-05-01', 0),                        -- the others are closed: healthy
 (8, 5, 'left.example', 'Transferred Away', 'enom', 15, '2025-05-01', 0),
 (9, 5, 'left.example', 'Expired', 'enom', 15, '2025-05-01', 0),
 (10, 5, 'left.example', 'Cancelled', 'enom', 15, '2025-05-01', 0),
 (11, 6, ' Reorder.example', 'Active', 'enom', 15, '2026-05-01', 0),                    -- pending copies with an open invoice: query 6
 (20, 6, 'reorder.example', 'Active', 'enom', 15, '2026-05-01', 1),
 (12, 6, ' Reorder.example', 'Pending', '', 15, '2026-01-03', 0),
 (13, 6, 'reorder.example', 'Pending Transfer', 'enom', 15, '2026-01-03', 0),
 (14, 6, 'reorder-late.example', 'Grace', 'enom', 15, '2026-01-01', 0),
 (15, 6, 'reorder-late.example', 'Pending Registration', 'enom', 15, '2026-01-03', 0),
 (16, 6, 'reorder-lost.example', 'Redemption', 'enom', 15, '2026-01-01', 0),
 (17, 6, 'reorder-lost.example', 'Pending', 'enom', 15, '2026-01-03', 0),
 (18, 7, 'reorder.example', 'Pending Transfer', 'enom', 15, '2026-01-03', 0),          -- another client moving it in: healthy
 (19, 7, 'back.example', 'Expired', 'enom', 15, '2025-01-01', 0),                      -- registered again after it expired: healthy
 (52, 7, 'back.example', 'Pending', 'enom', 15, '2026-01-03', 0);                      -- same id as pending service 52: the types must not mix

INSERT INTO tbladdons VALUES (1, 'Daily backup'), (2, 'Dedicated IP');
INSERT INTO tblhostingaddons VALUES
 (1, 70, 1, '', 'Active', 5, 'Monthly', '2025-01-01', '2026-02-01'),                   -- query 5
 (2, 70, 1, 'Daily backup (old name)', 'Suspended', 5, 'Monthly', '2025-02-01', '2026-02-01'),
 (3, 70, 0, 'Extra support', 'Active', 8, 'Monthly', '2025-01-01', '2026-02-01'),      -- typed by hand twice: query 5
 (4, 70, 0, 'Extra support', 'Active', 8, 'Monthly', '2025-03-01', '2026-02-01'),
 (5, 70, 0, 'Site review', 'Active', 8, 'Monthly', '2025-01-01', '2026-02-01'),        -- another one typed by hand: healthy
 (6, 70, 2, '', 'Active', 3, 'Monthly', '2025-01-01', '2026-02-01'),                   -- the copies are closed, free or one-time: healthy
 (7, 70, 2, '', 'Cancelled', 3, 'Monthly', '2025-01-01', '2026-02-01'),
 (8, 70, 2, '', 'Active', 0, 'Monthly', '2025-01-01', '2026-02-01'),
 (9, 70, 2, '', 'Active', 3, 'Free', '2025-01-01', '2026-02-01'),
 (10, 70, 2, '', 'Active', 3, 'Free Account', '2025-01-01', '2026-02-01'),
 (11, 70, 2, '', 'Active', 3, 'One Time', '2025-01-01', '2026-02-01'),
 (12, 71, 1, '', 'Active', 5, 'Monthly', '2025-01-01', '2026-02-01');                  -- same add-on on another service: healthy

INSERT INTO tblinvoices VALUES (100, 'Unpaid', '2026-01-02', 10), (101, 'Payment Pending', '2026-01-02', 10), (102, 'Cancelled', '2026-01-02', 10),
 (103, 'Unpaid', '2026-01-02', 50), (104, 'Overdue', '2026-01-03', 15), (105, 'Collections', '2026-01-03', 15), (106, 'Unpaid', '2026-01-01', 15),
 (107, 'Unpaid', '2026-01-04', 15), (108, 'Unpaid', '2026-01-03', 15), (109, 'Paid', '2026-01-03', 15), (110, 'Unpaid', '2026-02-01', 10);
INSERT INTO tblinvoiceitems (invoiceid, type, relid) VALUES
 (100, 'Hosting', 52), (100, 'Hosting', 52),   -- setup fee and first payment on two lines: one row
 (101, 'Hosting', 53), (102, 'Hosting', 55), (103, 'Hosting', 56), (103, 'Hosting', 57), (103, 'Hosting', 59), (103, 'Hosting', 61), (103, 'Hosting', 62),
 (104, 'DomainRegister', 12), (105, 'DomainTransfer', 13), (106, 'DomainRegister', 15), (107, 'DomainRegister', 17),
 (108, 'DomainTransfer', 18), (108, 'DomainRegister', 52), (109, 'DomainRegister', 12), (110, 'DomainRegister', 11), (110, 'Hosting', 63), (110, 'Addon', 53), (110, 'Domain', 13);
