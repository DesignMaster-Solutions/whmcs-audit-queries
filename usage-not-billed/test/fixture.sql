-- Synthetic data. Only the columns the queries read. Each row has one job, named in the comment.
SET sql_mode = '';
CREATE TABLE tblproducts (id INT PRIMARY KEY, name TEXT, overagesenabled VARCHAR(10), overagesdisklimit INT, overagesbwlimit INT, overagesdiskprice DECIMAL(6,4), overagesbwprice DECIMAL(6,4));
CREATE TABLE tblhosting (id INT PRIMARY KEY, userid INT, packageid INT, server INT, regdate DATE, domain TEXT, username TEXT, domainstatus VARCHAR(20), billingcycle TEXT, nextduedate DATE, diskusage INT, disklimit INT, bwusage INT, bwlimit INT, lastupdate DATETIME);
CREATE TABLE tblservers (id INT PRIMARY KEY, name TEXT, type TEXT, disabled INT);
CREATE TABLE tblserver_tenants (id INT PRIMARY KEY AUTO_INCREMENT, server_id INT, tenant VARCHAR(255), updated_at TIMESTAMP NULL);
CREATE TABLE tblusage_items (id INT PRIMARY KEY AUTO_INCREMENT, rel_type VARCHAR(200), rel_id INT, metric VARCHAR(200), is_hidden TINYINT, deleted_at TIMESTAMP NULL);
CREATE TABLE tblconfiguration (setting VARCHAR(64), value TEXT);
CREATE TABLE tblinvoices (id INT PRIMARY KEY, userid INT, date DATE);
CREATE TABLE tblinvoiceitems (id INT PRIMARY KEY AUTO_INCREMENT, invoiceid INT, type VARCHAR(30), description TEXT);

SET @read = TIMESTAMP(CURDATE() - INTERVAL 1 DAY, '09:00:00');
INSERT INTO tblservers VALUES (1, 'main', 'cpanel', 0), (2, 'old box', 'plesk', 1), (3, 'new box', 'directadmin', 0), (4, 'licences', 'licensing', 0),
 (5, 'late', 'cpanel', 0), (6, 'empty', 'cpanel', 0), (7, 'stuck', 'cpanel', 0);
INSERT INTO tblproducts VALUES
 (10, 'Basic', '', 0, 0, 0, 0),
 (11, 'Overage in GB', '1,GB,GB', 10, 100, 1.5, 0.25),
 (12, 'Metered disk', '', 0, 0, 0, 0),
 (13, 'Disk costs nothing', '1,MB,MB', 500, 1000, 0, 0.01),
 (14, 'Bandwidth switched off', '1,MB,MB', 1000, 999999999, 0.01, 0),  -- no: the very high limit is on purpose
 (15, 'Stray zero', '0', 0, 0, 0.01, 0.01),                              -- off, although the field is not empty
 (16, 'Metric turned off', '', 0, 0, 0, 0),
 (17, 'Metric deleted', '', 0, 0, 0, 0),
 (18, 'Mailboxes only', '', 0, 0, 0, 0),
 (19, 'Overage in TB', '1,TB,TB', 1, 1, 9, 9),
 (20, 'Both cost nothing', '1,MB,MB', 0, 0, 0, 0),
 (21, 'Metered bandwidth', '', 0, 0, 0, 0);
INSERT INTO tblusage_items (rel_type, rel_id, metric, is_hidden, deleted_at) VALUES
 ('Product', 12, 'diskusage', 0, NULL), ('Product', 12, 'emailaccounts', 0, NULL), ('Product', 12, 'subdomains', 1, NULL),
 ('ProductAddon', 12, 'mysqldatabases', 0, NULL), ('Product', 12, 'parkeddomains', 0, '2026-01-01 00:00:00'),
 ('Product', 16, 'diskusage', 1, NULL),
 ('Product', 17, 'diskusage', 0, '2026-01-01 00:00:00'),
 ('Product', 18, 'emailaccounts', 0, NULL),
 ('Product', 21, 'bandwidthusage', 0, NULL),
 ('ProductAddon', 10, 'diskusage', 0, NULL);                           -- no: add-on 10, not product 10

