-- Active domains whose next due date changed after the renewal invoice was created (renewed at the registrar,
-- synced, or edited by hand) while that invoice is still unpaid. Read only. Run on a copy of the database.
SELECT d.id AS domain_id, d.domain, d.userid, d.nextduedate, ii.duedate AS invoiced_for, i.id AS invoice
FROM tbldomains d
JOIN tblinvoiceitems ii ON ii.relid = d.id AND ii.type IN ('Domain', 'DomainRenew')
JOIN tblinvoices i ON i.id = ii.invoiceid
WHERE i.status = 'Unpaid'
  AND d.status = 'Active'
  AND ii.duedate > '2000-01-01'
  AND ii.duedate <> d.nextduedate
ORDER BY d.id;
