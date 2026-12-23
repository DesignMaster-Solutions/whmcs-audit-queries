-- Quotes the client accepted with no sign of an invoice: none that mentions the quote number, none for the same total or subtotal.
-- Accepting a quote does not create the invoice. Somebody has to click Convert to Invoice.
-- userid 0 = the quote went to someone who is not a client yet. invoices_since counts the client's other invoices from the quote date on.
-- Read only. Run on a copy of the database.
SELECT q.id AS quote_id, q.userid, q.subject, q.total, q.datecreated, CASE WHEN q.dateaccepted > '1000-01-01' THEN q.dateaccepted END AS accepted,
       (SELECT COUNT(*) FROM tblinvoices i WHERE q.userid > 0 AND i.userid = q.userid AND i.date >= q.datecreated) AS invoices_since
FROM tblquotes q
WHERE q.stage = 'Accepted' AND q.total > 0
  AND NOT EXISTS (
    SELECT 1 FROM tblinvoices i
    WHERE q.userid > 0 AND i.userid = q.userid AND i.date >= q.datecreated AND i.status <> 'Cancelled'
      AND (i.total = q.total OR i.subtotal = q.subtotal
        OR i.notes REGEXP CONCAT('#', q.id, '([^0-9]|$)')
        OR EXISTS (SELECT 1 FROM tblinvoiceitems ii WHERE ii.invoiceid = i.id AND ii.description REGEXP CONCAT('#', q.id, '([^0-9]|$)')))
  )
ORDER BY q.total DESC, q.id;
