-- Invoices whose total is not subtotal + tax - credit. The client pays the total, your reports add up the rest.
-- Read only. Run on a copy of the database.
SELECT i.id AS invoice_id, i.status, i.userid AS client_id, i.date, i.subtotal, i.tax, i.tax2, i.credit, i.total,
       i.subtotal + i.tax + i.tax2 - i.credit AS total_should_be
FROM tblinvoices i
WHERE i.status NOT IN ('Draft', 'Cancelled')
  AND i.total <> i.subtotal + i.tax + i.tax2 - i.credit
ORDER BY i.id DESC;
