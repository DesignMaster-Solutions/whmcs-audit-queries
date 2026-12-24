-- Active services with Override Auto-Suspend ticked and no date, or a date more than 90 days away: they stay online if the client stops paying.
-- do_not_suspend_until empty = never suspended. days_overdue is filled only when the client is late today.
-- Read only. Run on a copy of the database.
SELECT h.id AS service_id, h.userid AS client_id, h.domain, h.amount, h.billingcycle, h.nextduedate,
       CASE WHEN h.overidesuspenduntil > '1000-01-01' THEN h.overidesuspenduntil END AS do_not_suspend_until,
       CASE WHEN h.nextduedate > '1000-01-01' AND h.nextduedate < CURDATE() THEN DATEDIFF(CURDATE(), h.nextduedate) END AS days_overdue
FROM tblhosting h
WHERE h.domainstatus = 'Active' AND h.billingcycle NOT IN ('Free Account', 'One Time')
  AND h.overideautosuspend = 1
  AND (h.overidesuspenduntil < '1000-01-01' OR h.overidesuspenduntil > CURDATE() + INTERVAL 90 DAY)
ORDER BY days_overdue DESC, h.id;
