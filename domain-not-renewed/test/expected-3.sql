SELECT 4 AS id, 2 AS userid, 'twice.example' AS domain, 'Redemption' AS status, 'enom' AS registrar, CURDATE() - INTERVAL 36 DAY AS expirydate, CURDATE() + INTERVAL 694 DAY AS nextduedate, 15.00 AS recurringamount
UNION ALL SELECT 3, 1, 'noregistrar.example', 'Grace', '', CURDATE() - INTERVAL 10 DAY, CURDATE() + INTERVAL 355 DAY, 15.00
UNION ALL SELECT 1, 1, 'stuck.example', 'Active', 'enom', CURDATE() + INTERVAL 5 DAY, CURDATE() + INTERVAL 370 DAY, 15.00
UNION ALL SELECT 30, 5, 'movedbyhand.example', 'Active', '', CURDATE() + INTERVAL 30 DAY, CURDATE() + INTERVAL 395 DAY, 15.00
UNION ALL SELECT 14, 4, 'early.example', 'Active', 'enom', CURDATE() + INTERVAL 250 DAY, CURDATE() + INTERVAL 400 DAY, 15.00;
