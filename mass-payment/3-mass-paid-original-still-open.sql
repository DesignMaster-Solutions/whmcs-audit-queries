-- The client paid the mass payment invoice and an original on it is still open: reminders, late fees and suspension go on.
-- owes_now = what WHMCS still wants for the original. Equal to paid_for_it: the credit never arrived. Smaller: usually a late fee the mass payment did not include.
-- Read only. Run on a copy of the database.
SELECT o.id AS invoice_id, o.userid AS client_id, o.status, o.duedate, m.id AS mass_invoice,
       CASE WHEN m.datepaid > '1971-01-01' THEN m.datepaid END AS mass_paid_on, x.amount AS paid_for_it,
       o.total - COALESCE((SELECT SUM(a.amountin - a.amountout) FROM tblaccounts a WHERE a.invoiceid = o.id), 0) AS owes_now
FROM tblinvoices m
JOIN tblinvoiceitems x ON x.invoiceid = m.id AND x.type = 'Invoice'
JOIN tblinvoices o ON o.id = x.relid
WHERE m.status = 'Paid'
  AND o.status IN ('Unpaid', 'Payment Pending', 'Overdue', 'Collections')
ORDER BY m.datepaid DESC, o.id;
