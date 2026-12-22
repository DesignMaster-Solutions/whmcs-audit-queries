-- Invoices marked Paid where what came in (payments plus credit notes) is less than the total: a part payment closed the whole invoice.
-- Invoices with a refund are left out: a partial refund is normal, and a full one is in query 4.
-- Read only. Run on a copy of the database.
SELECT i.id AS invoice_id, i.userid AS client_id,
       CASE WHEN i.datepaid > '1971-01-01' THEN i.datepaid END AS marked_paid_on,
       i.total, SUM(a.amountin) AS received, i.total - SUM(a.amountin) AS missing
FROM tblinvoices i
JOIN tblaccounts a ON a.invoiceid = i.id
WHERE i.status = 'Paid'
GROUP BY i.id, i.userid, i.datepaid, i.total
HAVING received > 0 AND missing > 0.01 AND SUM(CASE WHEN a.gateway <> '' THEN a.amountout ELSE 0 END) = 0
ORDER BY i.id DESC;
