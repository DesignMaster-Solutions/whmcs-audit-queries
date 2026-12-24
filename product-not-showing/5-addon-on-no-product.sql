-- Add-ons set to Show on Order that no product offers: nothing under Applicable Products, or only products that were
-- retired or deleted since.
-- Read only. Run on a copy of the database.
SELECT a.id, a.name, a.billingcycle,
  IF(TRIM(BOTH ',' FROM COALESCE(a.packages, '')) = '', 'no product selected', 'only retired or deleted products') AS reason,
  (SELECT COUNT(*) FROM tblhostingaddons ha WHERE ha.addonid = a.id AND ha.status = 'Active') AS active_now
FROM tbladdons a
WHERE a.showorder <> 0 AND a.hidden = 0 AND a.retired = 0
  AND NOT EXISTS (SELECT 1 FROM tblproducts p WHERE p.retired = 0 AND FIND_IN_SET(p.id, a.packages))
ORDER BY active_now DESC, a.name, a.id;
