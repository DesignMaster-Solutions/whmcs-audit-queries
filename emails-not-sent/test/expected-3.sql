SELECT 309 AS invoice_id, 10 AS client_id, CURDATE() - INTERVAL 1 DAY AS invoice_date, '2099-01-09' AS duedate, '50.00' AS total, 'paypal' AS paymentmethod, 1 AS other_emails_since
UNION ALL SELECT 301, 10, '2025-03-01', '2099-01-10', '50.00', 'paypal', 6
UNION ALL SELECT 302, 10, '2025-03-01', '2099-01-10', '50.00', 'paypal', 6
UNION ALL SELECT 306, 10, '2025-03-10', '2099-01-10', '50.00', 'paypal', 1
UNION ALL SELECT 312, 10, '2025-03-01', '2099-01-10', '50.00', 'paypal', 6
UNION ALL SELECT 313, 10, '2025-01-01', '2099-01-11', '50.00', 'paypal', 6;
