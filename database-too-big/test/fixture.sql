-- Synthetic data only: the few WHMCS columns these queries read.
CREATE TABLE tblactivitylog (id INT PRIMARY KEY AUTO_INCREMENT, date DATETIME, description TEXT);
CREATE TABLE tbladminlog (id INT PRIMARY KEY AUTO_INCREMENT, logintime DATETIME);
CREATE TABLE tblemails (id INT PRIMARY KEY AUTO_INCREMENT, date DATETIME, subject TEXT, message LONGTEXT);
CREATE TABLE tblgatewaylog (id INT PRIMARY KEY AUTO_INCREMENT, date DATETIME);
CREATE TABLE tbllog_register (id INT PRIMARY KEY AUTO_INCREMENT, name VARCHAR(255), namespace VARCHAR(255), namespace_value TEXT, created_at DATETIME);
CREATE TABLE tblticketmaillog (id INT PRIMARY KEY AUTO_INCREMENT, date DATETIME);
CREATE TABLE tblwhoislog (id INT PRIMARY KEY AUTO_INCREMENT, date DATETIME);
CREATE TABLE tblconfiguration (setting VARCHAR(64), value TEXT, updated_at DATETIME);
CREATE TABLE tblerrorlog (id INT PRIMARY KEY AUTO_INCREMENT, message VARCHAR(255), filename VARCHAR(255), created_at DATETIME);

-- 0 to 9999, to write many rows in one go.
CREATE TABLE seq (n INT PRIMARY KEY);
INSERT INTO seq (n) VALUES (0), (1), (2), (3), (4), (5), (6), (7), (8), (9);
INSERT INTO seq (n) SELECT a.n + 10 * b.n + 100 * c.n + 1000 * d.n FROM seq a, seq b, seq c, seq d WHERE b.n + c.n + d.n > 0;

-- Query 1. MyISAM, because its size on disk is exact right after the insert.
CREATE TABLE tblmodulelog (id INT PRIMARY KEY, date DATETIME, response LONGTEXT) ENGINE=MyISAM;
CREATE TABLE mod_shop_log (id INT PRIMARY KEY, body LONGTEXT) ENGINE=MyISAM;
CREATE TABLE mod_small_log (id INT PRIMARY KEY, body LONGTEXT) ENGINE=MyISAM;
INSERT INTO mod_shop_log SELECT n, REPEAT('x', 4194304) FROM seq WHERE n < 6;                             -- 24 MB
INSERT INTO mod_small_log SELECT n, REPEAT('x', 4194304) FROM seq WHERE n < 4;                            -- 16 MB: fine
INSERT INTO tblmodulelog SELECT n, '2026-05-01 10:00:00', REPEAT('x', 4194304) FROM seq WHERE n < 4;
DELETE FROM tblmodulelog WHERE id IN (0, 1);                                                               -- 16 MB, half of it empty: 16 + 8

-- Query 2. The last activity line is 2026-06-01 10:00:00, so a year back is 2025-06-01 10:00:00: that second is kept, the one before is old.
INSERT INTO tblactivitylog (date, description) VALUES ('2026-06-01 10:00:00', 'Cron Job: Completed'), ('2025-06-01 10:00:00', 'Edge'), ('2025-06-01 09:59:59', 'Old');
INSERT INTO tbladminlog (logintime) SELECT '2025-06-01 09:59:59' - INTERVAL n DAY FROM seq WHERE n < 2;
INSERT INTO tblemails (date, subject, message) SELECT '2025-06-01 09:59:59' - INTERVAL n DAY, 'Old', 'short' FROM seq WHERE n < 3;
INSERT INTO tblgatewaylog (date) SELECT '2025-06-01 09:59:59' - INTERVAL n DAY FROM seq WHERE n < 4;
INSERT INTO tbllog_register (name, namespace, namespace_value, created_at) SELECT 'Cancelled', 'CancellationRequests.cancelled', '0', '2025-06-01 09:59:59' - INTERVAL n DAY FROM seq WHERE n < 5;
INSERT INTO tblmodulelog SELECT 10 + n, '2025-06-01 09:59:59' - INTERVAL n DAY, 'x' FROM seq WHERE n < 6;
INSERT INTO tblticketmaillog (date) SELECT '2025-06-01 09:59:59' - INTERVAL n DAY FROM seq WHERE n < 7;
INSERT INTO tblwhoislog (date) SELECT '2025-06-01 09:59:59' - INTERVAL n DAY FROM seq WHERE n < 8;

