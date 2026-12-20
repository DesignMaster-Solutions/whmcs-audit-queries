SELECT 101 AS id, 1 AS userid, 'Unpaid' AS status, CURDATE() - INTERVAL 30 DAY AS duedate, 10.00 AS total
UNION ALL SELECT 102, 1, 'Payment Pending', CURDATE() - INTERVAL 20 DAY, 12.00;
