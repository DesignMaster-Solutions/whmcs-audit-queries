-- Invoices of the last 12 full months whose dates put money in the wrong month in queries 1 and 2. Look at these before you send the numbers to anyone.
-- No date paid or cancelled: queries 1 and 2 take the invoice as closed on the day it was issued.
-- Last payment in another month: the invoice says it was paid in one month and its last transaction is dated in another.
-- Read only. Run on a copy of the database.
SELECT x.problem, x.invoice_id, x.client_id, x.status, x.invoice_date, x.date_paid, x.last_payment, x.total
FROM (
  SELECT CASE WHEN i.status = 'Cancelled' THEN 'no date cancelled' WHEN i.datepaid < '1000-01-01' THEN 'no date paid' ELSE 'last payment in another month' END AS problem,
         i.id AS invoice_id, i.userid AS client_id, i.status, i.date AS invoice_date,
         IF(i.datepaid > '1000-01-01', DATE(i.datepaid), NULL) AS date_paid, a.last_payment, i.total
  FROM tblinvoices i
  LEFT JOIN (
    SELECT invoiceid, DATE(MAX(date)) AS last_payment FROM tblaccounts WHERE gateway NOT IN ('', 'credit') AND amountin > 0 GROUP BY invoiceid
  ) a ON a.invoiceid = i.id
  WHERE (i.status = 'Cancelled' AND i.date_cancelled < '1971-01-01') -- a TIMESTAMP column: MySQL drops the test if the date is before 1970
     OR (i.status IN ('Paid', 'Refunded') AND (i.datepaid < '1000-01-01' OR DATE_FORMAT(i.datepaid, '%Y-%m') <> DATE_FORMAT(a.last_payment, '%Y-%m')))
) x
WHERE x.invoice_date >= CAST(DATE_FORMAT(CURDATE(), '%Y-%m-01') AS DATE) - INTERVAL 12 MONTH
ORDER BY x.problem, x.invoice_id;
