SELECT 310 AS invoice_id, 5 AS client_id, 'Unpaid' AS status, CURDATE() - INTERVAL 35 DAY AS duedate, '100.00' AS total, '99.98' AS received, '0.00' AS billed_later, '0.02' AS still_open
UNION ALL SELECT 301, 5, 'Unpaid', CURDATE() - INTERVAL 35 DAY, '100.00', '97.00', '0.00', '3.00'
UNION ALL SELECT 303, 5, 'Collections', CURDATE() - INTERVAL 35 DAY, '100.00', '100.00', '5.00', '5.00'
UNION ALL SELECT 302, 5, 'Payment Pending', CURDATE() - INTERVAL 35 DAY, '100.00', '60.00', '0.00', '40.00';
