SET @m = CAST(DATE_FORMAT(CURDATE(), '%Y-%m-01') AS DATE);
SET @c = @m - INTERVAL 1 DAY;
SELECT 'last payment in another month' AS problem, 31 AS invoice_id, 1 AS client_id, 'Refunded' AS status, @m - INTERVAL 5 MONTH AS invoice_date, @m - INTERVAL 5 MONTH + INTERVAL 1 DAY AS date_paid, @m - INTERVAL 6 MONTH + INTERVAL 1 DAY AS last_payment, '15.00' AS total
UNION ALL SELECT 'last payment in another month', 34, 1, 'Paid', @m - INTERVAL 8 MONTH, @m - INTERVAL 8 MONTH + INTERVAL 1 DAY, @m - INTERVAL 9 MONTH, '14.00'
UNION ALL SELECT 'last payment in another month', 35, 2, 'Paid', @c - INTERVAL 19 DAY, DATE(@c), DATE(@m), '19.00'
UNION ALL SELECT 'no date cancelled', 20, 1, 'Cancelled', @c - INTERVAL 18 DAY, NULL, NULL, '23.00'
UNION ALL SELECT 'no date paid', 21, 1, 'Paid', @m - INTERVAL 12 MONTH, NULL, NULL, '24.00';
