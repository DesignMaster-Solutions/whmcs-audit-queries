-- Why it is stuck: services and domains still Pending whose creation or registration failed in the last 60 days, with the latest error.
-- WHMCS writes these lines to the Activity Log. Paid or not: also catches products set up when the order is placed.
-- Read only. Run on a copy of the database.
SELECT 'service' AS kind, h.id, h.userid, h.domain, l.date AS last_failure, l.description AS last_error
FROM tblhosting h
JOIN tblactivitylog l ON l.id = (
  SELECT MAX(x.id) FROM tblactivitylog x
  WHERE x.date >= CURDATE() - INTERVAL 60 DAY
    AND (x.description = CONCAT('Module Create Failed - Service ID: ', h.id)
      OR x.description LIKE CONCAT('Module Create Failed - Service ID: ', h.id, ' -%')))
WHERE h.domainstatus = 'Pending'
UNION ALL
SELECT 'domain', d.id, d.userid, d.domain, l.date, l.description
FROM tbldomains d
JOIN tblactivitylog l ON l.id = (
  SELECT MAX(x.id) FROM tblactivitylog x
  WHERE x.date >= CURDATE() - INTERVAL 60 DAY
    AND x.description LIKE CONCAT('Domain Registration Failed - Domain ID: ', d.id, ' -%'))
WHERE d.status IN ('Pending', 'Pending Registration')
ORDER BY kind DESC, id;
