-- Active, recurring and priced, but the next due date is empty: the cron bills by that date, so the item is never invoiced.
-- Usually left by an import, a manual edit or the API. It never shows as overdue either.
-- Read only. Run on a copy of the database.
SELECT 'service' AS kind, id, userid, domain AS item, amount
FROM tblhosting
WHERE domainstatus = 'Active' AND amount > 0
  AND billingcycle NOT IN ('Free Account', 'One Time')
  AND (nextduedate IS NULL OR nextduedate < '1000-01-01')
UNION ALL
SELECT 'addon', a.id, a.userid, COALESCE(NULLIF(a.name, ''), ad.name), a.recurring
FROM tblhostingaddons a LEFT JOIN tbladdons ad ON ad.id = a.addonid
WHERE a.status = 'Active' AND a.recurring > 0
  AND a.billingcycle NOT IN ('Free', 'Free Account', 'One Time', 'onetime')
  AND (a.nextduedate IS NULL OR a.nextduedate < '1000-01-01')
UNION ALL
SELECT 'domain', id, userid, domain, recurringamount
FROM tbldomains
WHERE status = 'Active' AND donotrenew = 0 AND recurringamount > 0
  AND (nextduedate IS NULL OR nextduedate < '1000-01-01')
ORDER BY kind, id;
