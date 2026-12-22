-- Automatic termination is on and these services and add-ons are past Termination Days, but still Active or Suspended.
-- An item that is also in query 1 failed on the server. One that is not has no failed try left in the log.
-- service_status = deleted: the add-on outlived its service.
-- Read only. Run on a copy of the database.
SELECT x.kind, x.item_id, x.userid AS client_id, x.name, x.status, x.service_status, x.nextduedate,
       DATEDIFF(CURDATE(), x.nextduedate) AS days_overdue, s.days AS termination_days, x.suspension_override
FROM (
  SELECT 'service' AS kind, id AS item_id, userid, domain AS name, domainstatus AS status, domainstatus AS service_status, nextduedate, billingcycle,
         overideautosuspend AS suspension_override
  FROM tblhosting
  UNION ALL
  SELECT 'addon', a.id, a.userid, COALESCE(NULLIF(a.name, ''), d.name), a.status, COALESCE(h.domainstatus, 'deleted'), a.nextduedate, a.billingcycle, NULL
  FROM tblhostingaddons a LEFT JOIN tbladdons d ON d.id = a.addonid LEFT JOIN tblhosting h ON h.id = a.hostingid
) x
JOIN (
  SELECT MAX(CASE WHEN setting = 'AutoTermination' THEN value END) AS enabled,
         CAST(COALESCE(MAX(CASE WHEN setting = 'AutoTerminationDays' THEN value END), '0') AS SIGNED) AS days
  FROM tblconfiguration
  WHERE setting IN ('AutoTermination', 'AutoTerminationDays')
) s ON s.enabled = 'on'
WHERE x.status IN ('Active', 'Suspended') AND x.billingcycle NOT IN ('Free Account', 'Free', 'One Time')
  AND x.nextduedate > '1000-01-01' AND DATEDIFF(CURDATE(), x.nextduedate) > s.days + 1
ORDER BY x.nextduedate, x.kind, x.item_id;
