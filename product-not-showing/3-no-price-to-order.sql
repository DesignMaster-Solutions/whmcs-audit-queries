-- Products in the store with every billing cycle off in the default currency, or no price saved at all.
-- One-time products are read on their one price. Products set to Free need no price and are left out.
-- Read only. Run on a copy of the database.
SELECT p.id, p.name, g.name AS product_group, p.paytype, cur.code AS currency,
  IF(r.relid IS NULL, 'no price saved', 'every cycle is off') AS reason
FROM tblproducts p
JOIN tblproductgroups g ON g.id = p.gid
JOIN tblcurrencies cur ON cur.`default` = 1
LEFT JOIN tblpricing r ON r.type = 'product' AND r.relid = p.id AND r.currency = cur.id
WHERE p.paytype IN ('recurring', 'onetime') AND p.hidden = 0 AND p.retired = 0 AND g.hidden = 0
  AND (r.relid IS NULL OR (r.monthly < 0 AND (p.paytype = 'onetime'
    OR (r.quarterly < 0 AND r.semiannually < 0 AND r.annually < 0 AND r.biennially < 0 AND r.triennially < 0))))
ORDER BY g.name, p.name, p.id;
