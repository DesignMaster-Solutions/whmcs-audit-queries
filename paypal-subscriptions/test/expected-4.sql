SELECT 101 AS invoice_id, 4 AS client_id, CURDATE() - INTERVAL 10 DAY AS duedate, '20.00' AS total, '10.00' AS paid, '10.00' AS still_open, 'I-DDD4, I-DDD5' AS subscriptions
UNION ALL SELECT 114, 4, CURDATE() - INTERVAL 5 DAY, '15.00', '10.00', '5.00', 'I-DDD4';
