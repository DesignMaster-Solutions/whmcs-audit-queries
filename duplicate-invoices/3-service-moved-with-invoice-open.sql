-- Active or suspended services and add-ons whose next due date no longer matches the period on their open invoice:
-- the date was moved (by hand, upgrade or module) and the old invoice stayed open, so the next run bills again.
-- Read only. Run on a copy of the database.
SELECT 'service' AS kind, h.id, h.userid, h.nextduedate, ii.duedate AS invoiced_for, i.id AS invoice
FROM tblhosting h
JOIN tblinvoiceitems ii ON ii.relid = h.id AND ii.type = 'Hosting'
JOIN tblinvoices i ON i.id = ii.invoiceid
WHERE i.status = 'Unpaid'
  AND h.domainstatus IN ('Active', 'Suspended')
  AND ii.duedate > '2000-01-01'
  AND ii.duedate <> h.nextduedate
UNION ALL
SELECT 'addon', a.id, a.userid, a.nextduedate, ii.duedate, i.id
FROM tblhostingaddons a
JOIN tblinvoiceitems ii ON ii.relid = a.id AND ii.type = 'Addon'
JOIN tblinvoices i ON i.id = ii.invoiceid
WHERE i.status = 'Unpaid'
  AND a.status IN ('Active', 'Suspended')
  AND ii.duedate > '2000-01-01'
  AND ii.duedate <> a.nextduedate
ORDER BY kind, id;
