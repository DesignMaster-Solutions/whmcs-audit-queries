-- Two accounts side by side before you merge them: credit, services, domains, open invoices, saved cards and open tickets.
-- Put your own two client IDs on the first line. Keep the account that holds most of it. Read only. Run on a copy of the database.
SET @keep = 101, @remove = 102;
SELECT IF(c.id = @keep, 'keep', 'remove') AS plan, c.id, c.status, cur.code AS currency, c.credit, c.datecreated,
       (SELECT COUNT(*) FROM tblhosting h WHERE h.userid = c.id
          AND h.domainstatus IN ('Active', 'Suspended')) AS services,
       (SELECT COUNT(*) FROM tbldomains d WHERE d.userid = c.id
          AND d.status NOT IN ('Expired', 'Transferred Away', 'Cancelled', 'Fraud')) AS domains,
       (SELECT COUNT(*) FROM tblinvoices i WHERE i.userid = c.id AND i.status = 'Unpaid') AS unpaid_invoices,
       (SELECT COALESCE(SUM(i.total), 0) FROM tblinvoices i WHERE i.userid = c.id
          AND i.status = 'Unpaid') AS unpaid_total,
       (SELECT COUNT(*) FROM tblpaymethods p WHERE p.userid = c.id AND p.deleted_at IS NULL) AS saved_pay_methods,
       (SELECT COUNT(*) FROM tbltickets t WHERE t.userid = c.id AND t.status <> 'Closed') AS open_tickets
FROM tblclients c
JOIN tblcurrencies cur ON cur.id = c.currency
WHERE c.id IN (@keep, @remove)
ORDER BY c.id = @keep DESC;
