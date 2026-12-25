-- Monthly recurring revenue today, per currency: Active services, add-ons and domains, each price divided by the months it covers.
-- A yearly 120.00 counts as 10.00. One-time, free and suspended items are left out, and so are domains set not to renew.
-- Read only. Run on a copy of the database.
SELECT cur.code AS currency, r.type, COUNT(*) AS items, COUNT(DISTINCT r.userid) AS clients,
       ROUND(SUM(r.mrr), 2) AS mrr, ROUND(SUM(r.mrr) * 12, 2) AS per_year
FROM (
  SELECT 'Hosting' AS type, h.id, h.userid, h.domain AS item, h.amount / CAST(ELT(FIELD(h.billingcycle, 'Monthly', 'Quarterly', 'Semi-Annually', 'Annually', 'Biennially', 'Triennially'), 1, 3, 6, 12, 24, 36) AS UNSIGNED) AS mrr
  FROM tblhosting h
  WHERE h.domainstatus = 'Active'
  UNION ALL
  SELECT 'Addon', a.id, h.userid, h.domain, a.recurring / CAST(ELT(FIELD(a.billingcycle, 'Monthly', 'Quarterly', 'Semi-Annually', 'Annually', 'Biennially', 'Triennially'), 1, 3, 6, 12, 24, 36) AS UNSIGNED)
  FROM tblhostingaddons a
  JOIN tblhosting h ON h.id = a.hostingid
  WHERE a.status = 'Active'
  UNION ALL
  SELECT 'Domain', d.id, d.userid, d.domain, d.recurringamount / (12 * GREATEST(d.registrationperiod, 1))
  FROM tbldomains d
  WHERE d.status = 'Active' AND d.donotrenew = 0
) r
JOIN tblclients c ON c.id = r.userid
JOIN tblcurrencies cur ON cur.id = c.currency
WHERE r.mrr > 0
GROUP BY cur.code, r.type
ORDER BY cur.code, SUM(r.mrr) DESC;
