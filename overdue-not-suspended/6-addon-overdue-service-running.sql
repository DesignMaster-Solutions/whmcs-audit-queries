-- Add-ons more than 7 days overdue on a service that is Active and paid up: the client stopped paying for the add-on only.
-- suspend_parent = 1: the add-on is set to suspend its service. 0 or empty: it is not, so the service stays online.
-- Read only. Run on a copy of the database.
SELECT a.id AS addon_id, a.userid AS client_id, COALESCE(NULLIF(a.name, ''), d.name) AS addon, a.status AS addon_status,
       a.recurring, a.nextduedate, DATEDIFF(CURDATE(), a.nextduedate) AS days_overdue,
       h.id AS service_id, h.domain, d.suspendproduct AS suspend_parent
FROM tblhostingaddons a
JOIN tblhosting h ON h.id = a.hostingid AND h.domainstatus = 'Active'
LEFT JOIN tbladdons d ON d.id = a.addonid
WHERE a.status IN ('Active', 'Suspended') AND a.billingcycle NOT IN ('Free Account', 'Free', 'One Time')
  AND a.nextduedate > '1000-01-01' AND DATEDIFF(CURDATE(), a.nextduedate) > 7
  AND (h.nextduedate >= CURDATE() OR h.billingcycle IN ('Free Account', 'One Time'))
ORDER BY a.nextduedate, a.id;
