-- The first 16 are always listed. 9.1 and 9.2 enter 90 days before their end. 10.0 has no date here and is never listed.
SELECT installed_version, support_ends, DATEDIFF(support_ends, CURDATE()) AS days_left FROM (
  SELECT 1 AS n, '7.10.3' AS installed_version, NULL AS support_ends
  UNION ALL SELECT 2, '8.0.6', '2021-09-30'
  UNION ALL SELECT 3, '8.1.3', '2021-12-31'
  UNION ALL SELECT 4, '8.2.1', '2022-06-30'
  UNION ALL SELECT 5, '8.3.2', '2022-10-31'
  UNION ALL SELECT 6, '8.4.1', '2023-01-31'
  UNION ALL SELECT 7, '8.5.2', '2023-05-31'
  UNION ALL SELECT 8, '8.6.1-release.1', '2023-10-31'
  UNION ALL SELECT 9, '8.7.3-release.1', '2024-02-29'
  UNION ALL SELECT 10, '8.8.0-release.1', '2024-08-31'
  UNION ALL SELECT 11, '8.9.0-release.1', '2025-01-31'
  UNION ALL SELECT 12, '8.10.1-release.1', '2025-04-30'
  UNION ALL SELECT 13, '8.11.2-release.1', '2025-09-30'
  UNION ALL SELECT 14, '8.12.1-release.1', '2026-01-31'
  UNION ALL SELECT 15, '8.13.4-release.1', '2027-01-31'
  UNION ALL SELECT 16, '9.0.11-release.1', '2026-12-31'
  UNION ALL SELECT 17, '9.1.3-release.1', '2027-04-30'
  UNION ALL SELECT 18, '9.2.0-beta.1', '2028-03-19'
) x
WHERE n <= 16 OR (n = 17 AND CURDATE() >= '2027-01-30') OR (n = 18 AND CURDATE() >= '2027-12-20')
ORDER BY n;
