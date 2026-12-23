-- Not an error: the code's last discount is already on an invoice, so the next one should come at the full price. Warn the client first.
-- Read only. Run on a copy of the database.
SELECT h.id AS service_id, h.userid, h.nextduedate, pr.code, pr.recurfor AS allowed, u.used, d.charged AS paid_until_now, d.full_price AS next_price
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
WHERE h.domainstatus = 'Active' AND h.billingcycle NOT IN ('Free Account', 'One Time')
  AND pr.recurring = 1 AND pr.recurfor > 0 AND u.used >= pr.recurfor
  AND NOT EXISTS (SELECT 1 FROM tblinvoiceitems n JOIN tblinvoices ni ON ni.id = n.invoiceid
                  WHERE n.type = 'Hosting' AND n.relid = h.id AND n.invoiceid > u.last_id AND ni.status <> 'Cancelled')
ORDER BY h.nextduedate, h.id;
