-- Products and add-ons that have no price at all in one of your currencies.
-- A client whose account uses that currency cannot order them, or sees them at 0.00 on the order form.
-- Read only. Run on a copy of the database.
SELECT 'product' AS item_type, p.id, p.name, cur.code AS currency
FROM tblproducts p
CROSS JOIN tblcurrencies cur
LEFT JOIN tblpricing r ON r.type = 'product' AND r.relid = p.id AND r.currency = cur.id
WHERE p.retired = 0 AND p.paytype <> 'free' AND r.id IS NULL
UNION ALL
SELECT 'addon', a.id, a.name, cur.code
FROM tbladdons a
CROSS JOIN tblcurrencies cur
LEFT JOIN tblpricing r ON r.type = 'addon' AND r.relid = a.id AND r.currency = cur.id
WHERE a.retired = 0 AND a.billingcycle NOT IN ('free', 'free account') AND r.id IS NULL
ORDER BY currency, item_type, name;
