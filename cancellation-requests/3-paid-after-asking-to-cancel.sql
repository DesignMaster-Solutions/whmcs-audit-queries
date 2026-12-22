-- Invoices paid after the client asked to cancel, for a period that starts on or after the request.
-- Either a card was charged for a service they gave up (refund), or they changed their mind and the pending request will still end it (void it).
-- Read only. Run on a copy of the database.
SELECT i.id AS invoice_id, h.id AS service_id, h.userid, h.domain, h.domainstatus,
       DATE(r.date) AS requested, i.datepaid, ii.duedate AS period_starts, ii.amount
FROM tblcancelrequests r
JOIN (SELECT MAX(id) AS id FROM tblcancelrequests GROUP BY relid) latest ON latest.id = r.id
JOIN tblhosting h ON h.id = r.relid
JOIN tblinvoiceitems ii ON ii.type = 'Hosting' AND ii.relid = h.id
JOIN tblinvoices i ON i.id = ii.invoiceid
WHERE i.status = 'Paid' AND i.datepaid > r.date AND ii.duedate >= DATE(r.date)
ORDER BY i.datepaid, i.id, h.id;
