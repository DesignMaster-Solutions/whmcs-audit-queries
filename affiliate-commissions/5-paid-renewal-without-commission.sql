-- Active referred services whose latest paid invoice brought the affiliate nothing: no commission credited or pending for it,
-- and none entered without an invoice since it was paid.
-- Left out: products set to No Commission, one time payouts already made, amounts a promo code brought to zero, the affiliate's own services.
-- Read only. Run on a copy of the database.
SELECT aa.affiliateid AS affiliate_id, aa.id AS referral_id, h.id AS service_id, h.userid AS client_id, h.domain,
       i.id AS invoice_id, DATE(i.datepaid) AS paid_on, l.billed
FROM tblaffiliatesaccounts aa
JOIN tblaffiliates a ON a.id = aa.affiliateid
JOIN tblhosting h ON h.id = aa.relid AND h.domainstatus = 'Active' AND h.userid <> a.clientid
JOIN tblproducts p ON p.id = h.packageid AND p.affiliatepaytype IN ('', 'percentage', 'fixed')
JOIN (
  SELECT ii.relid, ii.invoiceid, SUM(ii.amount) AS billed
  FROM tblinvoiceitems ii
  WHERE ii.type IN ('Hosting', 'PromoHosting')
  GROUP BY ii.relid, ii.invoiceid
) l ON l.relid = h.id AND l.billed > 0
JOIN tblinvoices i ON i.id = l.invoiceid
LEFT JOIN (
  SELECT affaccid, MAX(invoice_id) AS last_invoice, MAX(CASE WHEN invoice_id = 0 THEN day END) AS last_without_invoice FROM (
    SELECT affaccid, date AS day, invoice_id FROM tblaffiliateshistory
    UNION ALL
    SELECT affaccid, clearingdate, invoice_id FROM tblaffiliatespending
  ) x GROUP BY affaccid
) c ON c.affaccid = aa.id
WHERE i.id = (
    SELECT MAX(n2.id) FROM tblinvoiceitems i2 JOIN tblinvoices n2 ON n2.id = i2.invoiceid
    WHERE i2.type = 'Hosting' AND i2.relid = h.id AND n2.status = 'Paid')
  AND (c.affaccid IS NULL OR (c.last_invoice < i.id AND (c.last_without_invoice IS NULL OR c.last_without_invoice < DATE(i.datepaid)) AND a.onetime = 0 AND p.affiliateonetime = 0))
ORDER BY i.datepaid DESC, aa.id;
