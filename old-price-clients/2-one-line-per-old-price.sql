-- The rows of query 1, one line per product, cycle, quantity, currency and old price: what Addons > Bulk Pricing Updater asks for.
-- Read only. Run on a copy of the database.
SELECT p.id AS product_id, p.name AS product, h.billingcycle, h.qty, cur.code AS currency,
       h.amount AS billed_at,
       CAST(ELT(FIELD(h.billingcycle, 'Monthly', 'Quarterly', 'Semi-Annually', 'Annually', 'Biennially',
    'Triennially'), r.monthly, r.quarterly, r.semiannually, r.annually, r.biennially, r.triennially) AS DECIMAL(16,2)) * GREATEST(h.qty, 1) AS price_today,
       COUNT(*) AS services
FROM tblhosting h
JOIN tblclients c ON c.id = h.userid
JOIN tblcurrencies cur ON cur.id = c.currency
JOIN tblproducts p ON p.id = h.packageid
JOIN tblpricing r ON r.type = 'product' AND r.relid = h.packageid AND r.currency = c.currency
LEFT JOIN tblclientgroups g ON g.id = c.groupid
LEFT JOIN tblpromotions pr ON pr.id = h.promoid
WHERE h.domainstatus = 'Active' AND (h.promoid = 0 OR pr.recurring = 0) AND COALESCE(g.discountpercent, 0) = 0
  AND h.amount > 0 AND h.amount < CAST(ELT(FIELD(h.billingcycle, 'Monthly', 'Quarterly', 'Semi-Annually', 'Annually', 'Biennially',
    'Triennially'), r.monthly, r.quarterly, r.semiannually, r.annually, r.biennially, r.triennially) AS DECIMAL(16,2)) * GREATEST(h.qty, 1) - 0.01
GROUP BY p.id, p.name, h.billingcycle, h.qty, cur.code, h.amount, price_today
ORDER BY services DESC, product, product_id, billed_at;
