-- Domains the client paid to register or transfer that are not Active yet. Until the registrar confirms, anyone can still take a new name.
-- Pending = never sent to the registrar. Pending Registration = sent, not confirmed. Both show up a day after the payment.
-- Pending Transfer shows up only after 7 days, because a normal transfer takes about that long.
-- Read only. Run on a copy of the database.
SELECT d.id, d.userid, d.domain, d.type, d.status, d.registrar,
       MIN(i.id) AS invoice_id, MIN(i.datepaid) AS paid_on
FROM tbldomains d
JOIN tblinvoiceitems ii ON ii.type IN ('DomainRegister', 'DomainTransfer') AND ii.relid = d.id
JOIN tblinvoices i ON i.id = ii.invoiceid
WHERE i.status = 'Paid' AND ii.amount > 0
  AND ((d.status IN ('Pending', 'Pending Registration') AND i.datepaid < CURDATE() - INTERVAL 1 DAY)
    OR (d.status = 'Pending Transfer' AND i.datepaid < CURDATE() - INTERVAL 7 DAY))
GROUP BY d.id, d.userid, d.domain, d.type, d.status, d.registrar
ORDER BY paid_on, d.id;
