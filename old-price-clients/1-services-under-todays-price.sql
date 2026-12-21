-- Active services whose recurring amount is under today's price for the same product, billing cycle, quantity and client currency.
-- Services on a recurring promo code and clients in a discounted group are left out.
-- Read only. Run on a copy of the database.
SELECT h.id AS service_id, h.userid, p.name AS product, h.billingcycle, h.qty, cur.code AS currency,
       h.amount AS billed_at, CAST(ELT(FIELD(h.billingcycle, 'Monthly', 'Quarterly', 'Semi-Annually', 'Annually', 'Biennially',
    'Triennially'), r.monthly, r.quarterly, r.semiannually, r.annually, r.biennially, r.triennially) AS DECIMAL(16,2)) * GREATEST(h.qty, 1) AS price_today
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
ORDER BY p.name, h.billingcycle, h.amount, h.id;
