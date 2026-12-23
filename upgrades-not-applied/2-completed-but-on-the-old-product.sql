-- The latest product upgrade or downgrade of the service is marked Completed, and the service is still on (or back on) the product it left.
-- Read only. Run on a copy of the database.
SELECT u.id AS upgrade_id, h.id AS service_id, h.userid AS client_id, h.domain, h.domainstatus AS status, u.date AS ordered_on, u.amount, u.paid,
       u.orderid AS order_id, p.name AS current_product, n.name AS ordered_product, h.amount AS recurring_amount
FROM (
  SELECT MAX(id) AS id FROM tblupgrades WHERE type = 'package' AND status = 'Completed' GROUP BY relid
) last
JOIN tblupgrades u ON u.id = last.id
JOIN tblhosting h ON h.id = u.relid
LEFT JOIN tblproducts p ON p.id = h.packageid
LEFT JOIN tblproducts n ON n.id = CAST(SUBSTRING_INDEX(u.newvalue, ',', 1) AS UNSIGNED)
WHERE h.domainstatus IN ('Active', 'Suspended')
  AND h.packageid = CAST(u.originalvalue AS UNSIGNED)
  AND h.packageid <> CAST(SUBSTRING_INDEX(u.newvalue, ',', 1) AS UNSIGNED)
ORDER BY u.date DESC, u.id DESC;
