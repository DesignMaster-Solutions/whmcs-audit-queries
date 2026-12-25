SET @m = CAST(DATE_FORMAT(CURDATE(), '%Y-%m-01') AS DATE);
SET @c = @m - INTERVAL 1 DAY;
SET @y = @c + INTERVAL 1 YEAR;
SET @s = @c - INTERVAL 49 DAY, @e = @c + INTERVAL 50 DAY;
SET @long = DATEDIFF(@y + INTERVAL 10 DAY, @c); -- 375, or 376 with a February 29
SET @t = @long + 456;
SELECT 3 AS client_id, 71 AS invoice_id, '2020-01-01' AS paid_on, 'Hosting' AS type, 1 AS item_id, @s AS period_start, @e AS period_end, '10.01' AS amount, '5.01' AS still_to_earn, '0.00' AS after_12_months, 'EUR' AS currency, '5.01' AS currency_total
UNION ALL SELECT 1, 62, '2020-01-01', 'Domain', 6, @c - INTERVAL 9 DAY, @y + INTERVAL 10 DAY, CONCAT(@long + 10, '.00'), CONCAT(@long, '.00'), '10.00', 'USD', CONCAT(@t, '.00')
UNION ALL SELECT 1, 60, @c, 'Hosting', 1, @s, @e, '200.00', '100.00', '0.00', 'USD', CONCAT(@t, '.00')
UNION ALL SELECT 1, 61, '2020-01-01', 'Domain', 5, @c + INTERVAL 10 DAY, @c + INTERVAL 109 DAY, '51.00', '51.00', '0.00', 'USD', CONCAT(@t, '.00')
UNION ALL SELECT 1, 65, '2020-01-01', 'Hosting', 1, @s, @e, '100.00', '50.00', '0.00', 'USD', CONCAT(@t, '.00')
UNION ALL SELECT 1, 65, '2020-01-01', 'Hosting', 2, @s, @e, '80.00', '40.00', '0.00', 'USD', CONCAT(@t, '.00')
UNION ALL SELECT 1, 64, '2020-01-01', 'Hosting', 2, @s, @e, '50.00', '25.00', '0.00', 'USD', CONCAT(@t, '.00')
UNION ALL SELECT 2, 70, '2020-01-01', 'Hosting', 1, @s, @e, '44.00', '22.00', '0.00', 'USD', CONCAT(@t, '.00')
UNION ALL SELECT 2, 66, '2020-01-01', 'DomainTransfer', 10, @s, @e, '42.00', '21.00', '0.00', 'USD', CONCAT(@t, '.00')
UNION ALL SELECT 2, 66, '2020-01-01', 'Domain', 11, @s, @e, '38.00', '19.00', '0.00', 'USD', CONCAT(@t, '.00')
UNION ALL SELECT 2, 66, '2020-01-01', 'Hosting', 21, @s, @e, '36.00', '18.00', '0.00', 'USD', CONCAT(@t, '.00')
UNION ALL SELECT 2, 66, '2020-01-01', 'Addon', 11, @s, @e, '34.00', '17.00', '0.00', 'USD', CONCAT(@t, '.00')
UNION ALL SELECT 2, 66, '2020-01-01', 'Hosting', 16, @s, @e, '32.00', '16.00', '0.00', 'USD', CONCAT(@t, '.00')
UNION ALL SELECT 1, 64, '2020-01-01', 'Addon', 1, @s, @e, '30.00', '15.00', '0.00', 'USD', CONCAT(@t, '.00')
UNION ALL SELECT 2, 66, '2020-01-01', 'Hosting', 14, @s, @e, '28.00', '14.00', '0.00', 'USD', CONCAT(@t, '.00')
UNION ALL SELECT 2, 66, '2020-01-01', 'Hosting', 13, @s, @e, '26.00', '13.00', '0.00', 'USD', CONCAT(@t, '.00')
UNION ALL SELECT 2, 66, '2020-01-01', 'Hosting', 12, @s, @e, '24.00', '12.00', '0.00', 'USD', CONCAT(@t, '.00')
UNION ALL SELECT 1, 62, '2020-01-01', 'Domain', 7, @y + INTERVAL 5 DAY, @y + INTERVAL 14 DAY, '10.00', '10.00', '10.00', 'USD', CONCAT(@t, '.00')
UNION ALL SELECT 1, 64, '2020-01-01', 'DomainRegister', 8, @s, @e, '20.00', '10.00', '0.00', 'USD', CONCAT(@t, '.00')
UNION ALL SELECT 1, 63, '2020-01-01', 'Hosting', 2, @m, @m, '3.00', '3.00', '0.00', 'USD', CONCAT(@t, '.00');
