-- Products clients have now whose every upgrade or downgrade option was retired or deleted: nothing left to move up to.
-- Read only. Run on a copy of the database.
SELECT p.id, p.name, COUNT(DISTINCT u.upgrade_product_id) AS options_listed,
  GROUP_CONCAT(DISTINCT COALESCE(t.name, CONCAT('deleted #', u.upgrade_product_id)) ORDER BY u.upgrade_product_id SEPARATOR ', ') AS dead_options,
  (SELECT COUNT(*) FROM tblhosting h WHERE h.packageid = p.id AND h.domainstatus = 'Active') AS active_services
FROM tblproducts p
JOIN tblproduct_upgrade_products u ON u.product_id = p.id AND u.upgrade_product_id <> p.id
LEFT JOIN tblproducts t ON t.id = u.upgrade_product_id
GROUP BY p.id, p.name
HAVING SUM(t.id IS NOT NULL AND t.retired = 0) = 0 AND active_services > 0
ORDER BY active_services DESC, p.id;
