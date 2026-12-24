-- Products in the store with Stock Control on and nothing left: clients see them and cannot order.
-- Read only. Run on a copy of the database.
SELECT p.id, p.name, g.name AS product_group, p.qty,
  (SELECT MAX(h.regdate) FROM tblhosting h WHERE h.packageid = p.id) AS last_order
FROM tblproducts p
JOIN tblproductgroups g ON g.id = p.gid
WHERE p.stockcontrol = 1 AND p.qty <= 0 AND p.hidden = 0 AND p.retired = 0 AND g.hidden = 0
ORDER BY last_order DESC, p.id;
