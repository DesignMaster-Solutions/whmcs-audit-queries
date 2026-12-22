-- Accounts that look like one client but are in different currencies: do not merge these. Matched by mailbox (ignoring +tags and Gmail
-- dots) or by tax ID (ignoring punctuation). names = how many different full names the group has.
-- Needs MySQL 8 or MariaDB 10. Read only. Run on a copy of the database.
SELECT k.matched_on, COUNT(*) AS accounts,
       COUNT(DISTINCT LOWER(TRIM(c.firstname)), LOWER(TRIM(c.lastname))) AS names,
       GROUP_CONCAT(CONCAT('#', c.id, ' ', cur.code) ORDER BY c.id SEPARATOR ' | ') AS clients
FROM (
  SELECT id, 'mailbox' AS matched_on,
         CASE WHEN SUBSTRING_INDEX(LOWER(TRIM(email)), '@', -1) IN ('gmail.com', 'googlemail.com')
              THEN CONCAT(REPLACE(SUBSTRING_INDEX(SUBSTRING_INDEX(LOWER(TRIM(email)), '@', 1), '+', 1), '.', ''), '@gmail.com')
              ELSE CONCAT(SUBSTRING_INDEX(SUBSTRING_INDEX(LOWER(TRIM(email)), '@', 1), '+', 1), '@',
                          SUBSTRING_INDEX(LOWER(TRIM(email)), '@', -1)) END AS match_key
  FROM tblclients
  WHERE email LIKE '%@%'
  UNION ALL
  SELECT id, 'tax ID', REGEXP_REPLACE(UPPER(tax_id), '[^A-Z0-9]', '')
  FROM tblclients
  WHERE tax_id REGEXP '[1-9]'
) k
JOIN tblclients c ON c.id = k.id
JOIN tblcurrencies cur ON cur.id = c.currency
GROUP BY k.matched_on, k.match_key
HAVING COUNT(DISTINCT c.currency) > 1
ORDER BY MIN(c.id), k.matched_on;
