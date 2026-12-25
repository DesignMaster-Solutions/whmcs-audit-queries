-- Services lost in each of the last 12 full months, counted in the month they ended, next to how many were running when it began.
-- at_start + started - lost = at_start of the next month. A service with no termination date counts as ended on its next due date
-- (lost_no_date), which is what the Customer Retention Time report does too. Money uses the last price of each service.
-- An order that was cancelled before the first payment is not churn: its next due date never moved past the registration date.
-- Read only. Run on a copy of the database.
SELECT DATE_FORMAT(m.first_day, '%Y-%m') AS month, cur.code AS currency,
       SUM(s.began < m.first_day) AS at_start,
       SUM(s.began >= m.first_day) AS started,
       SUM(s.ended < m.first_day + INTERVAL 1 MONTH) AS lost,
       SUM(s.ended < m.first_day + INTERVAL 1 MONTH AND s.no_date) AS lost_no_date,
       ROUND(100 * SUM(s.ended < m.first_day + INTERVAL 1 MONTH) / NULLIF(SUM(s.began < m.first_day), 0), 1) AS churn_pct,
       ROUND(SUM(IF(s.began < m.first_day, s.mrr, 0)), 2) AS mrr_at_start,
       ROUND(SUM(IF(s.began >= m.first_day, s.mrr, 0)), 2) AS mrr_started,
       ROUND(SUM(IF(s.ended < m.first_day + INTERVAL 1 MONTH, s.mrr, 0)), 2) AS mrr_lost
FROM (
  SELECT CAST(DATE_FORMAT(CURDATE(), '%Y-%m-01') AS DATE) - INTERVAL n.n MONTH AS first_day
  FROM (SELECT 1 AS n UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9 UNION ALL SELECT 10 UNION ALL SELECT 11 UNION ALL SELECT 12) n
) m
JOIN (
  SELECT h.userid, h.regdate AS began, h.amount / CAST(ELT(FIELD(h.billingcycle, 'Monthly', 'Quarterly', 'Semi-Annually', 'Annually', 'Biennially', 'Triennially'), 1, 3, 6, 12, 24, 36) AS UNSIGNED) AS mrr,
         h.domainstatus IN ('Terminated', 'Cancelled') AND COALESCE(h.termination_date, '0000-00-00') < '1000-01-01' AS no_date,
         CASE WHEN h.domainstatus IN ('Active', 'Suspended') THEN CAST('9999-12-31' AS DATE)
              WHEN h.termination_date > '1000-01-01' THEN h.termination_date
              ELSE h.nextduedate END AS ended
  FROM tblhosting h
  WHERE h.domainstatus IN ('Active', 'Suspended')
     OR (h.domainstatus IN ('Terminated', 'Cancelled') AND (h.nextduedate > h.regdate OR h.nextduedate < '1000-01-01'))
) s ON s.mrr > 0 AND s.began < m.first_day + INTERVAL 1 MONTH AND s.ended >= m.first_day AND s.ended >= s.began
JOIN tblclients c ON c.id = s.userid
JOIN tblcurrencies cur ON cur.id = c.currency
GROUP BY m.first_day, cur.code
ORDER BY m.first_day, cur.code;
