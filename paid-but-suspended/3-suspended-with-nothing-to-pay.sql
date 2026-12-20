-- Overdue and suspended, but no open invoice for the service, so the client area offers nothing to pay.
-- Often the invoice was cancelled.
-- Read only. Run on a copy of the database.
SELECT h.id, h.userid, h.domain, h.nextduedate
FROM tblhosting h
WHERE h.domainstatus = 'Suspended' AND h.nextduedate > '1000-01-01' AND h.nextduedate < CURDATE()
  AND h.billingcycle NOT IN ('Free Account', 'One Time')
  AND NOT EXISTS (SELECT 1 FROM tblinvoiceitems ii JOIN tblinvoices i ON i.id = ii.invoiceid
                  WHERE ii.type = 'Hosting' AND ii.relid = h.id
                    AND i.status IN ('Unpaid', 'Payment Pending', 'Overdue'))
ORDER BY h.id;
