SELECT 101 AS invoice_id, 1 AS client_id, 'Unpaid' AS status, CURDATE() - INTERVAL 6 DAY AS duedate, '50.00' AS total, 'Acme' AS gateway, 'Success' AS result, CAST(CURDATE() - INTERVAL 6 DAY AS DATETIME) AS logged_on, 21 AS log_id
UNION ALL SELECT 101, 1, 'Unpaid', CURDATE() - INTERVAL 6 DAY, '50.00', 'Other', 'Approved', CAST(CURDATE() - INTERVAL 6 DAY AS DATETIME), 22
UNION ALL SELECT 102, 1, 'Payment Pending', CURDATE() - INTERVAL 5 DAY, '50.00', 'PayPal Basic', 'Completed', CAST(CURDATE() - INTERVAL 6 DAY AS DATETIME), 23
UNION ALL SELECT 103, 2, 'Collections', CURDATE() - INTERVAL 4 DAY, '50.00', 'Acme', 'Paid', CAST(CURDATE() - INTERVAL 20 DAY AS DATETIME), 24
UNION ALL SELECT 104, 2, 'Unpaid', CURDATE() - INTERVAL 4 DAY, '50.00', 'Acme', 'Successful', CAST(CURDATE() - INTERVAL 6 DAY AS DATETIME), 25;
