-- Visible product groups where every product is hidden or retired, or that have no product, and no bundle either.
-- Read only. Run on a copy of the database.
SELECT g.id, g.name, COUNT(p.id) AS products, COALESCE(SUM(p.retired = 1), 0) AS retired,
  COALESCE(SUM(p.hidden = 1 AND p.retired = 0), 0) AS hidden
FROM tblproductgroups g
LEFT JOIN tblproducts p ON p.gid = g.id
WHERE g.hidden = 0
  AND NOT EXISTS (SELECT 1 FROM tblbundles b WHERE b.gid = g.id AND b.showgroup = 1)
GROUP BY g.id, g.name
HAVING COALESCE(SUM(p.hidden = 0 AND p.retired = 0), 0) = 0
ORDER BY g.name, g.id;
