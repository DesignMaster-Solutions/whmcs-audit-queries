-- Open invoices a PayPal payment covered only in part, for a service with a subscription.
-- A subscription has a fixed amount: after a price increase, a new tax or a new add-on it goes on paying the old one.
-- Read only. Run on a copy of the database.
SELECT i.id AS invoice_id, i.userid AS client_id, i.duedate, i.total, p.paid, i.total - p.paid AS still_open, s.subscriptions
FROM tblinvoices i
JOIN (
  SELECT ii.invoiceid, GROUP_CONCAT(DISTINCT h.subscriptionid ORDER BY h.subscriptionid SEPARATOR ', ') AS subscriptions
  FROM tblinvoiceitems ii
  JOIN tblhosting h ON h.id = ii.relid
  WHERE ii.type = 'Hosting' AND h.subscriptionid <> ''
  GROUP BY ii.invoiceid
) s ON s.invoiceid = i.id
JOIN (
  SELECT invoiceid, SUM(amountin - amountout) AS paid FROM tblaccounts
  WHERE gateway <> ''
  GROUP BY invoiceid
  HAVING SUM(gateway LIKE '%paypal%' AND amountin > 0) > 0
) p ON p.invoiceid = i.id
WHERE i.status = 'Unpaid' AND p.paid > 0 AND p.paid < i.total
ORDER BY i.duedate, i.id;
