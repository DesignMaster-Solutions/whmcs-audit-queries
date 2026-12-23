-- Two choices of the same option whose order changes with the billing cycle: 10 GB is cheaper than 20 GB monthly and dearer quarterly.
-- One of the four prices is usually a typo or was left behind in a price change.
-- Read only. Run on a copy of the database.
SELECT o.id AS option_id, o.optionname AS option_name, cur.code AS currency, a.optionname AS choice, b.optionname AS other_choice,
       ELT(n.n, 'Monthly', 'Quarterly', 'Semi-Annually', 'Annually', 'Biennially', 'Triennially') AS cycle, CAST(ELT(n.n, ra.monthly, ra.quarterly, ra.semiannually, ra.annually, ra.biennially, ra.triennially) AS DECIMAL(16,2)) AS choice_price, CAST(ELT(n.n, rb.monthly, rb.quarterly, rb.semiannually, rb.annually, rb.biennially, rb.triennially) AS DECIMAL(16,2)) AS other_price,
       ELT(m.n, 'Monthly', 'Quarterly', 'Semi-Annually', 'Annually', 'Biennially', 'Triennially') AS other_cycle, CAST(ELT(m.n, ra.monthly, ra.quarterly, ra.semiannually, ra.annually, ra.biennially, ra.triennially) AS DECIMAL(16,2)) AS choice_price_there, CAST(ELT(m.n, rb.monthly, rb.quarterly, rb.semiannually, rb.annually, rb.biennially, rb.triennially) AS DECIMAL(16,2)) AS other_price_there
FROM tblproductconfigoptions o
JOIN tblproductconfigoptionssub a ON a.configid = o.id
JOIN tblproductconfigoptionssub b ON b.configid = o.id AND b.id <> a.id
JOIN tblpricing ra ON ra.type = 'configoptions' AND ra.relid = a.id
JOIN tblpricing rb ON rb.type = 'configoptions' AND rb.relid = b.id AND rb.currency = ra.currency
JOIN tblcurrencies cur ON cur.id = ra.currency
JOIN (SELECT 1 AS n UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6) n
JOIN (SELECT 1 AS n UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6) m ON m.n > n.n
WHERE o.optiontype IN (1, 2) AND o.hidden = 0 AND a.hidden = 0 AND b.hidden = 0
  AND CAST(ELT(n.n, ra.monthly, ra.quarterly, ra.semiannually, ra.annually, ra.biennially, ra.triennially) AS DECIMAL(16,2)) > 0 AND CAST(ELT(m.n, rb.monthly, rb.quarterly, rb.semiannually, rb.annually, rb.biennially, rb.triennially) AS DECIMAL(16,2)) > 0
  AND CAST(ELT(n.n, ra.monthly, ra.quarterly, ra.semiannually, ra.annually, ra.biennially, ra.triennially) AS DECIMAL(16,2)) < CAST(ELT(n.n, rb.monthly, rb.quarterly, rb.semiannually, rb.annually, rb.biennially, rb.triennially) AS DECIMAL(16,2))
  AND CAST(ELT(m.n, ra.monthly, ra.quarterly, ra.semiannually, ra.annually, ra.biennially, ra.triennially) AS DECIMAL(16,2)) > CAST(ELT(m.n, rb.monthly, rb.quarterly, rb.semiannually, rb.annually, rb.biennially, rb.triennially) AS DECIMAL(16,2))
ORDER BY o.id, a.id, b.id, ra.currency, n.n, m.n;
