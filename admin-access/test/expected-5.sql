SELECT 'shared' AS username, 2 AS logins, '2022-01-01' AS first_login, CURDATE() - INTERVAL 40 DAY AS last_login, 1 AS ip_addresses, '192.0.2.13' AS one_ip
UNION ALL SELECT 'ghost', 3, CURDATE() - INTERVAL 60 DAY, CURDATE() - INTERVAL 59 DAY, 2, '198.51.100.67'
UNION ALL SELECT 'renamed', 1, '2023-05-05', '2023-05-05', 1, '192.0.2.11';
