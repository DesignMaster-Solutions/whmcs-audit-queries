-- Open invoices that belong to a Closed client. Close Clients Account cancels Unpaid invoices, so a row means
-- the account was closed some other way or the invoice came later. Read only. Run on a copy of the database.
SELECT i.id, i.userid, i.status, i.duedate, i.total
FROM tblinvoices i
JOIN tblclients c ON c.id = i.userid
WHERE c.status = 'Closed'
  AND i.status IN ('Unpaid', 'Payment Pending')
ORDER BY i.duedate, i.id;
