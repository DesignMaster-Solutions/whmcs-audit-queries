SELECT 202 AS invoice_id, 4 AS client_id, CURDATE() - INTERVAL 40 DAY AS duedate, '80.00' AS total, 'sepa' AS paymentmethod, CAST(CURDATE() - INTERVAL 30 DAY AS DATETIME) AS last_change, 30 AS days_waiting
UNION ALL SELECT 201, 4, CURDATE() - INTERVAL 40 DAY, '80.00', 'sepa', CAST(CURDATE() - INTERVAL 11 DAY AS DATETIME), 11;
