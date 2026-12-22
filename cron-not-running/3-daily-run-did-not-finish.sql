-- Daily runs in the activity log (last 90 days at most) that started and never logged "Completed Daily Automation Tasks".
-- last_line = the last thing that run wrote before it died, the place to start looking. A run that started under 2 hours ago is left out.
-- Read only. Run on a copy of the database.
SELECT r.started, (SELECT l.description FROM tblactivitylog l
                   WHERE l.id >= r.id AND (r.next_start IS NULL OR l.id < r.next_start) AND l.description LIKE 'Cron Job:%'
                   ORDER BY l.id DESC LIMIT 1) AS last_line
FROM (
  SELECT s.id, s.date AS started,
         MIN(CASE WHEN n.description LIKE 'Cron Job: Starting Daily%' THEN n.id END) AS next_start,
         MIN(CASE WHEN n.description LIKE 'Cron Job: Completed Daily%' THEN n.id END) AS next_end
  FROM (SELECT id, date FROM tblactivitylog WHERE description LIKE 'Cron Job: Starting Daily Automation Tasks%') s
  LEFT JOIN (SELECT id, description FROM tblactivitylog
             WHERE description LIKE 'Cron Job: Starting Daily Automation Tasks%' OR description LIKE 'Cron Job: Completed Daily Automation Tasks%') n ON n.id > s.id
  GROUP BY s.id, s.date
) r
JOIN (SELECT MAX(date) AS last_activity FROM tblactivitylog) m
WHERE (r.next_end IS NULL OR r.next_end > r.next_start)
  AND r.started >= m.last_activity - INTERVAL 90 DAY
  AND r.started < m.last_activity - INTERVAL 2 HOUR
ORDER BY r.started DESC;
