-- Tables that take 20 MB or more on disk, biggest first. The README says which ones are logs and how to trim each.
-- empty_mb = space left by deleted rows that the table never gave back. MySQL 8 may show sizes up to a day old.
-- Read only. Run on a copy of the database.
SELECT t.table_name AS table_name,
  ROUND((t.data_length + t.index_length) / 1048576, 1) AS mb,
  ROUND(t.data_free / 1048576, 1) AS empty_mb
FROM information_schema.tables t
WHERE t.table_schema = DATABASE()
  AND t.data_length + t.index_length + t.data_free >= 20 * 1048576
ORDER BY t.data_length + t.index_length + t.data_free DESC, t.table_name;
