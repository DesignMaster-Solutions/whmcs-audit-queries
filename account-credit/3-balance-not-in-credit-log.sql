-- Clients whose credit balance differs from the sum of their credit log (Billing > Credit on the client).
-- Every add, removal, overpayment and use of credit through WHMCS writes a log line, so a gap means the balance was set another way:
-- an import from another system, a direct database edit, or a module that wrote tblclients.credit without logging it.
-- Read only. Run on a copy of the database.
SELECT c.id AS client_id, c.credit, COALESCE(s.logged, 0) AS credit_log_total, c.credit - COALESCE(s.logged, 0) AS difference,
       COALESCE(s.entries, 0) AS log_entries
FROM tblclients c
LEFT JOIN (SELECT clientid, SUM(amount) AS logged, COUNT(*) AS entries FROM tblcredit GROUP BY clientid) AS s ON s.clientid = c.id
WHERE ABS(c.credit - COALESCE(s.logged, 0)) > 0.01
ORDER BY ABS(c.credit - COALESCE(s.logged, 0)) DESC, c.id;
