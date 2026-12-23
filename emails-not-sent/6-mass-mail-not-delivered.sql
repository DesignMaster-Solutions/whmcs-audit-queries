-- Mass mail that never left: WHMCS queued it, tried and gave up, or it has been waiting for more than a day.
-- Needs WHMCS 8 or newer (the queue columns of tblemails).
-- Read only. Run on a copy of the database.
SELECT campaign_id, subject, COUNT(DISTINCT userid) AS clients, SUM(failed = 1) AS gave_up, SUM(failed = 0) AS still_waiting,
       MIN(created_at) AS queued_on, MAX(retry_count) AS most_retries
FROM tblemails
WHERE failed = 1 OR (pending = 1 AND created_at < NOW() - INTERVAL 1 DAY)
GROUP BY campaign_id, subject
ORDER BY queued_on DESC, campaign_id, subject;
