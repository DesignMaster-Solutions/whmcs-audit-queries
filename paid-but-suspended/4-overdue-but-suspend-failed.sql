-- Overdue services still Active because the server module refused the suspension in the last 60 days.
-- WHMCS writes "Module Suspend Failed" only to the Activity Log, so nobody sees it.
-- Read only. Run on a copy of the database.
SELECT h.id, h.userid, h.domain, h.nextduedate, MAX(l.date) AS last_failure
FROM tblactivitylog l
JOIN tblhosting h ON l.description = CONCAT('Module Suspend Failed - Service ID: ', h.id)
  OR l.description LIKE CONCAT('Module Suspend Failed - Service ID: ', h.id, ' -%')
WHERE l.date >= CURDATE() - INTERVAL 60 DAY AND l.date >= h.nextduedate
  AND h.domainstatus = 'Active' AND h.nextduedate > '1000-01-01' AND h.nextduedate < CURDATE()
GROUP BY h.id, h.userid, h.domain, h.nextduedate
ORDER BY h.id;
