SELECT 407 AS invoice_id, 11 AS client_id, CURDATE() - INTERVAL 30 DAY AS duedate, '80.00' AS total, 'stripe' AS paymentmethod, 5 AS first_notice_days
UNION ALL SELECT 401, 11, CURDATE() - INTERVAL 7 DAY, '80.00', 'stripe', 5;
