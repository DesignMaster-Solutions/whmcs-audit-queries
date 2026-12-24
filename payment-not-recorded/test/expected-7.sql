SELECT 903 AS transaction_id, 8 AS client_id, CURDATE() - INTERVAL 4 DAY AS paid_on, 'bank' AS gateway, 'B3' AS transid, '61.00' AS amount, 503 AS open_invoice_id, CURDATE() - INTERVAL 40 DAY AS duedate
UNION ALL SELECT 902, 8, CURDATE() - INTERVAL 4 DAY, 'bank', 'B2', '60.00', 502, CURDATE() - INTERVAL 40 DAY
UNION ALL SELECT 901, 8, CURDATE() - INTERVAL 9 DAY, 'bank', 'B1', '75.00', 501, CURDATE() - INTERVAL 40 DAY;
