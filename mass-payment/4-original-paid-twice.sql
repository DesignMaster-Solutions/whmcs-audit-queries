-- Invoices paid both directly and through a mass payment, or through two of them, for more than they were worth.
-- worth = items plus tax plus the late fees WHMCS 9 books as debit notes, before any credit is taken off.
-- A mass payment invoice with a refund on it is left out: that is usually the fix. Read only. Run on a copy of the database.
SELECT o.id AS invoice_id, o.userid AS client_id, o.subtotal + o.tax + o.tax2 + COALESCE(d.late_fees, 0) AS worth,
       COALESCE(d.direct, 0) AS paid_directly, p.by_mass AS paid_by_mass,
       COALESCE(d.direct, 0) + p.by_mass - (o.subtotal + o.tax + o.tax2 + COALESCE(d.late_fees, 0)) AS extra, p.mass_invoices
FROM (
  SELECT x.relid, SUM(x.amount) AS by_mass, GROUP_CONCAT(DISTINCT m.id ORDER BY m.id SEPARATOR ', ') AS mass_invoices
  FROM tblinvoices m
  JOIN tblinvoiceitems x ON x.invoiceid = m.id AND x.type = 'Invoice'
  WHERE m.status = 'Paid'
    AND NOT EXISTS (SELECT 1 FROM tblaccounts r WHERE r.invoiceid = m.id AND r.gateway <> '' AND r.amountout > 0)
  GROUP BY x.relid
) AS p
JOIN tblinvoices o ON o.id = p.relid
LEFT JOIN (
  SELECT invoiceid,
         SUM(CASE WHEN description LIKE 'Applied % Note%' THEN 0 ELSE amountin - amountout END) AS direct,
         SUM(CASE WHEN description LIKE 'Applied Debit Note%' AND description NOT LIKE '%Overpayment%' THEN amountout ELSE 0 END) AS late_fees
  FROM tblaccounts
  GROUP BY invoiceid
) AS d ON d.invoiceid = o.id
WHERE COALESCE(d.direct, 0) + p.by_mass - (o.subtotal + o.tax + o.tax2 + COALESCE(d.late_fees, 0)) > 0.01
ORDER BY extra DESC, o.id;
