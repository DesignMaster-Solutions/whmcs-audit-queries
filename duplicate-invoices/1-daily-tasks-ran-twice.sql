-- Days in the last 90 when the WHMCS daily automation started more than once (two crons, or a manual run on top of the cron).
-- Each extra run can generate the same renewal invoice again. Read only. Run on a copy of the database.
SELECT DATE(date) AS day, COUNT(*) AS daily_runs
FROM tblactivitylog
WHERE description = 'Cron Job: Starting Daily Automation Tasks'
  AND date >= CURDATE() - INTERVAL 90 DAY
GROUP BY DATE(date)
HAVING COUNT(*) > 1
ORDER BY day DESC;
