SELECT 51 AS item_id, 1 AS userid, 'SEO retainer' AS description, '300.00' AS amount, 1 AS recur, 'Months' AS recurcycle, 2 AS times, CURDATE() - INTERVAL 10 DAY AS last_invoice
UNION ALL SELECT 50, 1, 'Backup plan', '15.00', 1, 'Months', 3, CURDATE() - INTERVAL 40 DAY;
