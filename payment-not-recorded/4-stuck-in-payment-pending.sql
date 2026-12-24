-- Invoices in Payment Pending for more than 10 days. A bank debit normally clears or fails sooner.
-- Read only. Run on a copy of the database.
SELECT i.id AS invoice_id, i.userid AS client_id, i.duedate, i.total, i.paymentmethod, i.updated_at AS last_change,
       DATEDIFF(CURDATE(), i.updated_at) AS days_waiting
FROM tblinvoices i
WHERE i.status = 'Payment Pending' AND i.updated_at < CURDATE() - INTERVAL 10 DAY
ORDER BY i.updated_at, i.id;
