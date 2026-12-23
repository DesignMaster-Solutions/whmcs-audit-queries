-- Commissions still standing on an invoice whose money went back: refunded, charged back, cancelled or open again.
-- WHMCS reverses the commission on a full refund made in WHMCS. A chargeback or a refund made at the gateway can leave it.
-- commission adds what was credited and what is still pending, minus any reversal, in the affiliate's currency.
-- Read only. Run on a copy of the database.
SELECT c.invoice_id, i.status AS invoice_status, i.total, p.received, p.given_back,
       aa.affiliateid AS affiliate_id, c.affaccid AS referral_id, aa.relid AS service_id, c.commission
FROM (
  SELECT affaccid, invoice_id, SUM(amount) AS commission FROM (
    SELECT affaccid, invoice_id, amount FROM tblaffiliateshistory
    UNION ALL
    SELECT affaccid, invoice_id, amount FROM tblaffiliatespending
  ) x
  GROUP BY affaccid, invoice_id
  HAVING SUM(amount) > 0
) c
JOIN tblinvoices i ON i.id = c.invoice_id
LEFT JOIN tblaffiliatesaccounts aa ON aa.id = c.affaccid
LEFT JOIN (
  SELECT invoiceid, SUM(amountin) AS received, SUM(amountout) AS given_back
  FROM tblaccounts WHERE gateway NOT IN ('', 'credit') GROUP BY invoiceid
) p ON p.invoiceid = i.id
WHERE i.status <> 'Paid' OR (p.given_back > 0 AND p.received - p.given_back <= 0.01)
ORDER BY c.commission DESC, c.invoice_id, c.affaccid;
