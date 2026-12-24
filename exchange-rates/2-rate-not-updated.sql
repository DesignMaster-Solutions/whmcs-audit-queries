-- Second currencies with no "Updated ... Exchange Rate" line in the last 7 days of the activity log.
-- auto_update 'on' = the daily cron should be doing it and is not. Anything else = nobody asked WHMCS to.
-- Read only. Run on a copy of the database.
SELECT cur.code, cur.rate,
  COALESCE((SELECT MAX(s.value) FROM tblconfiguration s WHERE s.setting = 'CurrencyAutoUpdateExchangeRates'), '') AS auto_update,
  MAX(l.date) AS last_update_in_log
FROM tblcurrencies cur
JOIN (SELECT MAX(date) AS last_activity FROM tblactivitylog) m
LEFT JOIN tblactivitylog l ON l.description LIKE CONCAT('Updated ', cur.code, ' Exchange Rate to %')
WHERE cur.`default` = 0
GROUP BY cur.id, cur.code, cur.rate, m.last_activity
HAVING last_update_in_log IS NULL OR last_update_in_log < m.last_activity - INTERVAL 7 DAY
ORDER BY cur.code;
