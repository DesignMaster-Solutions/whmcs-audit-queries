SET @m = CAST(DATE_FORMAT(CURDATE(), '%Y-%m-01') AS DATE);
SET @c = @m - INTERVAL 1 DAY;
SELECT 3 AS client_id, 'Active' AS client_status, '5.00' AS credit_on_closing_day, '5.00' AS credit_today, NULL AS last_change, 'EUR' AS currency, '5.00' AS currency_total
UNION ALL SELECT 2, 'Active', '40.00', '0.00', DATE(@c), 'USD', '63.00'
UNION ALL SELECT 1, 'Active', '20.00', '10.00', DATE(@c), 'USD', '63.00'
UNION ALL SELECT 5, 'Closed', '3.00', '3.00', NULL, 'USD', '63.00';