INSERT INTO tblhosting VALUES
 -- Query 1
 (1, 1, 10, 1, '2025-01-01', 'disk.example', 'disk', 'Active', 'Monthly', '2027-01-01', 1500, 1000, 5, 0, @read),
 (2, 1, 15, 1, '2025-01-01', 'bw.example', 'bw', 'Active', 'Monthly', '2027-01-01', 10, 1000, 900, 800, @read),
 (3, 1, 16, 1, '2025-01-01', 'hidden.example', 'hidden', 'Active', 'Annually', '2027-01-01', 1001, 1000, 5, 0, @read),
 (4, 1, 17, 1, '2025-01-01', 'deleted.example', 'deleted', 'Active', 'Annually', '2027-01-01', 1700, 1000, 5, 0, @read),
 (5, 1, 18, 1, '2025-01-01', 'mail.example', 'mail', 'Active', 'Monthly', '2027-01-01', 1200, 1000, 5, 0, @read),
 (6, 1, 12, 1, '2025-01-01', 'metered.example', 'metered', 'Active', 'Monthly', '2027-01-01', 1200, 1000, 5, 0, @read),    -- no: disk is metered
 (7, 1, 10, 1, '2025-01-01', 'unlimited.example', 'unlimited', 'Active', 'Monthly', '2027-01-01', 9000, 0, 9000, 0, @read), -- no: unlimited
 (8, 1, 10, 1, '2025-01-01', 'atlimit.example', 'atlimit', 'Active', 'Monthly', '2027-01-01', 1000, 1000, 800, 800, @read), -- no: exactly at the limit
 (9, 1, 10, 1, '2025-01-01', 'gone.example', 'gone', 'Terminated', 'Monthly', '2027-01-01', 1500, 1000, 5, 0, @read),       -- no: closed
 (10, 1, 21, 1, '2025-01-01', 'meteredbw.example', 'meteredbw', 'Active', 'Monthly', '2027-01-01', 1, 1000, 900, 800, @read), -- no: bandwidth is metered
 (11, 1, 11, 1, '2025-01-01', 'overages.example', 'overages', 'Active', 'Monthly', '2027-01-01', 1500, 1000, 5, 0, @read),                   -- no: the product has overages on
 -- Query 2
 (20, 2, 11, 1, '2025-01-01', 'over.example', 'over', 'Active', 'Monthly', '2027-01-01', 12800, 0, 1024, 0, @read),          -- 12.5 GB of 10
 (21, 2, 11, 1, '2025-01-01', 'both.example', 'both', 'Active', 'Monthly', '2027-01-01', 11264, 0, 112640, 0, @read),        -- both over, line only on an old invoice
 (22, 2, 11, 1, '2025-01-01', 'charged.example', 'charged', 'Active', 'Monthly', '2027-01-01', 12800, 0, 1024, 0, @read),    -- no: charged last month
 (23, 2, 11, 1, '2025-01-01', 'under.example', 'under', 'Active', 'Monthly', '2027-01-01', 10240, 0, 102400, 0, @read),      -- no: exactly at the soft limit
 (24, 2, 13, 1, '2025-01-01', 'freedisk.example', 'freedisk', 'Active', 'Monthly', '2027-01-01', 900, 0, 1000, 0, @read),    -- no: only disk is over, and disk has no price (query 3)
 (25, 2, 13, 1, '2025-01-01', 'mb.example', 'mb', 'Active', 'Monthly', '2027-01-01', 100, 0, 1500, 0, @read),                -- limits in MB
 (26, 2, 19, 1, '2025-01-01', 'tb.example', 'tb', 'Active', 'Monthly', '2027-01-01', 2097152, 0, 2097152, 0, @read),         -- limits in TB
 (27, 2, 19, 1, '2025-01-01', 'tbok.example', 'tbok', 'Active', 'Monthly', '2027-01-01', 900000, 0, 900000, 0, @read),       -- no: under 1 TB
 (28, 2, 11, 1, '2025-01-01', 'closed.example', 'closed', 'Cancelled', 'Monthly', '2027-01-01', 12800, 0, 0, 0, @read),      -- no: closed
 (29, 2, 14, 1, '2025-01-01', 'offswitch.example', 'offswitch', 'Active', 'Monthly', '2027-01-01', 10, 0, 5000, 0, @read),   -- no: bandwidth switched off
 (30, 2, 20, 1, '2025-01-01', 'noprice.example', 'noprice', 'Active', 'Monthly', '2027-01-01', 50, 0, 50, 0, @read),         -- no: neither has a price (query 3)
 (31, 2, 20, 1, '2025-01-01', 'noprice2.example', 'noprice2', 'Cancelled', 'Monthly', '2027-01-01', 50, 0, 50, 0, @read),    -- not counted in query 3
 -- Query 4
 (40, 4, 10, 1, '2025-01-01', 'nouser.example', '', 'Active', 'Monthly', '2027-01-01', 0, 0, 0, 0, '0000-00-00 00:00:00'),
 (41, 4, 10, 1, '2025-01-01', 'stopped.example', 'stopped', 'Suspended', 'Monthly', '2027-01-01', 0, 0, 0, 0, @read - INTERVAL 4 DAY),
 (42, 4, 10, 1, '2025-01-01', 'yesterday.example', 'yesterday', 'Active', 'Monthly', '2027-01-01', 0, 0, 0, 0, @read - INTERVAL 2 DAY),     -- no: two days behind
 (43, 4, 10, 1, CURDATE(), 'today.example', 'today', 'Active', 'Monthly', '2027-01-01', 0, 0, 0, 0, '0000-00-00 00:00:00'),                  -- no: ordered today
 (44, 4, 10, 1, '2025-01-01', 'closed4.example', 'closed4', 'Terminated', 'Monthly', '2027-01-01', 0, 0, 0, 0, '0000-00-00 00:00:00'),       -- no: closed
 (45, 4, 10, 1, CURDATE() - INTERVAL 2 DAY, 'twodaysold.example', 'twodaysold', 'Active', 'Monthly', '2027-01-01', 0, 0, 0, 0, '0000-00-00 00:00:00'), -- no: ordered two days ago
 (46, 4, 10, 1, CURDATE() - INTERVAL 10 DAY, 'tendaysold.example', 'tendaysold', 'Active', 'Monthly', '2027-01-01', 0, 0, 0, 0, '0000-00-00 00:00:00'),
 -- Query 5
 (50, 5, 10, 2, '2025-01-01', 'plesk1.example', 'plesk1', 'Active', 'Monthly', '2027-01-01', 0, 0, 0, 0, @read - INTERVAL 9 DAY),
 (51, 5, 10, 2, '2025-01-01', 'plesk2.example', 'plesk2', 'Active', 'Monthly', '2027-01-01', 0, 0, 0, 0, @read - INTERVAL 8 DAY),
 (52, 5, 10, 3, '2025-01-01', 'never.example', 'never', 'Active', 'Monthly', '2027-01-01', 0, 0, 0, 0, '0000-00-00 00:00:00'),
 (53, 5, 10, 4, '2025-01-01', 'licence.example', 'licence', 'Active', 'Monthly', '2027-01-01', 0, 0, 0, 0, '0000-00-00 00:00:00'),           -- no: not a hosting panel
 (54, 5, 10, 5, '2025-01-01', 'twodays.example', 'twodays', 'Active', 'Monthly', '2027-01-01', 0, 0, 0, 0, @read - INTERVAL 1 DAY),           -- no: read in the last 3 days
 (55, 5, 10, 6, '2025-01-01', 'left.example', 'left', 'Cancelled', 'Monthly', '2027-01-01', 0, 0, 0, 0, @read - INTERVAL 90 DAY),            -- no: nothing active on that server
 (56, 5, 10, 7, '2025-01-01', 'stuck.example', 'stuck', 'Active', 'Monthly', '2027-01-01', 0, 0, 0, 0, @read - INTERVAL 4 DAY),
 -- Query 7
 (70, 7, 12, 1, '2025-01-01', 'yearly.example', 'yearly', 'Active', 'Annually', '2027-06-01', 1, 0, 1, 0, @read),
 (71, 7, 12, 1, '2025-01-01', 'free.example', 'free', 'Active', 'Free Account', '2025-01-01', 1, 0, 1, 0, @read),
 (72, 7, 18, 1, '2025-01-01', 'once.example', 'once', 'Active', 'One Time', '2025-01-01', 1, 0, 1, 0, @read),
 (73, 7, 12, 1, '2025-01-01', 'closed7.example', 'closed7', 'Cancelled', 'Annually', '2027-06-01', 1, 0, 1, 0, @read),                      -- no: closed
 (74, 7, 10, 1, '2025-01-01', 'plain.example', 'plain', 'Active', 'Annually', '2027-06-01', 1, 0, 1, 0, @read),                            -- no: no metric
 (75, 7, 18, 1, '2025-01-01', 'twoyears.example', 'twoyears', 'Active', 'Biennially', '2028-02-01', 1, 0, 1, 0, @read),                    -- waits longer than service 70
 (76, 7, 12, 1, '2025-01-01', 'nodate.example', 'nodate', 'Active', 'Quarterly', '0000-00-00', 1, 0, 1, 0, @read),                        -- no due date: never billed either
 -- Query 8
 (80, 8, 10, 1, '2025-01-01', 'cancelled.example', 'cancelled', 'Cancelled', 'Monthly', '2026-01-01', 1, 0, 1, 0, @read),
 (81, 8, 10, 3, '2025-01-01', 'moved.example', 'moved', 'Active', 'Monthly', '2027-01-01', 1, 0, 1, 0, '0000-00-00 00:00:00'),
 (82, 8, 10, 1, '2025-01-01', 'suspended.example', 'suspended', 'Suspended', 'Monthly', '2026-01-01', 1, 0, 1, 0, @read),                 -- no: still a service
 (83, 8, 10, 1, '2025-01-01', 'removed.example', 'removed', 'Terminated', 'Monthly', '2026-01-01', 1, 0, 1, 0, @read),                     -- no: no longer on the server
 (84, 8, 10, 1, '2025-01-01', 'pending.example', 'pending', 'Pending', 'Monthly', '2026-01-01', 1, 0, 1, 0, @read), -- no: the order is still being set up
 (79, 8, 10, 1, '2024-01-01', 'cancelled.example', 'cancelled', 'Terminated', 'Monthly', '2025-01-01', 1, 0, 1, 0, @read),                 -- an older service with the same domain
 (85, 8, 10, 3, '2025-01-01', 'half.example', 'half', 'Pending', 'Monthly', '2027-01-01', 1, 0, 1, 0, '0000-00-00 00:00:00'),
 (86, 8, 10, 5, '2025-01-01', 'moved.example', 'moved2', 'Suspended', 'Monthly', '2027-01-01', 1, 0, 1, 0, @read);

