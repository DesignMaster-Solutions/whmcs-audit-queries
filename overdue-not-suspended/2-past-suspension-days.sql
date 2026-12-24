-- Automatic suspension is on, no override protects the service, it is past Suspend Days and it is still Active.
-- last_error = what the server module answered to the last failed try. Empty = no failed try left in the Activity Log.
-- Read only. Run on a copy of the database.
SELECT h.id AS service_id, h.userid AS client_id, h.domain, h.nextduedate,
       DATEDIFF(CURDATE(), h.nextduedate) AS days_overdue, s.days AS suspend_days, f.failures, DATE(l.date) AS last_failure,
       SUBSTRING(l.description, LOCATE(' - Error: ', l.description) + 10) AS last_error
FROM tblhosting h
JOIN (
  SELECT MAX(CASE WHEN setting = 'AutoSuspension' THEN value END) AS enabled,
         CAST(COALESCE(MAX(CASE WHEN setting = 'AutoSuspensionDays' THEN value END), '0') AS SIGNED) AS days
  FROM tblconfiguration
  WHERE setting IN ('AutoSuspension', 'AutoSuspensionDays')
) s ON s.enabled = 'on'
LEFT JOIN (
  SELECT CAST(SUBSTRING_INDEX(SUBSTRING(description, LOCATE(' ID: ', description) + 5), ' ', 1) AS UNSIGNED) AS service_id,
         COUNT(*) AS failures, MAX(id) AS last_log
  FROM tblactivitylog
  WHERE description LIKE 'Module Suspend Failed - Service ID: %'
  GROUP BY service_id
) f ON f.service_id = h.id
LEFT JOIN tblactivitylog l ON l.id = f.last_log
WHERE h.domainstatus = 'Active' AND h.billingcycle NOT IN ('Free Account', 'One Time')
  AND h.nextduedate > '1000-01-01' AND DATEDIFF(CURDATE(), h.nextduedate) > s.days + 1
  AND NOT (h.overideautosuspend = 1 AND (h.overidesuspenduntil < '1000-01-01' OR h.overidesuspenduntil >= CURDATE()))
ORDER BY h.nextduedate, h.id;
