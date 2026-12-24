SELECT 'support' AS username, '3fff:1' AS network, CURDATE() - INTERVAL 1 DAY AS first_seen, 1 AS logins, '3fff:1:1::5' AS one_ip
UNION ALL SELECT 'owner', '203.0', CURDATE() - INTERVAL 30 DAY, 3, '203.0.113.9';
