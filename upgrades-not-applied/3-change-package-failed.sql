-- Services and add-ons whose last Change Package was refused by the server: WHMCS shows one plan, the account may still have the limits of another.
-- Read only. Run on a copy of the database.
SELECT x.kind, x.item_id, x.userid AS client_id, x.name, x.status, x.product, f.failures, l.date AS last_failure,
       SUBSTRING(l.description, LOCATE(' - Error: ', l.description) + 10) AS last_error
FROM (
  SELECT CASE WHEN description LIKE '%Service ID: %' THEN 'service' ELSE 'addon' END AS kind,
         CAST(SUBSTRING_INDEX(SUBSTRING(description, LOCATE(' ID: ', description) + 5), ' ', 1) AS UNSIGNED) AS item_id,
         SUM(description LIKE 'Module Change Package Failed%') AS failures,
         MAX(CASE WHEN description LIKE 'Module Change Package Failed%' THEN id END) AS last_failed_log,
         MAX(id) AS last_log
  FROM tblactivitylog
  WHERE description LIKE 'Module Change Package Failed - Service ID: %' OR description LIKE 'Module Change Package Failed - Addon ID: %'
     OR description LIKE 'Module Change Package Successful - Service ID: %' OR description LIKE 'Module Change Package Successful - Addon ID: %'
  GROUP BY kind, item_id
) f
JOIN (
  SELECT 'service' AS kind, h.id AS item_id, h.userid, h.domain AS name, h.domainstatus AS status, p.name AS product
  FROM tblhosting h LEFT JOIN tblproducts p ON p.id = h.packageid
  UNION ALL
  SELECT 'addon', a.id, a.userid, COALESCE(NULLIF(a.name, ''), d.name), a.status, d.name
  FROM tblhostingaddons a LEFT JOIN tbladdons d ON d.id = a.addonid
) x ON x.kind = f.kind AND x.item_id = f.item_id
JOIN tblactivitylog l ON l.id = f.last_failed_log
WHERE f.last_log = f.last_failed_log
  AND x.status IN ('Active', 'Suspended')
ORDER BY l.date DESC, x.kind, x.item_id;
