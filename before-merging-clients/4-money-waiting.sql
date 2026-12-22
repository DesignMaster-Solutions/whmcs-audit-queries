-- Possible duplicates where an account holds credit or an unpaid invoice, with what each one holds. Matched like query 3.
-- names = accounts means every account has its own name: usually an agency or a family sharing an e-mail or a tax ID, not one client.
-- Those are listed last. Needs MySQL 8 or MariaDB 10. Read only. Run on a copy of the database.
SELECT k.matched_on, COUNT(*) AS accounts,
       COUNT(DISTINCT LOWER(TRIM(c.firstname)), LOWER(TRIM(c.lastname))) AS names,
       GROUP_CONCAT(CONCAT('#', c.id, ' ', c.status, ' services:', c.services, ' domains:', c.domains,
         ' credit:', c.credit, ' unpaid:', c.unpaid, ' cards:', c.cards) ORDER BY c.id SEPARATOR ' | ') AS clients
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
JOIN (
  SELECT id, firstname, lastname, status, credit,
         (SELECT COUNT(*) FROM tblhosting h WHERE h.userid = tblclients.id
            AND h.domainstatus IN ('Active', 'Suspended')) AS services,
         (SELECT COUNT(*) FROM tbldomains d WHERE d.userid = tblclients.id
            AND d.status NOT IN ('Expired', 'Transferred Away', 'Cancelled', 'Fraud')) AS domains,
         (SELECT COUNT(*) FROM tblinvoices i WHERE i.userid = tblclients.id AND i.status = 'Unpaid') AS unpaid,
         (SELECT COUNT(*) FROM tblpaymethods p WHERE p.userid = tblclients.id AND p.deleted_at IS NULL) AS cards
  FROM tblclients
) c ON c.id = k.id
GROUP BY k.matched_on, k.match_key
HAVING COUNT(*) > 1 AND SUM(c.credit > 0 OR c.unpaid > 0) > 0
ORDER BY COUNT(DISTINCT LOWER(TRIM(c.firstname)), LOWER(TRIM(c.lastname))) = COUNT(*), MIN(c.id), k.matched_on;
