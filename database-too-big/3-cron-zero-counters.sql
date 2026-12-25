-- tbllog_register: cron counters that wrote 10,000 rows or more just to say 0 (no e-mail sent, no job run).
-- over_90_days = how many of those are older than 90 days. Read only. Run on a copy of the database.
SELECT r.namespace, MAX(r.name) AS name, COUNT(*) AS zero_rows,
  SUM(r.created_at < (SELECT MAX(created_at) FROM tbllog_register) - INTERVAL 90 DAY) AS over_90_days,
  MIN(r.created_at) AS oldest
FROM tbllog_register r
WHERE r.namespace_value = '0'
GROUP BY r.namespace
HAVING COUNT(*) >= 10000
ORDER BY zero_rows DESC, r.namespace;
