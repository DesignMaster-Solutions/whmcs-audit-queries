-- Live services with a paid configurable option selected that renew at the plain product price: the option is given away.
-- Services on a promo code and clients in a discounted group are left out.
-- Read only. Run on a copy of the database.
SELECT h.id AS service_id, h.userid, p.name AS product, h.billingcycle, h.nextduedate, cur.code AS currency, h.amount AS billed_now,
       SUM(CAST(ELT(FIELD(h.billingcycle, 'Monthly', 'Quarterly', 'Semi-Annually', 'Annually', 'Biennially', 'Triennially'), r.monthly, r.quarterly, r.semiannually, r.annually, r.biennially, r.triennially) AS DECIMAL(16,2)) * IF(o.optiontype IN (3, 4), x.qty, 1)) AS options_price,
       GROUP_CONCAT(CONCAT(o.optionname, ': ', IF(o.optiontype = 4, CONCAT(x.qty, ' x '), ''), v.optionname) ORDER BY o.id SEPARATOR '; ') AS options_not_billed
FROM tblhosting h
JOIN tblclients c ON c.id = h.userid
JOIN tblcurrencies cur ON cur.id = c.currency
JOIN tblproducts p ON p.id = h.packageid
JOIN tblpricing base ON base.type = 'product' AND base.relid = h.packageid AND base.currency = c.currency
JOIN tblhostingconfigoptions x ON x.relid = h.id
JOIN tblproductconfigoptions o ON o.id = x.configid
JOIN tblproductconfigoptionssub v ON v.id = x.optionid AND v.configid = o.id
JOIN tblproductconfiglinks l ON l.gid = o.gid AND l.pid = h.packageid
JOIN tblpricing r ON r.type = 'configoptions' AND r.relid = v.id AND r.currency = c.currency
LEFT JOIN tblclientgroups g ON g.id = c.groupid
WHERE h.domainstatus IN ('Active', 'Suspended') AND h.promoid = 0 AND COALESCE(g.discountpercent, 0) = 0
  AND CAST(ELT(FIELD(h.billingcycle, 'Monthly', 'Quarterly', 'Semi-Annually', 'Annually', 'Biennially', 'Triennially'), r.monthly, r.quarterly, r.semiannually, r.annually, r.biennially, r.triennially) AS DECIMAL(16,2)) > 0 AND (o.optiontype IN (1, 2) OR x.qty > 0)
  AND ABS(h.amount - CAST(ELT(FIELD(h.billingcycle, 'Monthly', 'Quarterly', 'Semi-Annually', 'Annually', 'Biennially', 'Triennially'), base.monthly, base.quarterly, base.semiannually, base.annually, base.biennially, base.triennially) AS DECIMAL(16,2)) * GREATEST(h.qty, 1)) < 0.01
GROUP BY h.id, h.userid, p.name, h.billingcycle, h.nextduedate, cur.code, h.amount
ORDER BY h.nextduedate, h.id;
