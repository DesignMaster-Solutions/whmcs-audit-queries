-- Overdue services and add-ons still open because the server module refused the last termination.
-- WHMCS writes the error to the Activity Log and tries again every day. failures counts the tries still in the log.
-- Read only. Run on a copy of the database.
SELECT x.kind, x.item_id, x.userid AS client_id, x.name, x.status, x.nextduedate, f.failures, l.date AS last_failure,
       SUBSTRING(l.description, LOCATE(' - Error: ', l.description) + 10) AS last_error
FROM (
  SELECT CASE WHEN description LIKE '%Service ID: %' THEN 'service' ELSE 'addon' END AS kind,
         CAST(SUBSTRING_INDEX(SUBSTRING(description, LOCATE(' ID: ', description) + 5), ' ', 1) AS UNSIGNED) AS item_id,
         SUM(description LIKE 'Module Terminate Failed%') AS failures,
         MAX(CASE WHEN description LIKE 'Module Terminate Failed%' THEN id END) AS last_failed_log,
         MAX(id) AS last_log
  FROM tblactivitylog
  WHERE description LIKE 'Module Terminate Failed - Service ID: %' OR description LIKE 'Module Terminate Failed - Addon ID: %'
     OR description LIKE 'Module Terminate Successful - Service ID: %' OR description LIKE 'Module Terminate Successful - Addon ID: %'
  GROUP BY kind, item_id
) f
JOIN (
  SELECT 'service' AS kind, id AS item_id, userid, domain AS name, domainstatus AS status, nextduedate FROM tblhosting
  UNION ALL
  SELECT 'addon', a.id, a.userid, COALESCE(NULLIF(a.name, ''), d.name), a.status, a.nextduedate
  FROM tblhostingaddons a LEFT JOIN tbladdons d ON d.id = a.addonid
) x ON x.kind = f.kind AND x.item_id = f.item_id
JOIN tblactivitylog l ON l.id = f.last_failed_log
WHERE f.last_log = f.last_failed_log
  AND x.status IN ('Active', 'Suspended')
  AND x.nextduedate > '1000-01-01' AND x.nextduedate < CURDATE()
ORDER BY f.failures DESC, x.kind, x.item_id;
