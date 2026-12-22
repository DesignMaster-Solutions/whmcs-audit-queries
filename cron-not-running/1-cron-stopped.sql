-- The server no longer calls cron.php (or never did): WHMCS kept logging activity more than two hours after the last cron call.
-- Compares two times stored by WHMCS, not the clock of the database server, so it also works on a copy made days ago.
-- last_cron_call empty = this install has never recorded a cron call.
-- Read only. Run on a copy of the database.
SELECT c.last_cron_call, l.last_activity, TIMESTAMPDIFF(HOUR, c.last_cron_call, l.last_activity) AS hours_silent
FROM (SELECT MAX(date) AS last_activity FROM tblactivitylog) l
LEFT JOIN (SELECT CAST(value AS DATETIME) AS last_cron_call FROM tblconfiguration
           WHERE setting = 'lastCronInvocationTime') c ON 1 = 1
WHERE l.last_activity IS NOT NULL
  AND (c.last_cron_call IS NULL OR c.last_cron_call < l.last_activity - INTERVAL 2 HOUR);
