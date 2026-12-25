-- Files behind 500 or more rows of the error log. The path tells you which addon, module or hook to fix.
-- first_seen shows how fast the log fills up. Needs WHMCS 8 or newer (tblerrorlog). Read only.
SELECT e.filename, COUNT(*) AS errors, COUNT(DISTINCT e.message) AS different_messages, MIN(e.message) AS example,
  MIN(e.created_at) AS first_seen, MAX(e.created_at) AS last_seen
FROM tblerrorlog e
GROUP BY e.filename
HAVING COUNT(*) >= 500
ORDER BY errors DESC, e.filename;
