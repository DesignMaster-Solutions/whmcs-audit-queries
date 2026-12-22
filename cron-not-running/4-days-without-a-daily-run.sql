-- Gaps in the activity log (last 90 days at most): whole days between two daily runs on which no daily run started.
-- A gap that is still open is not here, queries 1 and 2 show it.
-- Read only. Run on a copy of the database.
SELECT s.date AS run_before, MIN(n.date) AS run_after, DATEDIFF(MIN(n.date), s.date) - 1 AS days_missed
FROM (SELECT id, date FROM tblactivitylog WHERE description LIKE 'Cron Job: Starting Daily Automation Tasks%') s
JOIN (SELECT id, date FROM tblactivitylog WHERE description LIKE 'Cron Job: Starting Daily Automation Tasks%') n ON n.id > s.id
JOIN (SELECT MAX(date) AS last_activity FROM tblactivitylog) m
WHERE s.date >= m.last_activity - INTERVAL 90 DAY
GROUP BY s.id, s.date
HAVING days_missed > 0
ORDER BY run_before DESC;
