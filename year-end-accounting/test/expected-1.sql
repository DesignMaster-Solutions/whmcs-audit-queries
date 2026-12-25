SET @m = CAST(DATE_FORMAT(CURDATE(), '%Y-%m-01') AS DATE);
SET @c = @m - INTERVAL 1 DAY;
SET @y = @c + INTERVAL 1 YEAR;
SELECT 3 AS client_id, 23 AS invoice_id, @m - INTERVAL 2 MONTH AS invoice_date, NULL AS duedate, 'no due date' AS days_late, '70.00' AS owed, 'still open' AS since_then, '141.00' AS client_owes, 'EUR' AS currency, '141.00' AS currency_total
UNION ALL SELECT 3, 24, @c - INTERVAL 7 DAY, '0000-00-00', 'no due date', '71.00', 'still open', '141.00', 'EUR', '141.00'
UNION ALL SELECT 2, 38, @m - INTERVAL 14 MONTH, @m - INTERVAL 14 MONTH + INTERVAL 10 DAY, 'over 90', '1000.00', 'still open', '1202.00', 'USD', '1517.00'
UNION ALL SELECT 2, 30, @m - INTERVAL 4 MONTH, @m - INTERVAL 4 MONTH + INTERVAL 10 DAY, 'over 90', '90.00', 'still open', '1202.00', 'USD', '1517.00'
UNION ALL SELECT 2, 10, @m - INTERVAL 4 MONTH, @c - INTERVAL 91 DAY, 'over 90', '11.00', 'still open', '1202.00', 'USD', '1517.00'
UNION ALL SELECT 2, 9, @m - INTERVAL 4 MONTH, @c - INTERVAL 90 DAY, '61-90', '9.00', 'still open', '1202.00', 'USD', '1517.00'
UNION ALL SELECT 2, 8, @m - INTERVAL 3 MONTH, @c - INTERVAL 61 DAY, '61-90', '8.00', 'still open', '1202.00', 'USD', '1517.00'
UNION ALL SELECT 2, 7, @m - INTERVAL 3 MONTH, @c - INTERVAL 60 DAY, '31-60', '7.00', 'still open', '1202.00', 'USD', '1517.00'
UNION ALL SELECT 2, 6, @m - INTERVAL 2 MONTH, @c - INTERVAL 30 DAY, '1-30', '6.00', 'still open', '1202.00', 'USD', '1517.00'
UNION ALL SELECT 2, 25, @c - INTERVAL 11 DAY, @c - INTERVAL 6 DAY, '1-30', '-2.00', 'still open', '1202.00', 'USD', '1517.00'
UNION ALL SELECT 2, 33, @c - INTERVAL 13 DAY, @c - INTERVAL 3 DAY, '1-30', '18.00', 'still open', '1202.00', 'USD', '1517.00'
UNION ALL SELECT 2, 5, @c - INTERVAL 21 DAY, @c - INTERVAL 1 DAY, '1-30', '45.00', CONCAT('cancelled ', @c + INTERVAL 2 DAY), '1202.00', 'USD', '1517.00'
UNION ALL SELECT 2, 4, DATE(@c), DATE(@c), 'not due', '10.00', 'still open', '1202.00', 'USD', '1517.00'
UNION ALL SELECT 1, 3, @m - INTERVAL 2 MONTH, @c - INTERVAL 31 DAY, '31-60', '50.00', CONCAT('paid ', @c + INTERVAL 3 DAY), '315.00', 'USD', '1517.00'
UNION ALL SELECT 1, 1, @c - INTERVAL 20 DAY, @c - INTERVAL 10 DAY, '1-30', '100.00', 'still open', '315.00', 'USD', '1517.00'
UNION ALL SELECT 1, 14, @c - INTERVAL 16 DAY, @c - INTERVAL 5 DAY, '1-30', '15.00', 'still open', '315.00', 'USD', '1517.00'
UNION ALL SELECT 1, 13, @c - INTERVAL 14 DAY, @c - INTERVAL 2 DAY, '1-30', '40.00', 'still open', '315.00', 'USD', '1517.00'
UNION ALL SELECT 1, 22, @c - INTERVAL 8 DAY, @c - INTERVAL 1 DAY, '1-30', '35.00', CONCAT('paid ', @c + INTERVAL 1 DAY, ', refunded'), '315.00', 'USD', '1517.00'
UNION ALL SELECT 1, 12, @c - INTERVAL 12 DAY, @c + INTERVAL 2 DAY, 'not due', '25.00', CONCAT('paid ', @c + INTERVAL 1 DAY), '315.00', 'USD', '1517.00'
UNION ALL SELECT 1, 2, @c - INTERVAL 9 DAY, @c + INTERVAL 5 DAY, 'not due', '50.00', CONCAT('paid ', @c + INTERVAL 5 DAY), '315.00', 'USD', '1517.00';
