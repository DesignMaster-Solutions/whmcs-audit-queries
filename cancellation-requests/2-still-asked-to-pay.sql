-- Open invoices for a period that starts on or after the day the client asked to cancel: reminders go out for a service they gave up.
-- A period that started before the request is left out, because the client used it and may owe it.
-- Read only. Run on a copy of the database.
SELECT i.id AS invoice_id, h.id AS service_id, h.userid, h.domain, h.domainstatus,
       DATE(r.date) AS requested, ii.duedate AS period_starts, ii.amount
FROM tblcancelrequests r
JOIN (SELECT MAX(id) AS id FROM tblcancelrequests GROUP BY relid) latest ON latest.id = r.id
JOIN tblhosting h ON h.id = r.relid
JOIN tblinvoiceitems ii ON ii.type = 'Hosting' AND ii.relid = h.id
JOIN tblinvoices i ON i.id = ii.invoiceid
WHERE i.status IN ('Unpaid', 'Payment Pending', 'Overdue') AND ii.duedate >= DATE(r.date)
ORDER BY i.id, h.id;
