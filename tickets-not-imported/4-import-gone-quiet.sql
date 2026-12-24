-- The import went silent: at least 30 e-mails in its last 30 days of work, then nothing for more than 7 days.
-- Compares two times stored by WHMCS, not the clock of the database server, so it also works on a copy made days ago.
-- Read only. Run on a copy of the database.
SELECT l.last_email, a.last_activity, DATEDIFF(a.last_activity, l.last_email) AS days_quiet, COUNT(*) AS emails_in_last_30_days
FROM (SELECT MAX(date) AS last_email FROM tblticketmaillog) l
JOIN (SELECT MAX(date) AS last_activity FROM tblactivitylog) a ON a.last_activity > l.last_email + INTERVAL 7 DAY
JOIN tblticketmaillog m ON m.date >= l.last_email - INTERVAL 30 DAY
GROUP BY l.last_email, a.last_activity
HAVING COUNT(*) >= 30;
