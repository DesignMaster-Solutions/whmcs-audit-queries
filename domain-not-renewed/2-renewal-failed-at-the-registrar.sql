-- Why it did not renew: domains whose renewal failed in the last 60 days and whose expiry date has not moved since, with the latest error.
-- WHMCS writes these lines to the Activity Log. Paid or not: also catches free domains and renewals you ran by hand.
-- A failure the registrar solved later (the domain sync moved the expiry date) is left out.
-- Read only. Run on a copy of the database.
SELECT d.id, d.userid, d.domain, d.status, d.registrar, d.expirydate,
       l.date AS last_failure, l.description AS last_error
FROM tbldomains d
JOIN tblactivitylog l ON l.id = (
  SELECT MAX(x.id) FROM tblactivitylog x
  WHERE x.date >= CURDATE() - INTERVAL 60 DAY
    AND x.description LIKE CONCAT('Domain Renewal Failed - Domain ID: ', d.id, ' -%'))
WHERE d.status IN ('Active', 'Grace', 'Redemption', 'Expired')
  AND d.expirydate > '1000-01-01'
  AND d.expirydate < l.date + INTERVAL 300 DAY
ORDER BY d.expirydate, d.id;
