-- Synthetic data. Only the columns the queries read.
CREATE TABLE tblconfiguration (setting VARCHAR(64), value TEXT);
CREATE TABLE tblactivitylog (id INT PRIMARY KEY, date DATETIME, description TEXT);
CREATE TABLE tbltask (id INT PRIMARY KEY, name VARCHAR(255), is_enabled TINYINT, is_periodic TINYINT);
CREATE TABLE tbltask_status (task_id INT, in_progress TINYINT, last_run TIMESTAMP NULL, next_due TIMESTAMP NULL);

-- Cron silent since 10:00 while a client logged in at 15:30, and the daily run two days behind the last cron call.
INSERT INTO tblconfiguration VALUES
 ('lastCronInvocationTime', '2026-11-20 10:00:03'),
 ('lastDailyCronInvocationTime', '2026-11-18 09:00:03'),
 ('DailyCronExecutionHour', '09');

INSERT INTO tblactivitylog VALUES
 (1,  '2026-08-10 09:00:03', 'Cron Job: Starting Daily Automation Tasks'),  -- died, but over 90 days ago
 (2,  '2026-08-15 09:00:03', 'Cron Job: Starting Daily Automation Tasks'),
 (3,  '2026-08-15 09:01:00', 'Cron Job: Completed Daily Automation Tasks'),
 (4,  '2026-10-01 09:00:03', 'Cron Job: Starting Daily Automation Tasks'),
 (5,  '2026-10-01 09:01:10', 'Cron Job: Completed Daily Automation Tasks'),
 (6,  '2026-10-02 09:00:03', 'Cron Job: Starting Daily Automation Tasks'),  -- died while suspending
 (7,  '2026-10-02 09:00:40', 'Cron Job: Suspending Service - Service ID: 12'),
 (8,  '2026-10-02 11:20:00', 'Client Login - Client ID: 4'),
 (9,  '2026-10-03 09:00:03', 'Cron Job: Starting Daily Automation Tasks'),
 (10, '2026-10-03 09:01:10', 'Cron Job: Completed Daily Automation Tasks'),
 (11, '2026-10-07 23:58:00', 'Cron Job: Starting Daily Automation Tasks'),  -- three days missed before it; ends after midnight
 (12, '2026-10-08 00:03:00', 'Cron Job: Completed Daily Automation Tasks'),
 (13, '2026-10-08 23:58:00', 'Cron Job: Starting Daily Automation Tasks'),
 (14, '2026-10-08 23:59:00', 'Cron Job: Completed Daily Automation Tasks'),
 (15, '2026-10-09 09:00:03', 'Cron Job: Starting Daily Automation Tasks'),  -- died at once, started again and finished
 (16, '2026-10-09 09:05:03', 'Cron Job: Starting Daily Automation Tasks'),
 (17, '2026-10-09 09:06:00', 'Cron Job: Completed Daily Automation Tasks'),
 (18, '2026-11-18 09:00:03', 'Cron Job: Starting Daily Automation Tasks'),
 (19, '2026-11-18 09:01:00', 'Cron Job: Completed Daily Automation Tasks'),
 (20, '2026-11-20 09:00:03', 'Cron Job: Starting Daily Automation Tasks'),  -- the latest run died, no later start
 (21, '2026-11-20 15:30:00', 'Client Login - Client ID: 7');

INSERT INTO tbltask VALUES
 (1, 'Invoices', 1, 1), (2, 'Process Email Queue', 1, 1), (3, 'Late Fees', 0, 1), (4, 'One-off Task', 1, 0),
 (5, 'Affiliate Reports', 1, 1), (6, 'Overdue Suspensions', 1, 1), (7, 'Domain Expiry', 1, 1);
INSERT INTO tbltask_status VALUES
 (1, 1, '2026-11-15 09:00:03', '2026-11-16 09:00:00'),  -- stuck
 (2, 0, '2026-11-20 10:00:00', '2026-11-20 10:01:00'),
 (3, 0, '2026-10-01 09:00:03', '2026-10-02 09:00:00'),  -- disabled
 (4, 0, '2026-10-01 09:00:03', '2026-10-02 09:00:00'),  -- not periodic
 (5, 0, '2026-11-01 09:00:03', '2026-12-01 09:00:00'),  -- monthly, on time
 (6, 0, '2026-11-18 10:00:03', '2026-11-19 10:00:00'),  -- exactly one day late: not listed yet
 (7, 0, '2026-11-13 09:00:03', '2026-11-14 09:00:00');
