SELECT 'service' AS kind, 1 AS id, 1 AS userid, 'failed.example' AS domain, TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '11:00:00') AS last_failure, 'Module Create Failed - Service ID: 1 - Error: Domain already exists' AS last_error
UNION ALL SELECT 'service', 10, 3, 'onorder.example', TIMESTAMP(CURDATE() - INTERVAL 4 DAY, '12:00:00'), 'Module Create Failed - Service ID: 10'
UNION ALL SELECT 'domain', 1, 4, 'neversent.example', TIMESTAMP(CURDATE() - INTERVAL 3 DAY, '10:00:00'), 'Domain Registration Failed - Domain ID: 1 - Domain: neversent.example - Error: Registrant Address1 is required.'
UNION ALL SELECT 'domain', 11, 4, 'retry.example', TIMESTAMP(CURDATE() - INTERVAL 2 DAY, '10:00:00'), 'Domain Registration Failed - Domain ID: 11 - Domain: retry.example - Error: Insufficient balance';
