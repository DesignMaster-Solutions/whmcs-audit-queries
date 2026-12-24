-- E-mails WHMCS received for a support department and did not import, by reason, in the last 90 days of the import log.
-- README.md says what each status means. Older entries keep the text WHMCS wrote at the time instead of a code.
-- Read only. Run on a copy of the database.
SELECT m.status, COUNT(*) AS emails, COUNT(DISTINCT m.email) AS senders, MIN(m.date) AS first_seen, MAX(m.date) AS last_seen
FROM tblticketmaillog m
WHERE m.status NOT LIKE '%successful%'
  AND m.date >= (SELECT MAX(date) FROM tblticketmaillog) - INTERVAL 90 DAY
GROUP BY m.status
ORDER BY emails DESC, m.status;
