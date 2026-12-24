-- Invoices whose tax is not their own rate applied to their own taxed lines, with tax added on top or already inside the price.
-- One cent per line is allowed for rounding. Invoices with a second tax are left out.
-- Read only. Run on a copy of the database.
SELECT x.invoice_id, x.status, x.client_id, x.date, x.taxrate, x.taxed_lines, x.tax,
       ROUND(x.taxed_lines * x.taxrate / 100, 2) AS tax_if_added, ROUND(x.taxed_lines * x.taxrate / (100 + x.taxrate), 2) AS tax_if_included
FROM (
  SELECT i.id AS invoice_id, i.status, i.userid AS client_id, i.date, i.taxrate, i.tax, COUNT(it.id) AS n,
         COALESCE(SUM(CASE WHEN it.taxed = 1 THEN it.amount END), 0) AS taxed_lines
  FROM tblinvoices i
  LEFT JOIN tblinvoiceitems it ON it.invoiceid = i.id
  WHERE i.status NOT IN ('Draft', 'Cancelled') AND i.taxrate2 = 0 AND i.tax2 = 0
  GROUP BY i.id, i.status, i.userid, i.date, i.taxrate, i.tax
) x
WHERE ABS(x.tax - x.taxed_lines * x.taxrate / 100) > 0.01 * x.n
  AND ABS(x.tax - x.taxed_lines * x.taxrate / (100 + x.taxrate)) > 0.01 * x.n
ORDER BY x.invoice_id DESC;
