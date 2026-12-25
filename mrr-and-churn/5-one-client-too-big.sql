-- Clients who bring 10% or more of the recurring revenue in their currency. Losing one of them is a bad month on its own.
-- Only for currencies with 20 paying clients or more: in a small list somebody always passes 10%.
-- Read only. Run on a copy of the database.
SELECT r.userid, cur.code AS currency, COUNT(*) AS items, ROUND(SUM(r.mrr), 2) AS mrr, ROUND(100 * SUM(r.mrr) / t.mrr, 1) AS pct_of_total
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
JOIN (
  SELECT c2.currency, SUM(r2.mrr) AS mrr, COUNT(DISTINCT r2.userid) AS clients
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
  ) r2
  JOIN tblclients c2 ON c2.id = r2.userid
  WHERE r2.mrr > 0
  GROUP BY c2.currency
) t ON t.currency = c.currency AND t.clients >= 20
WHERE r.mrr > 0
GROUP BY r.userid, cur.code, t.mrr
HAVING SUM(r.mrr) >= 0.1 * t.mrr
ORDER BY pct_of_total DESC, r.userid;
