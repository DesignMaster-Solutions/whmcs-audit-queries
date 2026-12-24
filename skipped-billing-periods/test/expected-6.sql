SELECT 'service' AS kind, 51 AS item_id, 61 AS client_id, 'cancelledinv.test' AS name, '10.00' AS amount, CURDATE() AS nextduedate, CURDATE() + INTERVAL 1 MONTH AS nextinvoicedate, 'Cancelled' AS invoice_status
UNION ALL SELECT 'addon', 21, 65, 'Daily backup', '5.00', CURDATE() + INTERVAL 5 DAY, CURDATE() + INTERVAL 35 DAY, NULL
UNION ALL SELECT 'service', 52, 62, 'deletedinv.test', '10.00', CURDATE() + INTERVAL 5 DAY, CURDATE() + INTERVAL 35 DAY, NULL
UNION ALL SELECT 'service', 53, 63, 'orphan.test', '10.00', CURDATE() + INTERVAL 6 DAY, CURDATE() + INTERVAL 36 DAY, NULL
UNION ALL SELECT 'addon', 22, 65, 'Extra IP', '3.00', CURDATE() + INTERVAL 7 DAY, CURDATE() + INTERVAL 7 DAY, 'Cancelled'
UNION ALL SELECT 'domain', 21, 65, 'cancelleddom.test', '10.00', CURDATE() + INTERVAL 8 DAY, CURDATE() + INTERVAL 373 DAY, 'Cancelled';
