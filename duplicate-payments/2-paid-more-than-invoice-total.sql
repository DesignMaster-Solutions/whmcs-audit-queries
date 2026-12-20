-- Invoices that received more money than they were worth.
-- "added_later" discounts items or credit added to the invoice after it was created.
-- Read only. Run on a copy of the database.
SELECT i.id AS invoice_id, i.userid AS client_id, i.total, MAX(a.date) AS last_payment,
       SUM(IF(a.gateway NOT IN ('', 'credit'), a.amountin - a.amountout, 0)) AS received,
       SUM(IF(a.gateway = '' AND a.description NOT LIKE '%Overpayment%', a.amountout, 0)) AS added_later
FROM tblinvoices i
JOIN tblaccounts a ON a.invoiceid = i.id
WHERE i.total > 0
GROUP BY i.id, i.userid, i.total
HAVING received > i.total + added_later + 0.01
ORDER BY last_payment DESC;
