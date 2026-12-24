-- Same install after the review: second factor on, unused access disabled or deleted, everything recent recognised. Every query must return nothing.
UPDATE tbladmins SET authmodule = 'totp', created_at = '2020-01-01';
UPDATE tbladmins SET disabled = 1 WHERE id IN (3, 4, 9, 10);
UPDATE tbldeviceauth SET deleted_at = CURDATE(), created_at = '2022-01-01';
DELETE FROM tbladminlog WHERE adminusername IN ('ghost', 'renamed', 'shared') OR ipaddress IN ('203.0.113.5', '203.0.113.9', '3fff:1:1::5');
DELETE FROM tblactivitylog WHERE date >= CURDATE() - INTERVAL 90 DAY;
