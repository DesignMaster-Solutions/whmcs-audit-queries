SET @m = CAST(DATE_FORMAT(CURDATE(), '%Y-%m-01') AS DATE);
SELECT 'Hosting' AS type, 36 AS id, 7 AS userid, 'paidahead.test' AS item, 'Cancelled' AS status, @m - INTERVAL 30 MONTH AS regdate, @m + INTERVAL 4 MONTH AS nextduedate, NULL AS last_paid, '14.00' AS mrr
UNION ALL SELECT 'Hosting', 23, 7, 'nodate.test', 'Cancelled', @m - INTERVAL 30 MONTH, @m - INTERVAL 3 MONTH + INTERVAL 14 DAY, '2025-03-04', '8.00'
UNION ALL SELECT 'Hosting', 24, 7, 'nulldate.test', 'Terminated', @m - INTERVAL 30 MONTH, @m - INTERVAL 5 MONTH, NULL, '2.00'
UNION ALL SELECT 'Addon', 7, 7, 'oldest.test', 'Cancelled', '2020-01-15', @m - INTERVAL 8 MONTH, '2025-03-04', '2.00'
UNION ALL SELECT 'Addon', 8, 7, 'oldest.test', 'Terminated', '2020-01-15', @m - INTERVAL 9 MONTH, NULL, '7.00'
UNION ALL SELECT 'Addon', 9, 7, 'oldest.test', 'Cancelled', '2020-01-15', '0000-00-00', NULL, '8.00'
UNION ALL SELECT 'Addon', 14, 7, 'oldest.test', 'Cancelled', '2020-01-15', '0000-00-00', NULL, '2.00'
UNION ALL SELECT 'Addon', 15, 7, 'oldest.test', 'Cancelled', '2020-01-15', '0000-00-00', NULL, '3.00'
UNION ALL SELECT 'Addon', 16, 7, 'oldest.test', 'Cancelled', '2020-01-15', '0000-00-00', NULL, '4.00'
UNION ALL SELECT 'Addon', 17, 7, 'oldest.test', 'Cancelled', '2020-01-15', '0000-00-00', NULL, '5.00'
UNION ALL SELECT 'Hosting', 28, 7, 'nothing.test', 'Cancelled', @m - INTERVAL 30 MONTH, '0000-00-00', NULL, '11.00'
UNION ALL SELECT 'Hosting', 40, 7, 'closed0.test', 'Cancelled', @m - INTERVAL 30 MONTH, '0000-00-00', NULL, '1.00'
UNION ALL SELECT 'Hosting', 41, 7, 'closed1.test', 'Cancelled', @m - INTERVAL 30 MONTH, '0000-00-00', NULL, '2.00'
UNION ALL SELECT 'Hosting', 42, 7, 'closed2.test', 'Cancelled', @m - INTERVAL 30 MONTH, '0000-00-00', NULL, '3.00'
UNION ALL SELECT 'Hosting', 43, 7, 'closed3.test', 'Cancelled', @m - INTERVAL 30 MONTH, '0000-00-00', NULL, '4.00';
