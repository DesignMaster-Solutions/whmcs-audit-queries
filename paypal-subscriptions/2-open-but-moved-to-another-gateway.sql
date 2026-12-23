-- Open services, add-ons and domains that hold a PayPal subscription ID but are now paid through another gateway.
-- If the subscription is still active at PayPal, the client pays twice: once by PayPal, once by the new method.
-- last_paypal_payment is per client. Newer than the switch = PayPal is still charging. Empty = no PayPal payment on record.
-- Read only. Run on a copy of the database.
SELECT x.kind, x.item_id, x.userid AS client_id, x.name, x.status, x.amount, x.paymentmethod, x.subscriptionid, p.last_paypal_payment
FROM (
  SELECT 'service' AS kind, id AS item_id, userid, domain AS name, domainstatus AS status, amount, paymentmethod, subscriptionid FROM tblhosting
  UNION ALL
  SELECT 'addon', h.id, h.userid, COALESCE(NULLIF(h.name, ''), d.name), h.status, h.recurring, h.paymentmethod, h.subscriptionid
  FROM tblhostingaddons h LEFT JOIN tbladdons d ON d.id = h.addonid
  UNION ALL
  SELECT 'domain', id, userid, domain, status, recurringamount, paymentmethod, subscriptionid FROM tbldomains
) x
LEFT JOIN (
  SELECT userid, DATE(MAX(date)) AS last_paypal_payment FROM tblaccounts
  WHERE gateway LIKE '%paypal%' AND amountin > 0 GROUP BY userid
) p ON p.userid = x.userid
WHERE (x.subscriptionid LIKE 'I-%' OR x.subscriptionid LIKE 'S-%')
  AND x.paymentmethod NOT LIKE '%paypal%'
  AND x.status NOT IN ('Cancelled', 'Terminated', 'Fraud', 'Completed', 'Expired', 'Transferred Away')
ORDER BY p.last_paypal_payment DESC, x.kind, x.item_id;
