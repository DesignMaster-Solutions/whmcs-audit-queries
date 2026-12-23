-- Options that cost money on some billing cycles and 0.00 on another one that you sell: whoever picks that cycle gets the option for free.
-- live_services counts the services that already have that option on that cycle.
-- Read only. Run on a copy of the database.
SELECT o.id AS option_id, o.optionname AS option_name, v.optionname AS choice, cur.code AS currency, ELT(n.n, 'Monthly', 'Quarterly', 'Semi-Annually', 'Annually', 'Biennially', 'Triennially') AS free_cycle,
       GREATEST(r.monthly, r.quarterly, r.semiannually, r.annually, r.biennially, r.triennially) AS highest_price,
       COUNT(DISTINCT p.id) AS products_selling_it,
       (SELECT COUNT(DISTINCT h.id) FROM tblhostingconfigoptions x JOIN tblhosting h ON h.id = x.relid JOIN tblclients c ON c.id = h.userid
         WHERE x.optionid = v.id AND (o.optiontype IN (1, 2) OR x.qty > 0) AND c.currency = r.currency
           AND h.domainstatus IN ('Active', 'Suspended') AND FIELD(h.billingcycle, 'Monthly', 'Quarterly', 'Semi-Annually', 'Annually', 'Biennially', 'Triennially') = n.n) AS live_services
FROM tblproductconfigoptions o
JOIN tblproductconfigoptionssub v ON v.configid = o.id
JOIN tblpricing r ON r.type = 'configoptions' AND r.relid = v.id
JOIN tblcurrencies cur ON cur.id = r.currency
JOIN (SELECT 1 AS n UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6) n
JOIN tblproductconfiglinks l ON l.gid = o.gid
JOIN tblproducts p ON p.id = l.pid AND p.paytype = 'recurring' AND p.retired = 0
JOIN tblpricing b ON b.type = 'product' AND b.relid = p.id AND b.currency = r.currency
WHERE o.hidden = 0 AND v.hidden = 0
  AND CAST(ELT(n.n, r.monthly, r.quarterly, r.semiannually, r.annually, r.biennially, r.triennially) AS DECIMAL(16,2)) = 0 AND CAST(ELT(n.n, b.monthly, b.quarterly, b.semiannually, b.annually, b.biennially, b.triennially) AS DECIMAL(16,2)) > 0
  AND GREATEST(r.monthly, r.quarterly, r.semiannually, r.annually, r.biennially, r.triennially) > 0
GROUP BY o.id, o.optionname, o.optiontype, v.id, v.optionname, cur.code, r.currency, n.n, r.monthly, r.quarterly, r.semiannually, r.annually, r.biennially, r.triennially
ORDER BY live_services DESC, products_selling_it DESC, v.id, r.currency, n.n;
