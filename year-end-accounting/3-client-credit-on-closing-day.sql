-- Client credit you were holding on the last day of last month: money already received for nothing yet, so your accountant books it as a debt.
-- Another day? Replace LAST_DAY(...) with your own, for example CAST('2026-12-31' AS DATE).
-- Today's balance less everything the credit log says happened after that day. The Clients report only knows today's balance.
-- Read only. Run on a copy of the database.
SELECT o.client_id, o.client_status, o.credit_on_closing_day, o.credit_today, o.last_change,
       cur.code AS currency, SUM(o.credit_on_closing_day) OVER (PARTITION BY cur.id) AS currency_total
FROM (
  SELECT c.id AS client_id, c.status AS client_status, c.currency, c.credit AS credit_today,
         c.credit - COALESCE(SUM(IF(l.date > d.closing, l.amount, 0)), 0) AS credit_on_closing_day,
         MAX(IF(l.date <= d.closing, l.date, NULL)) AS last_change
  FROM (SELECT LAST_DAY(CURDATE() - INTERVAL 1 MONTH) AS closing) d
  JOIN tblclients c
  LEFT JOIN tblcredit l ON l.clientid = c.id
  GROUP BY c.id, c.status, c.currency, c.credit
) o
JOIN tblcurrencies cur ON cur.id = o.currency
WHERE o.credit_on_closing_day <> 0
ORDER BY cur.code, o.credit_on_closing_day DESC, o.client_id;
