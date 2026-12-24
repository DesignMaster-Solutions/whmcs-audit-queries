-- A global setting that is off while products depend on it to bill usage.
-- Read only. Run on a copy of the database.
SELECT c.setting, n.products AS products_that_need_it, n.used_for
FROM tblconfiguration c
JOIN (
  SELECT 'UpdateStatsAuto' AS setting, COUNT(*) AS products, 'Overages Billing' AS used_for
  FROM tblproducts WHERE overagesenabled LIKE '1%'
  UNION ALL
  SELECT s.setting, COUNT(DISTINCT m.rel_type, m.rel_id), 'metric billing'
  FROM (SELECT 'MetricUsageInvoicing' AS setting UNION ALL SELECT 'MetricUsageCollection') s
  JOIN tblusage_items m ON m.is_hidden = 0 AND m.deleted_at IS NULL
  GROUP BY s.setting
) n ON n.setting = c.setting
WHERE n.products > 0 AND c.value IN ('', '0', 'off')
ORDER BY c.setting;
