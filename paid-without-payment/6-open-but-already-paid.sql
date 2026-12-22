-- Open invoices whose payments already cover the total: the client paid and still gets reminders, late fees and a suspension.
-- billed_later = debit notes WHMCS 9 adds for late fees; they raise what is owed. The overpayment note only moves the excess to credit.
-- Read only. Run on a copy of the database.
SELECT i.id AS invoice_id, i.userid AS client_id, i.status, i.duedate, i.total,
       SUM(CASE WHEN a.gateway NOT IN ('', 'credit') THEN a.amountin - a.amountout ELSE 0 END) AS received,
       SUM(CASE WHEN a.gateway = '' AND a.description NOT LIKE '%Overpayment%' THEN a.amountout ELSE 0 END) AS billed_later
FROM tblinvoices i
JOIN tblaccounts a ON a.invoiceid = i.id
WHERE i.status IN ('Unpaid', 'Overdue', 'Payment Pending', 'Collections') AND i.total > 0
GROUP BY i.id, i.userid, i.status, i.duedate, i.total
HAVING received >= i.total + billed_later - 0.01
ORDER BY i.duedate, i.id;
