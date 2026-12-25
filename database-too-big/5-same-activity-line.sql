-- One activity log line written 500 times or more in the last 30 days of the log. Usually a hook, an addon or a gateway in a loop.
-- Lines count as the same when their first 100 characters match. Read only. Run on a copy of the database.
SELECT LEFT(a.description, 100) AS line_start, COUNT(*) AS times, MAX(a.date) AS last_seen
FROM tblactivitylog a
WHERE a.date >= (SELECT MAX(date) FROM tblactivitylog) - INTERVAL 30 DAY
GROUP BY LEFT(a.description, 100)
HAVING COUNT(*) >= 500
ORDER BY times DESC, line_start;
