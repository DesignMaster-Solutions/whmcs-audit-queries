-- Open mass payment invoices whose line for an original no longer matches what the original owes:
-- a late fee, a part payment or credit reached the original after the mass payment invoice was made, or was never included in it.
-- Read only. Run on a copy of the database.
SELECT mass_invoice, client_id, invoice_id, mass_says, owes_now, owes_now - mass_says AS difference
FROM (
  SELECT m.id AS mass_invoice, m.userid AS client_id, o.id AS invoice_id, x.amount AS mass_says,
         o.total - COALESCE((SELECT SUM(a.amountin - a.amountout) FROM tblaccounts a WHERE a.invoiceid = o.id), 0) AS owes_now
  FROM tblinvoices m
  JOIN tblinvoiceitems x ON x.invoiceid = m.id AND x.type = 'Invoice'
  JOIN tblinvoices o ON o.id = x.relid
  WHERE m.status IN ('Unpaid', 'Payment Pending', 'Overdue', 'Collections')
    AND o.status IN ('Unpaid', 'Payment Pending', 'Overdue', 'Collections')
) AS b
WHERE ABS(owes_now - mass_says) > 0.01
ORDER BY mass_invoice, invoice_id;
