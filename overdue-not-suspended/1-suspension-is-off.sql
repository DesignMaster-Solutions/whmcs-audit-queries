-- Services more than 7 days overdue and still Active while Enable Suspension is off: WHMCS will never suspend them.
-- Read only. Run on a copy of the database.
SELECT h.id AS service_id, h.userid AS client_id, h.domain, h.amount, h.billingcycle, h.nextduedate,
       DATEDIFF(CURDATE(), h.nextduedate) AS days_overdue
FROM tblhosting h
WHERE h.domainstatus = 'Active' AND h.billingcycle NOT IN ('Free Account', 'One Time')
  AND h.nextduedate > '1000-01-01' AND DATEDIFF(CURDATE(), h.nextduedate) > 7
  AND NOT EXISTS (SELECT 1 FROM tblconfiguration c WHERE c.setting = 'AutoSuspension' AND c.value = 'on')
ORDER BY h.nextduedate, h.id;
