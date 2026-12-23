-- Clients who still pay through PayPal Basic (paypal) or PayPal Checkout (paypalcheckout), the two modules PayPal stops supporting from 2027.
-- items = services, add-ons and domains that renew on it. subscriptions = how many of them hold a PayPal subscription ID.
-- Read only. Run on a copy of the database.
SELECT x.userid AS client_id, x.paymentmethod AS gateway, SUM(x.kind = 'item') AS items, SUM(x.kind = 'invoice') AS open_invoices,
       SUM(COALESCE(x.subscriptionid, '') <> '') AS subscriptions, MIN(x.due) AS first_due
FROM (
  SELECT 'item' AS kind, userid, paymentmethod, subscriptionid, nextduedate AS due
  FROM tblhosting WHERE domainstatus IN ('Active', 'Suspended') AND billingcycle NOT IN ('Free Account', 'One Time') AND amount > 0
  UNION ALL
  SELECT 'item', userid, paymentmethod, subscriptionid, nextduedate
  FROM tblhostingaddons WHERE status IN ('Active', 'Suspended') AND billingcycle NOT IN ('Free', 'Free Account', 'One Time') AND recurring > 0
  UNION ALL
  SELECT 'item', userid, paymentmethod, subscriptionid, nextduedate
  FROM tbldomains WHERE status = 'Active' AND donotrenew = 0 AND recurringamount > 0
  UNION ALL
  SELECT 'invoice', userid, paymentmethod, '', duedate FROM tblinvoices WHERE status = 'Unpaid' AND total > 0
) x
WHERE x.paymentmethod IN ('paypal', 'paypalcheckout')
GROUP BY x.userid, x.paymentmethod
ORDER BY first_due, x.userid, x.paymentmethod;