-- What the metrics task finds on each server.
INSERT INTO tblserver_tenants (server_id, tenant, updated_at) VALUES
 (1, 'cancelled.example', @read), (1, 'moved.example', @read), (1, 'nobody.example', @read - INTERVAL 12 HOUR), (1, 'suspended.example', @read), (1, 'pending.example', @read),
 (1, 'aaa.example', @read), (1, 'half.example', @read), (1, 'over.example', @read),
 (1, 'removed.example', @read - INTERVAL 30 DAY),
 (2, 'oldserver.example', '2026-02-01 09:00:00');                      -- a server no longer read: judged against its own last reading

INSERT INTO tblinvoices VALUES (1, 2, CURDATE() - INTERVAL 20 DAY), (2, 2, CURDATE() - INTERVAL 80 DAY), (3, 3, CURDATE() - INTERVAL 20 DAY);
INSERT INTO tblinvoiceitems (invoiceid, type, description) VALUES
 (1, '', 'Overage in GB - charged.example (01/11/2026 - 30/11/2026)\nTotal Disk Usage = 12.5 GB - Overage Charge = 2.5 GB @ 1.50/GB'),
 (1, 'Hosting', 'Overage in GB hosting plan'),                         -- no domain on the line
 (1, 'Hosting', 'Monthly plan - over.example'),                        -- the domain, but no overage
 (2, '', 'Overage in GB - both.example\nTotal Disk Usage = 11.0 GB - Overage Charge = 1.0 GB @ 1.50/GB'),
 (3, '', 'Overage in GB - over.example\nTotal Disk Usage = 11.0 GB - Overage Charge = 1.0 GB @ 1.50/GB'); -- another client

INSERT INTO tblconfiguration VALUES ('UpdateStatsAuto', ''), ('MetricUsageInvoicing', ''), ('MetricUsageCollection', '0'), ('MetricUsageOther', '');
