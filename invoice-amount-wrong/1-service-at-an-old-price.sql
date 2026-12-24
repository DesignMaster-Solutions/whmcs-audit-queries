-- Open renewal invoices whose price is not the recurring amount the service has now. WHMCS does not change an invoice that already exists.
-- invoiced = the service line plus its promo discount line. difference above 0 = the client is about to pay less than today's amount.
-- Read only. Run on a copy of the database.
SELECT i.id AS invoice_id, i.status, h.id AS service_id, h.userid AS client_id, h.domain, h.billingcycle, it.duedate AS period_starts,
       SUM(it.amount) AS invoiced, h.amount AS recurring_now, h.amount - SUM(it.amount) AS difference
FROM tblinvoices i
JOIN tblinvoiceitems it ON it.invoiceid = i.id AND it.type IN ('Hosting', 'PromoHosting')
JOIN tblhosting h ON h.id = it.relid AND h.nextduedate = it.duedate
WHERE i.status IN ('Draft', 'Unpaid', 'Payment Pending', 'Collections')
  AND h.domainstatus IN ('Active', 'Suspended') AND h.billingcycle NOT IN ('Free Account', 'One Time')
  AND it.duedate > h.regdate -- the first invoice has its own price: setup fee, prorated days, one-time discount
GROUP BY i.id, i.status, h.id, h.userid, h.domain, h.billingcycle, it.duedate, h.amount
HAVING SUM(it.amount) <> h.amount
ORDER BY ABS(h.amount - SUM(it.amount)) DESC, i.id, h.id;
