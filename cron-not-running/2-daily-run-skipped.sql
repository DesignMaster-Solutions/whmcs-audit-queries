-- cron.php is being called, but the daily run (invoices, reminders, charges, suspensions) has not started for more than 26 hours.
-- Usual cause: no cron call falls inside the hour set in Automation Settings (daily_hour).
-- last_daily_run empty = the daily run has never started.
-- Read only. Run on a copy of the database.
SELECT (SELECT value FROM tblconfiguration WHERE setting = 'DailyCronExecutionHour') AS daily_hour,
       d.last_daily_run, c.last_cron_call, TIMESTAMPDIFF(HOUR, d.last_daily_run, c.last_cron_call) AS hours_since_daily_run
FROM (SELECT CAST(value AS DATETIME) AS last_cron_call FROM tblconfiguration
      WHERE setting = 'lastCronInvocationTime' AND value > '') c
LEFT JOIN (SELECT CAST(value AS DATETIME) AS last_daily_run FROM tblconfiguration
           WHERE setting = 'lastDailyCronInvocationTime' AND value > '') d ON 1 = 1
WHERE d.last_daily_run IS NULL OR d.last_daily_run < c.last_cron_call - INTERVAL 26 HOUR;
