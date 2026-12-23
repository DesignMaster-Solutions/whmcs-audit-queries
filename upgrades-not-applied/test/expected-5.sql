-- Expected rows; dates move with the clock.
SELECT 35 AS upgrade_id, 'addon' AS type, 'addon' AS kind, 6 AS item_id, 2 AS client_id, 'Backup' AS name, 'Active' AS status, CURDATE() - INTERVAL 50 DAY AS ordered_on, 50 AS days_waiting, '3.00' AS amount, 0 AS order_id, NULL AS invoice_id, 'no invoice' AS invoice_status
UNION ALL SELECT 25, 'addon', 'addon', 22, 2, 'Extra IP', 'Active', CURDATE() - INTERVAL 40 DAY, 40, '3.00', 203, 103, 'Unpaid'
UNION ALL SELECT 20, 'package', 'service', 18, 2, 'waiting.example', 'Active', CURDATE() - INTERVAL 30 DAY, 30, '5.00', 203, 103, 'Unpaid'
UNION ALL SELECT 23, 'configoptions', 'service', 21, 2, 'noinvoice.example', 'Suspended', CURDATE() - INTERVAL 20 DAY, 20, '9.00', 207, 0, 'no invoice'
UNION ALL SELECT 21, 'package', 'service', 19, 2, 'sevendays.example', 'Active', CURDATE() - INTERVAL 7 DAY, 7, '5.00', 204, 104, 'Cancelled';
