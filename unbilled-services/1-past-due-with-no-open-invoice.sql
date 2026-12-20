-- Active and past due, but no Unpaid or Payment Pending invoice for the item: nobody is asked to pay.
-- Usually the invoice was deleted or cancelled. WHMCS does not create a second invoice for a due date it already invoiced.
-- Read only. Run on a copy of the database.
SELECT 'service' AS kind, h.id, h.userid, h.domain AS item, h.nextduedate, h.amount
FROM tblhosting h
WHERE h.domainstatus = 'Active' AND h.amount > 0
  AND h.billingcycle NOT IN ('Free Account', 'One Time')
  AND h.nextduedate > '1000-01-01' AND h.nextduedate < CURDATE()
  AND NOT EXISTS (SELECT 1 FROM tblinvoiceitems ii JOIN tblinvoices i ON i.id = ii.invoiceid
                  WHERE ii.type = 'Hosting' AND ii.relid = h.id
                    AND i.status IN ('Unpaid', 'Payment Pending'))
UNION ALL
SELECT 'addon', a.id, a.userid, COALESCE(NULLIF(a.name, ''), ad.name), a.nextduedate, a.recurring
FROM tblhostingaddons a LEFT JOIN tbladdons ad ON ad.id = a.addonid
WHERE a.status = 'Active' AND a.recurring > 0
  AND a.billingcycle NOT IN ('Free', 'Free Account', 'One Time', 'onetime')
  AND a.nextduedate > '1000-01-01' AND a.nextduedate < CURDATE()
  AND NOT EXISTS (SELECT 1 FROM tblinvoiceitems ii JOIN tblinvoices i ON i.id = ii.invoiceid
                  WHERE ii.type = 'Addon' AND ii.relid = a.id
                    AND i.status IN ('Unpaid', 'Payment Pending'))
UNION ALL
SELECT 'domain', d.id, d.userid, d.domain, d.nextduedate, d.recurringamount
FROM tbldomains d
WHERE d.status = 'Active' AND d.donotrenew = 0 AND d.recurringamount > 0
  AND d.nextduedate > '1000-01-01' AND d.nextduedate < CURDATE()
  AND NOT EXISTS (SELECT 1 FROM tblinvoiceitems ii JOIN tblinvoices i ON i.id = ii.invoiceid
                  WHERE ii.type IN ('Domain', 'DomainRegister', 'DomainRenew', 'DomainTransfer')
                    AND ii.relid = d.id AND i.status IN ('Unpaid', 'Payment Pending'))
ORDER BY kind, id;
