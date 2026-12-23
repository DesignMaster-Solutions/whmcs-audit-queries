-- The same referral earned more than one commission on the same invoice. One way to get there: Manual Payout clicked
-- while the automatic commission was still pending. still_pending above 0 = you can delete it before it clears.
-- Read only. Run on a copy of the database.
SELECT x.invoice_id, aa.affiliateid AS affiliate_id, x.affaccid AS referral_id, aa.relid AS service_id,
       SUM(x.amount > 0) AS commissions, SUM(x.amount) AS total, SUM(x.pending) AS still_pending
FROM (
  SELECT affaccid, invoice_id, amount, 0 AS pending FROM tblaffiliateshistory
  UNION ALL
  SELECT affaccid, invoice_id, amount, amount FROM tblaffiliatespending
) x
LEFT JOIN tblaffiliatesaccounts aa ON aa.id = x.affaccid
WHERE x.invoice_id > 0
GROUP BY x.invoice_id, x.affaccid, aa.affiliateid, aa.relid
HAVING SUM(x.amount) > MAX(x.amount)
ORDER BY total DESC, x.invoice_id, x.affaccid;
