-- Enabled automation tasks more than a day past due while other tasks kept running: the cron works, this task does not.
-- Compared with the latest run of any task, so the time zone of the database session does not matter.
-- If nearly every daily task is listed, the daily run itself is not happening: see queries 2 and 3.
-- Read only. Run on a copy of the database.
SELECT t.name AS task, s.last_run, s.next_due, TIMESTAMPDIFF(HOUR, s.next_due, m.latest_run) AS hours_late, s.in_progress
FROM tbltask t
JOIN tbltask_status s ON s.task_id = t.id
JOIN (SELECT MAX(last_run) AS latest_run FROM tbltask_status) m
WHERE t.is_enabled = 1 AND t.is_periodic = 1 AND s.next_due < m.latest_run - INTERVAL 1 DAY
ORDER BY s.next_due, t.name;
