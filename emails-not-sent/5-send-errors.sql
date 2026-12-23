-- Errors WHMCS wrote in the activity log while sending e-mail, one row per message. Look at last_seen first.
-- Read only. Run on a copy of the database.
SELECT LEFT(description, 160) AS log_line, COUNT(*) AS times, COUNT(DISTINCT NULLIF(userid, 0)) AS clients,
       MIN(date) AS first_seen, MAX(date) AS last_seen
FROM tblactivitylog
WHERE description NOT LIKE 'Email Sent to %'
  AND (description LIKE '%Email%Send%Aborted%'
    OR description LIKE '%Email Sending Failed%'
    OR description LIKE '%No recipients provided%'
    OR description LIKE '%following recipients failed%'
    OR description LIKE '%Message Body Empty%'
    OR description LIKE '%Could not instantiate mail function%'
    OR description LIKE '%SMTP connect() failed%'
    OR description LIKE '%Could not connect to SMTP host%'
    OR description LIKE '%Could not authenticate%'
    OR description LIKE '%Sender verify failed%')
GROUP BY LEFT(description, 160)
ORDER BY last_seen DESC, log_line;
