-- Options that cost money in one currency and have no price above zero in another one that the same product is sold in.
-- Read only. Run on a copy of the database.
SELECT o.id AS option_id, o.optionname AS option_name, v.optionname AS choice, cur.code AS currency,
       IF(MAX(r.id) IS NULL, 'no price row', 'no price above 0.00') AS problem, COUNT(DISTINCT p.id) AS products_selling_it
FROM tblproductconfigoptions o
JOIN tblproductconfigoptionssub v ON v.configid = o.id
JOIN tblproductconfiglinks l ON l.gid = o.gid
JOIN tblproducts p ON p.id = l.pid AND p.paytype <> 'free' AND p.retired = 0
JOIN tblpricing b ON b.type = 'product' AND b.relid = p.id
  AND GREATEST(b.monthly, b.quarterly, b.semiannually, b.annually, b.biennially, b.triennially) > 0
JOIN tblcurrencies cur ON cur.id = b.currency
LEFT JOIN tblpricing r ON r.type = 'configoptions' AND r.relid = v.id AND r.currency = cur.id
WHERE o.hidden = 0 AND v.hidden = 0
  AND (r.id IS NULL OR GREATEST(r.monthly, r.quarterly, r.semiannually, r.annually, r.biennially, r.triennially) <= 0)
  AND EXISTS (SELECT 1 FROM tblpricing e WHERE e.type = 'configoptions' AND e.relid = v.id
    AND GREATEST(e.monthly, e.quarterly, e.semiannually, e.annually, e.biennially, e.triennially) > 0)
GROUP BY o.id, o.optionname, v.id, v.optionname, cur.id, cur.code
ORDER BY products_selling_it DESC, v.id, cur.id;
