SELECT 'Hosting' AS type, 31 AS id, 8 AS userid, 'lastday.test' AS item, 'USD' AS currency, '19.00' AS mrr, NULL AS asked_to_cancel, CURDATE() - INTERVAL 36 DAY AS unpaid_since
UNION ALL SELECT 'Hosting', 30, 8, 'firstday.test', 'USD', '18.00', NULL, CURDATE() - INTERVAL 35 DAY
UNION ALL SELECT 'Hosting', 5, 3, 'threeyears.test', 'USD', '12.00', NULL, CURDATE() - INTERVAL 90 DAY
UNION ALL SELECT 'Hosting', 3, 2, 'yearly.test', 'USD', '11.00', NULL, CURDATE() - INTERVAL 30 DAY
UNION ALL SELECT 'Hosting', 1, 1, 'quarterly.test', 'USD', '10.00', '2026-03-20', NULL
UNION ALL SELECT 'Hosting', 301, 301, 'gbp1.test', 'GBP', '10.00', NULL, CURDATE() - INTERVAL 40 DAY
UNION ALL SELECT 'Hosting', 401, 301, 'gbp1.test', 'GBP', '10.00', NULL, CURDATE() - INTERVAL 40 DAY
UNION ALL SELECT 'Hosting', 402, 301, 'gbp1.test', 'GBP', '10.00', NULL, CURDATE() - INTERVAL 40 DAY
UNION ALL SELECT 'Hosting', 403, 301, 'gbp1.test', 'GBP', '10.00', NULL, CURDATE() - INTERVAL 40 DAY
UNION ALL SELECT 'Hosting', 404, 301, 'gbp1.test', 'GBP', '10.00', NULL, CURDATE() - INTERVAL 40 DAY
UNION ALL SELECT 'Hosting', 405, 301, 'gbp1.test', 'GBP', '10.00', NULL, CURDATE() - INTERVAL 40 DAY
UNION ALL SELECT 'Domain', 6, 301, 'gbp-two-years.test', 'GBP', '9.00', NULL, CURDATE() - INTERVAL 40 DAY
UNION ALL SELECT 'Addon', 30, 301, 'gbp1.test', 'GBP', '5.00', NULL, CURDATE() - INTERVAL 40 DAY
UNION ALL SELECT 'Addon', 31, 301, 'gbp1.test', 'GBP', '5.00', NULL, CURDATE() - INTERVAL 40 DAY
UNION ALL SELECT 'Addon', 32, 301, 'gbp1.test', 'GBP', '5.00', NULL, CURDATE() - INTERVAL 40 DAY
UNION ALL SELECT 'Addon', 33, 301, 'gbp1.test', 'GBP', '5.00', NULL, CURDATE() - INTERVAL 40 DAY
UNION ALL SELECT 'Addon', 34, 301, 'gbp1.test', 'GBP', '5.00', NULL, CURDATE() - INTERVAL 40 DAY
UNION ALL SELECT 'Addon', 35, 301, 'gbp1.test', 'GBP', '5.00', NULL, CURDATE() - INTERVAL 40 DAY
UNION ALL SELECT 'Domain', 1, 1, 'two-year-domain.test', 'USD', '1.50', NULL, CURDATE() - INTERVAL 31 DAY
UNION ALL SELECT 'Addon', 1, 2, 'yearly.test', 'USD', '1.00', NULL, CURDATE() - INTERVAL 45 DAY
UNION ALL SELECT 'Domain', 7, 301, 'gbp-no-period.test', 'GBP', '1.00', NULL, CURDATE() - INTERVAL 40 DAY;
