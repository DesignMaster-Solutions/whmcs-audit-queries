-- Logs that still hold rows more than a year old, counted back from the last line of the activity log.
-- Nothing here is an invoice, a payment or a ticket. Read only. Run on a copy of the database.
SELECT l.log_table, COUNT(*) AS rows_over_a_year, MIN(l.day) AS oldest
FROM (SELECT 'tblactivitylog' AS log_table, date AS day FROM tblactivitylog
      UNION ALL SELECT 'tbladminlog', logintime FROM tbladminlog
      UNION ALL SELECT 'tblemails', date FROM tblemails
      UNION ALL SELECT 'tblgatewaylog', date FROM tblgatewaylog
      UNION ALL SELECT 'tbllog_register', created_at FROM tbllog_register
      UNION ALL SELECT 'tblmodulelog', date FROM tblmodulelog
      UNION ALL SELECT 'tblticketmaillog', date FROM tblticketmaillog
      UNION ALL SELECT 'tblwhoislog', date FROM tblwhoislog) l
WHERE l.day < (SELECT MAX(date) FROM tblactivitylog) - INTERVAL 1 YEAR
GROUP BY l.log_table
ORDER BY rows_over_a_year DESC, l.log_table;
