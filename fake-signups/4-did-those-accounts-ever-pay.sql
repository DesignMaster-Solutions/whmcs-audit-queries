-- Replace the IDs with the client_ids from query 1 or 2. A tester places orders and pays nothing;
-- an agency account opened for a real customer has paid invoices.
-- Read only. Run on a copy of the database.
SELECT c.id, c.status, c.datecreated,
       (SELECT COUNT(*) FROM tblorders o WHERE o.userid = c.id) AS orders,
       (SELECT COUNT(*) FROM tblinvoices i WHERE i.userid = c.id AND i.status = 'Paid') AS paid_invoices
FROM tblclients c
WHERE c.id IN (101, 102, 103)
ORDER BY c.id;
