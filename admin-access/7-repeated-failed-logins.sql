-- IP addresses with 3 or more failed admin logins in the last 90 days.
-- then_logged_in = admins who got in from that same IP after the first failure. Empty = nobody did.
-- Read only. Run on a copy of the database.
SELECT f.ip, f.failures, DATE(f.first_failure) AS first_failure, DATE(f.last_failure) AS last_failure,
       (SELECT GROUP_CONCAT(DISTINCT l.adminusername ORDER BY l.adminusername SEPARATOR ', ')
        FROM tbladminlog l WHERE l.ipaddress = f.ip AND l.logintime >= f.first_failure) AS then_logged_in
FROM (
  SELECT TRIM(SUBSTRING_INDEX(description, 'IP: ', -1)) AS ip, COUNT(*) AS failures, MIN(date) AS first_failure, MAX(date) AS last_failure
  FROM tblactivitylog
  WHERE description LIKE 'Failed Admin Login Attempt%' AND date >= CURDATE() - INTERVAL 90 DAY
  GROUP BY ip
) AS f
WHERE f.failures >= 3
ORDER BY then_logged_in IS NULL, f.failures DESC, f.ip;
