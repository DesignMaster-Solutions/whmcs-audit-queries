-- Open invoices that sit on two or more open mass payment invoices: the client pressed Make Payment again after leaving the checkout.
-- Paying one of them leaves the others open. Read only. Run on a copy of the database.
SELECT o.id AS invoice_id, o.userid AS client_id, o.duedate, o.total,
       COUNT(DISTINCT m.id) AS open_mass_invoices,
       GROUP_CONCAT(DISTINCT m.id ORDER BY m.id SEPARATOR ', ') AS mass_invoices
FROM tblinvoices o
JOIN tblinvoiceitems x ON x.relid = o.id AND x.type = 'Invoice'
JOIN tblinvoices m ON m.id = x.invoiceid
WHERE o.status IN ('Unpaid', 'Payment Pending', 'Overdue', 'Collections')
  AND m.status IN ('Unpaid', 'Payment Pending', 'Overdue', 'Collections')
GROUP BY o.id, o.userid, o.duedate, o.total
HAVING COUNT(DISTINCT m.id) > 1
ORDER BY o.duedate, o.id;
