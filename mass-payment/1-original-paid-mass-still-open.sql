-- Open mass payment invoices with an original that is already paid, cancelled, refunded or deleted.
-- If the client pays one of these, or the saved card is charged for it, that money is taken a second time.
-- still_owed = the lines whose original is still open. 0.00 means nothing on it is owed any more.
-- Read only. Run on a copy of the database.
SELECT m.id AS mass_invoice, m.userid AS client_id, m.status, m.date AS created, m.total,
       SUM(CASE WHEN o.status IN ('Unpaid', 'Payment Pending', 'Overdue', 'Collections') THEN x.amount ELSE 0 END) AS still_owed,
       GROUP_CONCAT(CONCAT('#', x.relid, ' ', COALESCE(o.status, 'Deleted')) ORDER BY x.relid SEPARATOR ', ') AS originals
FROM tblinvoices m
JOIN tblinvoiceitems x ON x.invoiceid = m.id AND x.type = 'Invoice'
LEFT JOIN tblinvoices o ON o.id = x.relid
WHERE m.status IN ('Unpaid', 'Payment Pending', 'Overdue', 'Collections')
GROUP BY m.id, m.userid, m.status, m.date, m.total
HAVING SUM(CASE WHEN o.status IN ('Unpaid', 'Payment Pending', 'Overdue', 'Collections') THEN 0 ELSE 1 END) > 0
ORDER BY m.date, m.id;
