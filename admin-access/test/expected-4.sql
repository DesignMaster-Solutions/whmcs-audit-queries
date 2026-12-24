SELECT 'api credential' AS what, 9 AS id, 'made and removed' AS name, NULL AS belongs_to, CURDATE() - INTERVAL 5 DAY AS created, 'deleted' AS status
UNION ALL SELECT 'admin', 7, 'gone', 'Support Operator', CURDATE() - INTERVAL 10 DAY, 'disabled'
UNION ALL SELECT 'admin', 6, 'helper', 'Full Administrator', CURDATE() - INTERVAL 90 DAY, 'enabled'
UNION ALL SELECT 'admin', 10, 'invited', NULL, CURDATE() - INTERVAL 90 DAY, 'enabled'
UNION ALL SELECT 'api credential', 8, 'new app', 'owner', CURDATE() - INTERVAL 90 DAY, 'enabled';
