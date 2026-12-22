-- Paid add-ons still Active while the service they belong to is Cancelled, Terminated or Fraud.
-- The service is gone but the add-on keeps its own due date and price, so the client can be billed for it.
-- Read only. Run on a copy of the database.
SELECT a.id, a.userid, a.hostingid, h.domain, h.domainstatus AS service_status,
       COALESCE(NULLIF(a.name, ''), ad.name) AS addon, a.nextduedate, a.billingcycle, a.recurring
FROM tblhostingaddons a
JOIN tblhosting h ON h.id = a.hostingid
LEFT JOIN tbladdons ad ON ad.id = a.addonid
WHERE a.status = 'Active' AND h.domainstatus IN ('Cancelled', 'Terminated', 'Fraud')
  AND a.recurring > 0 AND a.billingcycle NOT IN ('Free Account', 'Free', 'One Time')
ORDER BY a.id;
