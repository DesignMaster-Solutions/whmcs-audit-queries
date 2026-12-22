SELECT 2 AS id, 1 AS userid, 'lost.example' AS domain, 'Expired' AS status, 'enom' AS registrar, CURDATE() - INTERVAL 400 DAY AS expirydate, 1 AS renewals_paid, 102 AS first_invoice, TIMESTAMP(CURDATE() - INTERVAL 400 DAY, '10:00:00') AS paid_on
UNION ALL SELECT 4, 2, 'twice.example', 'Redemption', 'enom', CURDATE() - INTERVAL 36 DAY, 2, 103, TIMESTAMP(CURDATE() - INTERVAL 40 DAY, '10:00:00')
UNION ALL SELECT 3, 1, 'noregistrar.example', 'Grace', '', CURDATE() - INTERVAL 10 DAY, 1, 103, TIMESTAMP(CURDATE() - INTERVAL 12 DAY, '10:00:00')
UNION ALL SELECT 1, 1, 'stuck.example', 'Active', 'enom', CURDATE() + INTERVAL 5 DAY, 1, 101, TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '10:00:00')
UNION ALL SELECT 14, 4, 'early.example', 'Active', 'enom', CURDATE() + INTERVAL 250 DAY, 1, 103, TIMESTAMP(CURDATE() - INTERVAL 12 DAY, '10:00:00');
