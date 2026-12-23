-- Closed services, add-ons and domains that still hold a subscription ID. WHMCS clears the ID when it cancels the subscription,
-- so an ID left behind means WHMCS did not cancel it and the client may still be charged. Look the ID up at the gateway.
-- Values with a dot (a hostname typed in the wrong field) are skipped: no gateway uses them as an ID.
-- open_items_on_it above 0: the same subscription also pays for something still open. Do not cancel it before you read the README.
-- Read only. Run on a copy of the database.
SELECT x.kind, x.item_id, x.userid AS client_id, x.name, x.status, x.amount, x.paymentmethod, x.subscriptionid,
       COALESCE(o.open_items, 0) AS open_items_on_it, p.last_paypal_payment
FROM (
  SELECT 'service' AS kind, id AS item_id, userid, domain AS name, domainstatus AS status, amount, paymentmethod, subscriptionid FROM tblhosting
  UNION ALL
  SELECT 'addon', h.id, h.userid, COALESCE(NULLIF(h.name, ''), d.name), h.status, h.recurring, h.paymentmethod, h.subscriptionid
  FROM tblhostingaddons h LEFT JOIN tbladdons d ON d.id = h.addonid
  UNION ALL
  SELECT 'domain', id, userid, domain, status, recurringamount, paymentmethod, subscriptionid FROM tbldomains
) x
LEFT JOIN (
  SELECT subscriptionid, COUNT(*) AS open_items FROM (
    SELECT subscriptionid, domainstatus AS status FROM tblhosting
    UNION ALL SELECT subscriptionid, status FROM tblhostingaddons
    UNION ALL SELECT subscriptionid, status FROM tbldomains
  ) s
  WHERE status NOT IN ('Cancelled', 'Terminated', 'Fraud', 'Completed', 'Expired', 'Transferred Away')
  GROUP BY subscriptionid
) o ON o.subscriptionid = x.subscriptionid
LEFT JOIN (
  SELECT userid, DATE(MAX(date)) AS last_paypal_payment FROM tblaccounts
  WHERE gateway LIKE '%paypal%' AND amountin > 0 GROUP BY userid
) p ON p.userid = x.userid
WHERE x.subscriptionid <> '' AND x.subscriptionid NOT LIKE '%.%' AND x.status IN ('Cancelled', 'Terminated', 'Fraud', 'Completed', 'Expired', 'Transferred Away')
ORDER BY p.last_paypal_payment DESC, x.kind, x.item_id;
