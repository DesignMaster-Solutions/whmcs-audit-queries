-- Payment notifications that reached WHMCS and were refused in the last 90 days, one line per gateway and error.
-- example = the reason in the newest entry, when the gateway module writes one.
-- Read only. Run on a copy of the database.
SELECT g.gateway, g.result, COUNT(*) AS times, MIN(g.date) AS first_time, MAX(g.date) AS last_time,
       MAX(g.id) AS newest_log_id,
       (SELECT CASE WHEN l.data LIKE '%error => %' THEN LEFT(SUBSTRING_INDEX(SUBSTRING_INDEX(l.data, 'error => ', -1), '\n', 1), 120) ELSE '' END
        FROM tblgatewaylog l WHERE l.id = MAX(g.id)) AS example
FROM tblgatewaylog g
WHERE g.date >= CURDATE() - INTERVAL 90 DAY
  AND (g.result LIKE '%Invalid%' OR g.result LIKE '%Hash%' OR g.result LIKE '%Signature%'
    OR g.result LIKE '%Not Found%' OR g.result LIKE '%Not Activated%' OR g.result LIKE '%Unrecogni_ed%')
GROUP BY g.gateway, g.result
ORDER BY last_time DESC, g.gateway, g.result;
