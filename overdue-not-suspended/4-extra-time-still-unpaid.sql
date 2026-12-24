-- Services past Suspend Days that are online only because someone gave the client extra time, up to 90 days from today.
-- do_not_suspend_until is the day the extra time ends.
-- Read only. Run on a copy of the database.
SELECT h.id AS service_id, h.userid AS client_id, h.domain, h.nextduedate,
       DATEDIFF(CURDATE(), h.nextduedate) AS days_overdue, h.overidesuspenduntil AS do_not_suspend_until
FROM tblhosting h
WHERE h.domainstatus = 'Active' AND h.billingcycle NOT IN ('Free Account', 'One Time')
  AND h.overideautosuspend = 1 AND h.overidesuspenduntil >= CURDATE() AND h.overidesuspenduntil <= CURDATE() + INTERVAL 90 DAY
  AND h.nextduedate > '1000-01-01'
  AND DATEDIFF(CURDATE(), h.nextduedate) > (SELECT CAST(COALESCE(MAX(value), '0') AS SIGNED) FROM tblconfiguration WHERE setting = 'AutoSuspensionDays')
ORDER BY h.overidesuspenduntil, h.id;
