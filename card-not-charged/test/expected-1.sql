SELECT 2 AS userid, 'stripe' AS paymentmethod, 1 AS items, CURDATE() - INTERVAL 3 DAY AS first_due, 10.00 AS renewal_total, TIMESTAMP(CURDATE() - INTERVAL 20 DAY, '09:00:00') AS last_card_removed, 0 AS cards_on_other_gateways
UNION ALL SELECT 1, 'stripe', 4, CURDATE() + INTERVAL 11 DAY, 48.00, NULL, 0
UNION ALL SELECT 3, 'stripe', 1, CURDATE() + INTERVAL 12 DAY, 10.00, NULL, 1;
