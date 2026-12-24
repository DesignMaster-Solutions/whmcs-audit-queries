-- Payments booked on the client with no invoice, while an invoice of that client for the same amount is still open.
-- Read only. Run on a copy of the database.
SELECT a.id AS transaction_id, a.userid AS client_id, DATE(a.date) AS paid_on, a.gateway, a.transid, a.amountin AS amount,
       i.id AS open_invoice_id, i.duedate
FROM tblaccounts a
JOIN tblinvoices i ON i.userid = a.userid AND i.status IN ('Unpaid', 'Payment Pending', 'Collections')
 AND ABS(i.total - a.amountin) < 0.01 AND a.date >= i.date
WHERE a.invoiceid = 0 AND a.amountin > 0 AND a.gateway NOT IN ('', 'credit')
ORDER BY a.date DESC, a.id DESC, i.id;
