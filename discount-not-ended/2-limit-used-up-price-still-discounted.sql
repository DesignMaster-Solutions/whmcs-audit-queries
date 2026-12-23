-- The code has given every discount it was set to give, WHMCS stopped printing the discount line, and the price stayed low:
-- a later invoice has no discount line and the service still renews at what the last discounted invoice charged.
-- A code that is not recurring counts as good for one invoice.
-- Read only. Run on a copy of the database.
SELECT h.id AS service_id, h.userid, pr.code, CASE WHEN pr.recurring = 1 THEN pr.recurfor ELSE 1 END AS allowed, u.used,
       d.invoice_id AS last_discounted_invoice, d.full_price, h.amount AS billed_now, d.full_price - h.amount AS lost_per_renewal
FROM tblhosting h
JOIN tblpromotions pr ON pr.id = h.promoid
JOIN (
  SELECT x.relid, y.id AS promoid, COUNT(DISTINCT x.invoiceid) AS used, MAX(x.invoiceid) AS last_id
  FROM tblinvoiceitems x JOIN tblinvoices i ON i.id = x.invoiceid
  JOIN tblpromotions y ON LOCATE(CONCAT(' ', y.code, ' - '), x.description) > 0
  WHERE x.type = 'PromoHosting' AND x.amount < 0 AND i.status <> 'Cancelled'
  GROUP BY x.relid, y.id
) u ON u.relid = h.id AND u.promoid = h.promoid
JOIN (
  SELECT relid, invoiceid AS invoice_id, SUM(CASE WHEN type = 'Hosting' THEN amount ELSE 0 END) AS full_price, SUM(amount) AS charged
  FROM tblinvoiceitems WHERE type IN ('Hosting', 'PromoHosting') GROUP BY relid, invoiceid
) d ON d.relid = h.id AND d.invoice_id = u.last_id
WHERE h.domainstatus IN ('Active', 'Suspended') AND h.billingcycle NOT IN ('Free Account', 'One Time')
  AND (pr.recurring = 0 OR pr.recurfor > 0) AND u.used >= CASE WHEN pr.recurring = 1 THEN pr.recurfor ELSE 1 END
  AND ABS(h.amount - d.charged) < 0.01
  AND EXISTS (SELECT 1 FROM tblinvoiceitems n JOIN tblinvoices ni ON ni.id = n.invoiceid
              WHERE n.type = 'Hosting' AND n.relid = h.id AND n.invoiceid > u.last_id AND ni.status <> 'Cancelled')
ORDER BY lost_per_renewal DESC, h.id;
