SELECT 14 AS userid, 'stripe' AS paymentmethod, 1 AS items, CURDATE() + INTERVAL 3 DAY AS first_due, 10.00 AS renewal_total, 0 AS saved_cards
UNION ALL SELECT 13, 'stripe', 4, CURDATE() + INTERVAL 5 DAY, 32.00, 1
UNION ALL SELECT 15, 'stripe', 1, CURDATE() + INTERVAL 20 DAY, 10.00, 1;
