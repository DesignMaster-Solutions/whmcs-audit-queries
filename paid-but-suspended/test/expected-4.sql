SELECT 10 AS id, 5 AS userid, 'nouser.example' AS domain, CURDATE() - INTERVAL 10 DAY AS nextduedate, TIMESTAMP(CURDATE() - INTERVAL 3 DAY, '03:00:00') AS last_failure
UNION ALL SELECT 11, 5, 'goneserver.example', CURDATE() - INTERVAL 10 DAY, TIMESTAMP(CURDATE() - INTERVAL 2 DAY, '03:00:00');
