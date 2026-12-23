-- The promo code is no longer on the service (deleted or removed), yet the service still renews at the discounted price.
-- billed_now is exactly what the last discounted invoice charged; full_price is that invoice's line before the discount.
-- Read only. Run on a copy of the database.
SELECT h.id AS service_id, h.userid, p.name AS product, h.billingcycle, h.nextduedate, d.invoice_id AS last_discounted_invoice,
       d.full_price, h.amount AS billed_now, d.full_price - h.amount AS lost_per_renewal
FROM tblhosting h
JOIN tblproducts p ON p.id = h.packageid
JOIN (
  SELECT ii.relid, ii.invoiceid AS invoice_id, SUM(CASE WHEN ii.type = 'Hosting' THEN ii.amount ELSE 0 END) AS full_price, SUM(ii.amount) AS charged
  FROM tblinvoiceitems ii
  JOIN (
    SELECT x.relid, MAX(x.invoiceid) AS invoiceid
    FROM tblinvoiceitems x JOIN tblinvoices i ON i.id = x.invoiceid
    WHERE x.type = 'PromoHosting' AND x.amount < 0 AND i.status <> 'Cancelled'
    GROUP BY x.relid
  ) l ON l.relid = ii.relid AND l.invoiceid = ii.invoiceid
  WHERE ii.type IN ('Hosting', 'PromoHosting')
  GROUP BY ii.relid, ii.invoiceid
) d ON d.relid = h.id
LEFT JOIN tblpromotions pr ON pr.id = h.promoid
WHERE pr.id IS NULL AND h.domainstatus IN ('Active', 'Suspended') AND h.billingcycle NOT IN ('Free Account', 'One Time')
  AND ABS(h.amount - d.charged) < 0.01
ORDER BY lost_per_renewal DESC, h.id;