-- Query 3. One row every 15 minutes.
INSERT INTO tbllog_register (name, namespace, namespace_value, created_at)
  SELECT 'Emails Sent', 'ProcessEmailQueue.sent', '0', '2026-06-01 10:00:00' - INTERVAL 15 * n MINUTE FROM seq;                                        -- 10,000 zeros
INSERT INTO tbllog_register (name, namespace, namespace_value, created_at)
  SELECT 'Failed Emails', 'ProcessEmailQueue.failed', '0', '2026-06-01 10:00:00' - INTERVAL 15 * n MINUTE FROM seq WHERE n > 0;                        -- 9,999 zeros
INSERT INTO tbllog_register (name, namespace, namespace_value, created_at)
  SELECT 'Jobs Executed', 'RunJobsQueue.executed', IF(n < 5, '3', '0'), '2026-06-01 10:00:00' - INTERVAL 15 * n MINUTE FROM seq;                       -- 10,000 rows, 9,995 zeros
INSERT INTO tbllog_register (name, namespace, namespace_value, created_at)
  SELECT 'Emails Queued', 'EmailCampaigns.queued', '0', '2026-06-01 10:00:00' - INTERVAL 15 * n MINUTE FROM seq
  UNION ALL SELECT 'Emails Queued', 'EmailCampaigns.queued', '0', '2026-06-01 10:00:00';                                                               -- 10,001 zeros

-- Query 4.
INSERT INTO tblconfiguration VALUES
 ('ModuleDebugMode', 'on', '2026-02-01 10:00:00'), ('LogErrors', 'on', '2019-03-11 13:11:24'), ('SQLErrorReporting', 'on', '2026-02-02 10:00:00'),
 ('DisplayErrors', '1', '2026-02-03 10:00:00'), ('HooksDebugMode', 'on', '2026-02-04 10:00:00'), ('MaintenanceMode', 'on', '2026-02-05 10:00:00');

-- Query 5. Thirty days back is 2026-05-02 10:00:00.
INSERT INTO tblactivitylog (date, description)
  SELECT '2026-05-02 10:00:00' + INTERVAL n HOUR, CONCAT(RPAD('Email Sending Aborted by Hook (Subject: Welcome)', 100, '.'), ' try ', n) FROM seq WHERE n < 500;  -- 500, the first exactly 30 days back
INSERT INTO tblactivitylog (date, description)
  SELECT '2026-05-02 09:59:59' + INTERVAL n HOUR, 'Gateway Module "old" Not Activated' FROM seq WHERE n < 500;                                                   -- 499 inside the 30 days
INSERT INTO tblactivitylog (date, description)
  SELECT '2026-05-02 10:00:00' + INTERVAL n DIV 2 HOUR, 'Failed to initialise payment gateway module' FROM seq WHERE n < 501;                                    -- 501, two of them exactly 30 days back

-- Query 6.
INSERT INTO tblerrorlog (message, filename, created_at)
  SELECT IF(n < 300, 'Undefined array key "code"', 'Constant A already defined'), 'includes/hooks/shop.php', '2026-06-01 08:00:00' + INTERVAL n SECOND FROM seq WHERE n < 500;
INSERT INTO tblerrorlog (message, filename, created_at)
  SELECT 'Undefined variable $x', 'modules/addons/quiet/hooks.php', '2026-06-01 08:00:00' FROM seq WHERE n < 499;
INSERT INTO tblerrorlog (message, filename, created_at)
  SELECT 'Undefined array key "id"', 'includes/hooks/mail.php', '2026-06-01 08:00:00' + INTERVAL n DIV 2 SECOND FROM seq WHERE n < 501;

-- Query 7.
INSERT INTO tblemails (date, subject, message) VALUES
 ('2026-05-10 10:00:00', 'Newsletter', CONCAT('<img src="data:image/png;base64,', REPEAT('A', 1048576), '">')),
 ('2026-05-11 10:00:00', 'Newsletter', REPEAT('x', 1048576)),   -- same subject, no pasted image
 ('2026-05-12 10:00:00', 'Invoice', REPEAT('x', 102400)),       -- exactly 100 KB
 ('2026-05-13 10:00:00', 'Reminder', REPEAT('x', 102399)),      -- one byte less
 ('2026-05-14 10:00:00', 'Logo', 'src="data:image/png;base64,AAAA"');  -- pasted, but tiny
DROP TABLE seq;
