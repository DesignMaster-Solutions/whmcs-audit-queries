-- Open invoices with a tax rate that no tax rule has any more. After a rate change, WHMCS keeps the old rate on invoices that already exist.
-- Read only. Run on a copy of the database.
SELECT i.id AS invoice_id, i.status, i.userid AS client_id, i.date, i.duedate, i.taxrate, i.taxrate2, i.tax + i.tax2 AS tax_on_invoice,
       (SELECT GROUP_CONCAT(DISTINCT t.taxrate ORDER BY t.taxrate SEPARATOR ', ') FROM tbltax t) AS rates_in_your_rules
FROM tblinvoices i
WHERE i.status IN ('Draft', 'Unpaid', 'Payment Pending', 'Collections')
  AND ((i.taxrate > 0 AND NOT EXISTS (SELECT 1 FROM tbltax t WHERE t.level = 1 AND t.taxrate = i.taxrate))
    OR (i.taxrate2 > 0 AND NOT EXISTS (SELECT 1 FROM tbltax t WHERE t.level = 2 AND t.taxrate = i.taxrate2)))
ORDER BY i.duedate, i.id;
