-- Affiliates whose balance is not commissions minus withdrawals, or is below zero. unexplained above 0 = more to withdraw than was earned.
-- A balance typed by hand on the affiliate's page leaves no history row, so it shows here. The current Affiliate Bonus Deposit is not listed.
-- Read only. Run on a copy of the database.
SELECT q.affiliate_id, q.client_id, q.balance, q.earned, q.withdrawals, q.balance - (q.earned - q.withdrawals) AS unexplained
FROM (
  SELECT a.id AS affiliate_id, a.clientid AS client_id, a.balance, COALESCE(h.earned, 0) AS earned, COALESCE(w.withdrawals, 0) AS withdrawals
  FROM tblaffiliates a
  LEFT JOIN (SELECT affiliateid, SUM(amount) AS earned FROM tblaffiliateshistory GROUP BY affiliateid) h ON h.affiliateid = a.id
  LEFT JOIN (SELECT affiliateid, SUM(amount) AS withdrawals FROM tblaffiliateswithdrawals GROUP BY affiliateid) w ON w.affiliateid = a.id
) q
WHERE q.balance < 0
   OR q.balance - (q.earned - q.withdrawals) NOT IN (0,
        COALESCE((SELECT MAX(CAST(value AS DECIMAL(16,2))) FROM tblconfiguration WHERE setting = 'AffiliateBonusDeposit'), 0))
ORDER BY ABS(q.balance - (q.earned - q.withdrawals)) DESC, q.affiliate_id;
