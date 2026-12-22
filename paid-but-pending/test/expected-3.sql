SELECT 3 AS id, 4 AS userid, 'slow.example' AS domain, 'Transfer' AS type, 'Pending Transfer' AS status, 'enom' AS registrar, 123 AS invoice_id, TIMESTAMP(CURDATE() - INTERVAL 10 DAY, '10:00:00') AS paid_on
UNION ALL SELECT 2, 4, 'unconfirmed.example', 'Register', 'Pending Registration', 'enom', 111, TIMESTAMP(CURDATE() - INTERVAL 4 DAY, '10:00:00')
UNION ALL SELECT 1, 4, 'neversent.example', 'Register', 'Pending', 'enom', 121, TIMESTAMP(CURDATE() - INTERVAL 3 DAY, '10:00:00')
UNION ALL SELECT 5, 4, 'notsent.example', 'Transfer', 'Pending', '', 103, TIMESTAMP(CURDATE() - INTERVAL 2 DAY, '10:00:00');
