-- Open invoices with no line items at all: usually left behind by a failed or interrupted invoice run.
-- Read only. Run on a copy of the database.
SELECT i.id, i.userid, i.date, i.duedate, i.total, i.status
FROM tblinvoices i
WHERE i.status IN ('Unpaid', 'Payment Pending', 'Overdue')
  AND NOT EXISTS (SELECT 1 FROM tblinvoiceitems ii WHERE ii.invoiceid = i.id)
ORDER BY i.date DESC;
