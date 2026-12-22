-- Same install with a working cron, right at the edge of each limit: every query must return nothing.
UPDATE tblconfiguration SET value = '2026-11-20 13:30:00' WHERE setting = 'lastCronInvocationTime';
UPDATE tblconfiguration SET value = '2026-11-19 11:30:00' WHERE setting = 'lastDailyCronInvocationTime';
DELETE FROM tblactivitylog WHERE id BETWEEN 4 AND 17 OR id = 20;
INSERT INTO tblactivitylog VALUES
 (22, '2026-11-19 09:00:03', 'Cron Job: Starting Daily Automation Tasks'),
 (23, '2026-11-19 09:01:00', 'Cron Job: Completed Daily Automation Tasks'),
 (24, '2026-11-20 09:59:00', 'Cron Job: Starting Daily Automation Tasks'),
 (25, '2026-11-20 09:59:50', 'Cron Job: Completed Daily Automation Tasks'),
 (26, '2026-11-20 13:45:00', 'Cron Job: Starting Daily Automation Tasks');  -- under 2 hours old, may still be running
DELETE FROM tbltask_status WHERE task_id IN (1, 7);
