SELECT 6 AS history_id, CAST(CURDATE() - INTERVAL 7 DAY AS DATETIME) AS created_at, 'stripe' AS gateway, 'txn_lost2' AS transaction_id, 108 AS invoice_id, 3 AS client_id, 'Paid' AS invoice_status, '50.00' AS amount
UNION ALL SELECT 1, CAST(CURDATE() - INTERVAL 7 DAY AS DATETIME), 'stripe', 'txn_lost', 101, 1, 'Unpaid', '50.00'
UNION ALL SELECT 2, CAST(CURDATE() - INTERVAL 9 DAY AS DATETIME), 'stripe', 'txn_noinvoice', 999, NULL, 'deleted', '20.00';
