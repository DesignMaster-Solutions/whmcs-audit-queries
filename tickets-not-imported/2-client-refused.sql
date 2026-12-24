-- The refused e-mails of query 1 that came from a client, a contact or a login user: people who think you are ignoring them.
-- Automatic replies and e-mails your staff rejected are left out. accounts = how many client accounts use that address.
-- Needs WHMCS 8 or newer (tblusers). Read only. Run on a copy of the database.
SELECT MIN(k.client_id) AS client_id, COUNT(DISTINCT k.client_id) AS accounts, LOWER(m.email) AS email, m.status,
  COUNT(DISTINCT m.id) AS emails, MAX(m.date) AS last_refused
FROM tblticketmaillog m
JOIN (SELECT id AS client_id, email FROM tblclients
      UNION SELECT userid, email FROM tblcontacts
      UNION SELECT uc.client_id, u.email FROM tblusers u JOIN tblusers_clients uc ON uc.auth_user_id = u.id) k ON k.email = m.email
WHERE m.email <> ''
  AND m.status NOT LIKE '%successful%'
  AND m.status NOT IN ('autoResponder', 'rejectedByOperator')
  AND m.date >= (SELECT MAX(date) FROM tblticketmaillog) - INTERVAL 90 DAY
GROUP BY LOWER(m.email), m.status
ORDER BY last_refused DESC, email, m.status;
