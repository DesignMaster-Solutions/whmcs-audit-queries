-- Invoices marked Paid with something to pay and no money, credit note or billing note booked on them.
-- total already has applied credit taken out, so an invoice the client's credit paid in full is not listed.
-- A 0.00 transaction moved nothing (some gateways log "payment slip issued" that way) and does not count as a payment.
-- Read only. Run on a copy of the database.
SELECT i.id AS invoice_id, i.userid AS client_id, i.date AS invoice_date,
       CASE WHEN i.datepaid > '1971-01-01' THEN i.datepaid END AS marked_paid_on, i.paymentmethod, i.total
FROM tblinvoices i
WHERE i.status = 'Paid' AND i.total > 0
  AND NOT EXISTS (SELECT 1 FROM tblaccounts a WHERE a.invoiceid = i.id AND a.amountin > 0)
ORDER BY i.id DESC;
