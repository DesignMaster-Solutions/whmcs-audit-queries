SELECT 2 AS id, 1 AS userid, 'waiting.example' AS domain, 'VPS Small' AS product, 'on' AS setup_rule, 52 AS order_id, 'Pending' AS order_status, 102 AS invoice_id, TIMESTAMP(CURDATE() - INTERVAL 9 DAY, '10:00:00') AS paid_on
UNION ALL SELECT 1, 1, 'failed.example', 'Shared Basic', 'payment', 51, 'Active', 101, TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '10:00:00')
UNION ALL SELECT 3, 2, 'noorder.example', NULL, NULL, 0, NULL, 103, TIMESTAMP(CURDATE() - INTERVAL 2 DAY, '10:00:00');
