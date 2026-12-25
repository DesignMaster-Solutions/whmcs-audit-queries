-- The same install after the clean-up, right at the edge of each limit: no query may list anything.
DROP TABLE mod_shop_log;
DROP TABLE tblmodulelog;
CREATE TABLE tblmodulelog (id INT PRIMARY KEY, date DATETIME, response LONGTEXT) ENGINE=MyISAM;
INSERT INTO tblmodulelog VALUES (1, '2025-06-01 10:00:00', 'x');
DELETE FROM tblactivitylog WHERE date < '2025-06-01 10:00:00' OR date = '2026-05-02 10:00:00';
UPDATE tbladminlog SET logintime = '2025-06-01 10:00:00';
UPDATE tblemails SET date = '2025-06-01 10:00:00' WHERE date < '2025-06-01 10:00:00';
UPDATE tblgatewaylog SET date = '2025-06-01 10:00:00';
UPDATE tblticketmaillog SET date = '2025-06-01 10:00:00';
UPDATE tblwhoislog SET date = '2025-06-01 10:00:00';
UPDATE tbllog_register SET created_at = '2025-06-01 10:00:00' WHERE created_at < '2025-06-01 10:00:00';
DELETE FROM tbllog_register WHERE namespace IN ('ProcessEmailQueue.sent', 'EmailCampaigns.queued') AND created_at = '2026-06-01 10:00:00';
UPDATE tblconfiguration SET value = '' WHERE setting IN ('ModuleDebugMode', 'LogErrors');
UPDATE tblconfiguration SET value = '0' WHERE setting = 'DisplayErrors';
UPDATE tblconfiguration SET value = 'off' WHERE setting = 'HooksDebugMode';
UPDATE tblconfiguration SET value = NULL WHERE setting = 'SQLErrorReporting';
DELETE FROM tblerrorlog WHERE created_at = '2026-06-01 08:00:00' AND filename LIKE 'includes%';
UPDATE tblemails SET message = LEFT(message, 102399);
