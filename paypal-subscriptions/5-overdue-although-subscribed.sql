-- Services on PayPal with a subscription ID and an invoice more than 3 days overdue with no payment on it.
-- WHMCS and the client both expect PayPal to pay, so nobody acts until the service is suspended.
-- Read only. Run on a copy of the database.
SELECT i.id AS invoice_id, h.id AS service_id, h.userid AS client_id, h.domain, h.domainstatus, i.duedate,
       DATEDIFF(CURDATE(), i.duedate) AS days_overdue, i.total, h.subscriptionid, p.last_paypal_payment
FROM tblhosting h
JOIN tblinvoiceitems ii ON ii.type = 'Hosting' AND ii.relid = h.id
JOIN tblinvoices i ON i.id = ii.invoiceid
LEFT JOIN (
  SELECT userid, DATE(MAX(date)) AS last_paypal_payment FROM tblaccounts
  WHERE gateway LIKE '%paypal%' AND amountin > 0 GROUP BY userid
) p ON p.userid = h.userid
WHERE h.subscriptionid <> '' AND h.paymentmethod LIKE '%paypal%'
  AND h.domainstatus IN ('Active', 'Suspended')
  AND i.status = 'Unpaid' AND i.duedate < CURDATE() - INTERVAL 3 DAY
  AND NOT EXISTS (SELECT 1 FROM tblaccounts a WHERE a.invoiceid = i.id AND a.amountin > 0)
ORDER BY i.duedate, i.id, h.id;
