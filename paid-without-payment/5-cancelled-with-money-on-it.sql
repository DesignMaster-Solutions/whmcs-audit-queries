-- Cancelled invoices that still hold a payment nobody refunded: the client paid for something the books say was not owed.
-- Rows with an empty gateway are WHMCS 9 credit and debit notes, not money, so they are left out.
-- Read only. Run on a copy of the database.
SELECT i.id AS invoice_id, i.userid AS client_id, i.total,
       SUM(a.amountin - a.amountout) AS still_held, MAX(a.date) AS last_movement
FROM tblinvoices i
JOIN tblaccounts a ON a.invoiceid = i.id AND a.gateway NOT IN ('', 'credit')
WHERE i.status = 'Cancelled'
GROUP BY i.id, i.userid, i.total
HAVING still_held > 0.01
ORDER BY last_movement DESC, i.id;
