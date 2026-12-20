-- Next due date more than five years out, such as 2062 typed for 2026: the client uses the service for free until someone notices.
-- Domains are left out on purpose: they can be registered for up to ten years.
-- Read only. Run on a copy of the database.
SELECT 'service' AS kind, id, userid, domain AS item, nextduedate, amount
FROM tblhosting
WHERE domainstatus = 'Active' AND amount > 0
  AND billingcycle NOT IN ('Free Account', 'One Time')
  AND nextduedate > CURDATE() + INTERVAL 5 YEAR
UNION ALL
SELECT 'addon', a.id, a.userid, COALESCE(NULLIF(a.name, ''), ad.name), a.nextduedate, a.recurring
FROM tblhostingaddons a LEFT JOIN tbladdons ad ON ad.id = a.addonid
WHERE a.status = 'Active' AND a.recurring > 0
  AND a.billingcycle NOT IN ('Free', 'Free Account', 'One Time', 'onetime')
  AND a.nextduedate > CURDATE() + INTERVAL 5 YEAR
ORDER BY kind, id;
