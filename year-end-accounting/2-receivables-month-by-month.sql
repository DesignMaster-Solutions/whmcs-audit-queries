-- Accounts receivable rollforward for the last 12 full months: what was owed when the month began, what moved it, what was owed at the end.
-- opening + invoiced + added - paid + refunded - credit_used - written_off = closing, and closing is the opening of the next month.
-- added = late fees, and money paid above the invoice that went to client credit. written_off = cancelled, credit notes, marked Paid with no payment.
-- The closing of the last month is the total of query 1. Run it in January and the 12 rows are the whole year.
-- Read only. Run on a copy of the database.
WITH inv AS ( -- settled = the day the invoice stopped being owed
  SELECT i.id, i.userid, i.date, i.total,
         CASE WHEN i.status IN ('Paid', 'Refunded') THEN IF(i.datepaid > i.date, DATE(i.datepaid), i.date)
              WHEN i.status = 'Cancelled' THEN IF(i.date_cancelled > i.date, DATE(i.date_cancelled), i.date)
              ELSE CAST('9999-12-31' AS DATE) END AS settled
  FROM tblinvoices i
  WHERE i.status <> 'Draft'
    AND NOT EXISTS (SELECT 1 FROM tblinvoiceitems it WHERE it.invoiceid = i.id AND it.type IN ('Invoice', 'AddFunds'))
), ledger AS ( -- payments, and in WHMCS 9 also late fees, credit used and credit notes
  SELECT i.id, i.userid, GREATEST(DATE(a.date), i.date) AS day, a.amountout - a.amountin AS amount,
         CASE WHEN a.gateway <> '' THEN IF(a.amountin >= a.amountout, 'paid', 'refunded')
              WHEN a.amountin < a.amountout THEN 'added'
              WHEN a.description LIKE '%funded by Client Credit%' THEN 'credit_used' ELSE 'written_off' END AS kind
  FROM inv i
  JOIN tblaccounts a ON a.invoiceid = i.id AND a.gateway <> 'credit' AND DATE(a.date) <= i.settled
), used AS ( -- WHMCS 8 takes credit off the total and keeps the date in the credit log
  SELECT i.id, i.userid, i.date, LEAST(GREATEST(c.date, i.date), i.settled) AS day, c.amount
  FROM inv i
  JOIN tblcredit c ON c.relid = i.id AND (c.description LIKE 'Credit Applied to Invoice #%' OR c.description LIKE 'Credit Removed from Invoice #%')
), moves AS (
  SELECT userid, date AS day, 'invoiced' AS kind, total AS amount FROM inv
  UNION ALL SELECT userid, date, 'invoiced', -amount FROM used
  UNION ALL SELECT userid, day, 'credit_used', amount FROM used
  UNION ALL SELECT userid, day, kind, amount FROM ledger
  UNION ALL -- whatever is left when the invoice is closed
  SELECT i.userid, i.settled, IF(i.total + COALESCE(l.amount, 0) > 0, 'written_off', 'added'), -(i.total + COALESCE(l.amount, 0))
  FROM inv i
  LEFT JOIN (SELECT id, SUM(amount) AS amount FROM ledger GROUP BY id) l ON l.id = i.id
  WHERE i.settled < '9999-12-31'
)
SELECT DATE_FORMAT(m.first_day, '%Y-%m') AS month, cur.code AS currency,
       SUM(IF(v.day < m.first_day, v.amount, 0)) AS opening,
       SUM(IF(v.day >= m.first_day AND v.kind = 'invoiced', v.amount, 0)) AS invoiced,
       SUM(IF(v.day >= m.first_day AND v.kind = 'added', v.amount, 0)) AS added,
       SUM(IF(v.day >= m.first_day AND v.kind = 'paid', -v.amount, 0)) AS paid,
       SUM(IF(v.day >= m.first_day AND v.kind = 'refunded', v.amount, 0)) AS refunded,
       SUM(IF(v.day >= m.first_day AND v.kind = 'credit_used', -v.amount, 0)) AS credit_used,
       SUM(IF(v.day >= m.first_day AND v.kind = 'written_off', -v.amount, 0)) AS written_off,
       SUM(v.amount) AS closing
FROM (
  SELECT CAST(DATE_FORMAT(CURDATE(), '%Y-%m-01') AS DATE) - INTERVAL n.n MONTH AS first_day
  FROM (SELECT 1 AS n UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9 UNION ALL SELECT 10 UNION ALL SELECT 11 UNION ALL SELECT 12) n
) m
JOIN moves v ON v.amount <> 0 AND v.day < m.first_day + INTERVAL 1 MONTH
JOIN tblclients c ON c.id = v.userid
JOIN tblcurrencies cur ON cur.id = c.currency
GROUP BY m.first_day, cur.code
ORDER BY cur.code, m.first_day;
