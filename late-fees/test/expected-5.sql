SELECT 504 AS invoice_id, 5 AS client_id, 'Paid' AS status, CURDATE() - INTERVAL 60 DAY AS duedate, 30 AS days_late, 5 AS add_late_fee_days, '100.00' AS total
UNION ALL SELECT 501, 5, 'Unpaid', CURDATE() - INTERVAL 7 DAY, 7, 5, '100.00';
