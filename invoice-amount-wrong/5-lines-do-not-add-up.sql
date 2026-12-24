-- Invoices whose lines do not add up to the subtotal, with tax added on top or already inside the price. One cent per line is allowed for rounding.
-- lines = 0 means the invoice has an amount and nothing on it.
-- Read only. Run on a copy of the database.
SELECT i.id AS invoice_id, i.status, i.userid AS client_id, i.date, COUNT(it.id) AS `lines`, COALESCE(SUM(it.amount), 0) AS lines_total,
       i.subtotal, i.tax + i.tax2 AS tax, i.credit, i.total
FROM tblinvoices i
LEFT JOIN tblinvoiceitems it ON it.invoiceid = i.id
WHERE i.status NOT IN ('Draft', 'Cancelled')
GROUP BY i.id, i.status, i.userid, i.date, i.subtotal, i.tax, i.tax2, i.credit, i.total
HAVING ABS(COALESCE(SUM(it.amount), 0) - i.subtotal) > 0.01 * COUNT(it.id)
   AND ABS(COALESCE(SUM(it.amount), 0) - i.subtotal - i.tax - i.tax2) > 0.01 * COUNT(it.id)
ORDER BY i.id DESC;
