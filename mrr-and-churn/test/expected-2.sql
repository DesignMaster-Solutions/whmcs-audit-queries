-- One row per currency for each of the 12 full months before this one. n = months back.
SELECT DATE_FORMAT(CAST(DATE_FORMAT(CURDATE(), '%Y-%m-01') AS DATE) - INTERVAL n MONTH, '%Y-%m') AS month, currency, at_start, started, lost, lost_no_date, churn_pct, mrr_at_start, mrr_started, mrr_lost
FROM (
  SELECT 12 AS n, 'EUR' AS currency, 19 AS at_start, 0 AS started, 0 AS lost, 0 AS lost_no_date, 0.0 AS churn_pct, 680.00 AS mrr_at_start, 0.00 AS mrr_started, 0.00 AS mrr_lost
  UNION ALL SELECT 12, 'GBP', 26, 0, 0, 0, 0.0, 1000.00, 0.00, 0.00
  UNION ALL SELECT 12, 'USD', 14, 0, 1, 0, 7.1, 354.00, 0.00, 5.00
  UNION ALL SELECT 11, 'EUR', 19, 0, 0, 0, 0.0, 680.00, 0.00, 0.00
  UNION ALL SELECT 11, 'GBP', 26, 0, 0, 0, 0.0, 1000.00, 0.00, 0.00
  UNION ALL SELECT 11, 'USD', 13, 0, 0, 0, 0.0, 349.00, 0.00, 0.00
  UNION ALL SELECT 10, 'EUR', 19, 0, 0, 0, 0.0, 680.00, 0.00, 0.00
  UNION ALL SELECT 10, 'GBP', 26, 0, 0, 0, 0.0, 1000.00, 0.00, 0.00
  UNION ALL SELECT 10, 'USD', 13, 0, 0, 0, 0.0, 349.00, 0.00, 0.00
  UNION ALL SELECT 9, 'EUR', 19, 0, 0, 0, 0.0, 680.00, 0.00, 0.00
  UNION ALL SELECT 9, 'GBP', 26, 0, 0, 0, 0.0, 1000.00, 0.00, 0.00
  UNION ALL SELECT 9, 'USD', 13, 0, 0, 0, 0.0, 349.00, 0.00, 0.00
  UNION ALL SELECT 8, 'EUR', 19, 0, 0, 0, 0.0, 680.00, 0.00, 0.00
  UNION ALL SELECT 8, 'GBP', 26, 0, 0, 0, 0.0, 1000.00, 0.00, 0.00
  UNION ALL SELECT 8, 'USD', 13, 0, 0, 0, 0.0, 349.00, 0.00, 0.00
  UNION ALL SELECT 7, 'EUR', 19, 0, 0, 0, 0.0, 680.00, 0.00, 0.00
  UNION ALL SELECT 7, 'GBP', 26, 0, 0, 0, 0.0, 1000.00, 0.00, 0.00
  UNION ALL SELECT 7, 'USD', 13, 0, 0, 0, 0.0, 349.00, 0.00, 0.00
  UNION ALL SELECT 6, 'EUR', 19, 0, 0, 0, 0.0, 680.00, 0.00, 0.00
  UNION ALL SELECT 6, 'GBP', 26, 0, 0, 0, 0.0, 1000.00, 0.00, 0.00
  UNION ALL SELECT 6, 'USD', 13, 1, 1, 0, 7.7, 349.00, 13.00, 13.00
  UNION ALL SELECT 5, 'EUR', 19, 0, 0, 0, 0.0, 680.00, 0.00, 0.00
  UNION ALL SELECT 5, 'GBP', 26, 0, 0, 0, 0.0, 1000.00, 0.00, 0.00
  UNION ALL SELECT 5, 'USD', 13, 0, 1, 1, 7.7, 349.00, 0.00, 2.00
  UNION ALL SELECT 4, 'EUR', 19, 0, 0, 0, 0.0, 680.00, 0.00, 0.00
  UNION ALL SELECT 4, 'GBP', 26, 0, 0, 0, 0.0, 1000.00, 0.00, 0.00
  UNION ALL SELECT 4, 'USD', 12, 0, 1, 0, 8.3, 347.00, 0.00, 9.00
  UNION ALL SELECT 3, 'EUR', 19, 0, 0, 0, 0.0, 680.00, 0.00, 0.00
  UNION ALL SELECT 3, 'GBP', 26, 0, 0, 0, 0.0, 1000.00, 0.00, 0.00
  UNION ALL SELECT 3, 'USD', 11, 1, 1, 1, 9.1, 338.00, 18.00, 8.00
  UNION ALL SELECT 2, 'EUR', 19, 0, 0, 0, 0.0, 680.00, 0.00, 0.00
  UNION ALL SELECT 2, 'GBP', 26, 0, 1, 0, 3.8, 1000.00, 0.00, 40.00
  UNION ALL SELECT 2, 'USD', 11, 1, 0, 0, 0.0, 348.00, 19.00, 0.00
  UNION ALL SELECT 1, 'EUR', 19, 0, 0, 0, 0.0, 680.00, 0.00, 0.00
  UNION ALL SELECT 1, 'GBP', 25, 0, 0, 0, 0.0, 960.00, 0.00, 0.00
  UNION ALL SELECT 1, 'USD', 12, 0, 1, 0, 8.3, 367.00, 0.00, 6.00
) e
ORDER BY n DESC, currency;
