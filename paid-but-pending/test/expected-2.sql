SELECT 12 AS id, 3 AS userid, 'Extra IP' AS addon, NULL AS setup_rule, 6 AS service_id, 'Active' AS service_status, 103 AS invoice_id, TIMESTAMP(CURDATE() - INTERVAL 6 DAY, '10:00:00') AS paid_on
UNION ALL SELECT 11, 3, 'SSL Certificate', 'payment', 6, 'Active', 111, TIMESTAMP(CURDATE() - INTERVAL 4 DAY, '10:00:00');
