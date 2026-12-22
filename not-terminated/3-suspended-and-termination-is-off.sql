-- Services suspended and more than 60 days overdue while Enable Termination is off: nothing will ever remove them.
-- Change the 60 to the number of days you are willing to keep an unpaid account.
-- Read only. Run on a copy of the database.
SELECT h.id AS service_id, h.userid AS client_id, h.domain, h.server AS server_id, h.nextduedate,
       DATEDIFF(CURDATE(), h.nextduedate) AS days_overdue, h.suspendreason
FROM tblhosting h
WHERE h.domainstatus = 'Suspended' AND h.billingcycle NOT IN ('Free Account', 'One Time')
  AND h.nextduedate > '1000-01-01' AND DATEDIFF(CURDATE(), h.nextduedate) > 60
  AND NOT EXISTS (SELECT 1 FROM tblconfiguration c WHERE c.setting = 'AutoTermination' AND c.value = 'on')
ORDER BY h.nextduedate, h.id;
