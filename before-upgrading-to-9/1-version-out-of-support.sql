-- The installed version, when WHMCS stopped supporting it or stops within 90 days. A negative days_left means it already ended.
-- Dates are the End-of-Life dates on docs.whmcs.com, read on December 25, 2026. WHMCS calls the ones still ahead "anticipated".
-- support_ends is empty for WHMCS 7 and older: ended years ago.
-- Read only. Run on a copy of the database.
SELECT v.version AS installed_version, e.support_ends, DATEDIFF(e.support_ends, CURDATE()) AS days_left
FROM (
  SELECT value AS version, SUBSTRING_INDEX(value, '.', 1) * 1000 + SUBSTRING_INDEX(SUBSTRING_INDEX(value, '.', 2), '.', -1) AS branch
  FROM tblconfiguration WHERE setting = 'Version'
) v
LEFT JOIN (
  SELECT 8000 AS branch, '2021-09-30' AS support_ends
  UNION ALL SELECT 8001, '2021-12-31'
  UNION ALL SELECT 8002, '2022-06-30'
  UNION ALL SELECT 8003, '2022-10-31'
  UNION ALL SELECT 8004, '2023-01-31'
  UNION ALL SELECT 8005, '2023-05-31'
  UNION ALL SELECT 8006, '2023-10-31'
  UNION ALL SELECT 8007, '2024-02-29'
  UNION ALL SELECT 8008, '2024-08-31'
  UNION ALL SELECT 8009, '2025-01-31'
  UNION ALL SELECT 8010, '2025-04-30'
  UNION ALL SELECT 8011, '2025-09-30'
  UNION ALL SELECT 8012, '2026-01-31'
  UNION ALL SELECT 8013, '2027-01-31'
  UNION ALL SELECT 9000, '2026-12-31'
  UNION ALL SELECT 9001, '2027-04-30'
  UNION ALL SELECT 9002, '2028-03-19'
) e ON e.branch = v.branch
WHERE v.branch < 8000 OR DATEDIFF(e.support_ends, CURDATE()) <= 90
ORDER BY v.branch, v.version;
