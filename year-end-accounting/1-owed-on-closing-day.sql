-- Accounts receivable on the last day of last month: every invoice that was open that day, what was still owed on it and how late it was.
-- Another day? Replace LAST_DAY(...) with your own, for example CAST('2026-12-31' AS DATE).
-- since_then = what happened after that day, so an invoice paid on January 5 is still here for December 31.
-- Mass Payment and Add Funds invoices are left out: the first repeats other invoices, the second is not a sale.
-- Read only. Run on a copy of the database.
SELECT o.client_id, o.invoice_id, o.date AS invoice_date, o.duedate,
       CASE WHEN o.days_late IS NULL THEN 'no due date' WHEN o.days_late <= 0 THEN 'not due' WHEN o.days_late <= 30 THEN '1-30'
            WHEN o.days_late <= 60 THEN '31-60' WHEN o.days_late <= 90 THEN '61-90' ELSE 'over 90' END AS days_late,
       o.owed, o.since_then,
       SUM(o.owed) OVER (PARTITION BY o.client_id) AS client_owes,
       cur.code AS currency, SUM(o.owed) OVER (PARTITION BY cur.id) AS currency_total
FROM (
  SELECT i.userid AS client_id, i.id AS invoice_id, i.date, i.duedate, IF(i.duedate > '1000-01-01', DATEDIFF(d.closing, i.duedate), NULL) AS days_late,
         CASE i.status WHEN 'Paid' THEN CONCAT('paid ', DATE(i.datepaid)) WHEN 'Refunded' THEN CONCAT('paid ', DATE(i.datepaid), ', refunded')
                       WHEN 'Cancelled' THEN CONCAT('cancelled ', DATE(i.date_cancelled)) ELSE 'still open' END AS since_then,
         -- WHMCS 8 takes credit off the total, so credit used after the closing day is put back
         i.total - (SELECT COALESCE(SUM(c.amount), 0) FROM tblcredit c
                    WHERE c.relid = i.id AND c.date > d.closing AND (c.description LIKE 'Credit Applied to Invoice #%' OR c.description LIKE 'Credit Removed from Invoice #%'))
                 -- payments, and in WHMCS 9 also late fees, credit used and credit notes
                 - (SELECT COALESCE(SUM(a.amountin - a.amountout), 0) FROM tblaccounts a
                    WHERE a.invoiceid = i.id AND a.gateway <> 'credit' AND DATE(a.date) <= d.closing) AS owed
  FROM (SELECT LAST_DAY(CURDATE() - INTERVAL 1 MONTH) AS closing) d
  JOIN tblinvoices i ON i.date <= d.closing
  WHERE i.status <> 'Draft'
    AND (i.status NOT IN ('Paid', 'Refunded', 'Cancelled') OR DATE(IF(i.status = 'Cancelled', i.date_cancelled, i.datepaid)) > d.closing)
    AND NOT EXISTS (SELECT 1 FROM tblinvoiceitems it WHERE it.invoiceid = i.id AND it.type IN ('Invoice', 'AddFunds'))
) o
JOIN tblclients c ON c.id = o.client_id
JOIN tblcurrencies cur ON cur.id = c.currency
WHERE o.owed <> 0
ORDER BY cur.code, client_owes DESC, o.client_id, o.duedate, o.invoice_id;
