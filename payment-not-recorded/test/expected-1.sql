SELECT 'PayPal Payments' AS gateway, 'Signature Verification Failed' AS result, 3 AS times, CAST(CURDATE() - INTERVAL 80 DAY AS DATETIME) AS first_time, CAST(CURDATE() - INTERVAL 2 DAY AS DATETIME) AS last_time, 3 AS newest_log_id, 'Newest reason' AS example
UNION ALL SELECT 'Acme', 'Invoice ID Not Found', 1, CAST(CURDATE() - INTERVAL 3 DAY AS DATETIME), CAST(CURDATE() - INTERVAL 3 DAY AS DATETIME), 7, ''
UNION ALL SELECT 'Acme', 'Module Not Activated', 1, CAST(CURDATE() - INTERVAL 3 DAY AS DATETIME), CAST(CURDATE() - INTERVAL 3 DAY AS DATETIME), 9, ''
UNION ALL SELECT 'Stripe Webhooks', 'Invalid Response', 1, CAST(CURDATE() - INTERVAL 3 DAY AS DATETIME), CAST(CURDATE() - INTERVAL 3 DAY AS DATETIME), 6, 'Gateway Module "stripe" Not Activated'
UNION ALL SELECT 'PayPal Basic', 'Unrecognised Currency', 1, CAST(CURDATE() - INTERVAL 4 DAY AS DATETIME), CAST(CURDATE() - INTERVAL 4 DAY AS DATETIME), 8, ''
UNION ALL SELECT 'Acme', 'Hash Verification Failure', 1, CAST(CURDATE() - INTERVAL 90 DAY AS DATETIME), CAST(CURDATE() - INTERVAL 90 DAY AS DATETIME), 4, '';
