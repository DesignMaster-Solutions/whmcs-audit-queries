-- Services, add-ons and domains that still renew and are set to a payment gateway that is not active any more, next due first.
-- Free items, one time items and domains set to Do Not Renew are left out.
-- Read only. Run on a copy of the database.
SELECT x.kind, x.item_id, x.userid AS client_id, x.name, x.status, x.nextduedate, x.amount, x.paymentmethod AS gateway
FROM (
  SELECT 'service' AS kind, id AS item_id, userid, domain AS name, domainstatus AS status, nextduedate, amount, paymentmethod
  FROM tblhosting WHERE domainstatus IN ('Active', 'Suspended') AND billingcycle NOT IN ('Free Account', 'One Time')
  UNION ALL
  SELECT 'addon', h.id, h.userid, COALESCE(NULLIF(h.name, ''), d.name), h.status, h.nextduedate, h.recurring, h.paymentmethod
  FROM tblhostingaddons h LEFT JOIN tbladdons d ON d.id = h.addonid
  WHERE h.status IN ('Active', 'Suspended') AND h.billingcycle NOT IN ('Free', 'Free Account', 'One Time')
  UNION ALL
  SELECT 'domain', id, userid, domain, status, nextduedate, recurringamount, paymentmethod
  FROM tbldomains WHERE status = 'Active' AND donotrenew = 0
) x
WHERE x.amount > 0
  AND NOT EXISTS (SELECT 1 FROM tblpaymentgateways g WHERE g.gateway = x.paymentmethod AND g.setting = 'name')
ORDER BY x.nextduedate, x.kind, x.item_id;
