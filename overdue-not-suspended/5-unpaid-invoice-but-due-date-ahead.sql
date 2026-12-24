-- Active services with a renewal invoice more than 7 days late, while the service's next due date is today or later.
-- WHMCS suspends by the next due date, so it sees nothing overdue here.
-- Read only. Run on a copy of the database.
SELECT h.id AS service_id, h.userid AS client_id, h.domain, h.nextduedate AS service_next_due,
       COUNT(DISTINCT i.id) AS late_invoices, MIN(i.id) AS first_invoice_id, MIN(i.duedate) AS oldest_due_date
FROM tblhosting h
JOIN tblinvoiceitems it ON it.type = 'Hosting' AND it.relid = h.id
JOIN tblinvoices i ON i.id = it.invoiceid AND i.status = 'Unpaid'
WHERE h.domainstatus = 'Active' AND h.nextduedate >= CURDATE()
  AND i.duedate > '1000-01-01' AND i.duedate < CURDATE() - INTERVAL 7 DAY
GROUP BY h.id, h.userid, h.domain, h.nextduedate
ORDER BY oldest_due_date, h.id;
