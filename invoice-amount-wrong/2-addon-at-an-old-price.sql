-- Open renewal invoices whose add-on line is not the recurring amount the add-on has now.
-- difference above 0 = the client is about to pay less than today's amount.
-- Read only. Run on a copy of the database.
SELECT i.id AS invoice_id, i.status, a.id AS addon_id, a.hostingid AS service_id, a.userid AS client_id, COALESCE(NULLIF(a.name, ''), d.name) AS addon,
       a.billingcycle, it.duedate AS period_starts, it.amount AS invoiced, a.recurring AS recurring_now, a.recurring - it.amount AS difference
FROM tblinvoices i
JOIN tblinvoiceitems it ON it.invoiceid = i.id AND it.type = 'Addon'
JOIN tblhostingaddons a ON a.id = it.relid AND a.nextduedate = it.duedate
LEFT JOIN tbladdons d ON d.id = a.addonid
WHERE i.status IN ('Draft', 'Unpaid', 'Payment Pending', 'Collections')
  AND a.status IN ('Active', 'Suspended') AND a.billingcycle NOT IN ('Free Account', 'Free', 'One Time')
  AND it.duedate > a.regdate -- the first invoice has its own price: setup fee, prorated days
  AND it.amount <> a.recurring
ORDER BY ABS(a.recurring - it.amount) DESC, i.id, a.id;
