-- The same code was taken off more invoices of one service than its Recur For allows (one, when the code is not recurring).
-- Read only. Run on a copy of the database.
SELECT h.id AS service_id, h.userid, h.domainstatus, pr.code, CASE WHEN pr.recurring = 1 THEN pr.recurfor ELSE 1 END AS allowed,
       COUNT(DISTINCT x.invoiceid) AS used, MAX(x.invoiceid) AS last_discounted_invoice, -SUM(x.amount) AS total_discount
FROM tblinvoiceitems x
JOIN tblinvoices i ON i.id = x.invoiceid
JOIN tblhosting h ON h.id = x.relid
JOIN tblpromotions pr ON LOCATE(CONCAT(' ', pr.code, ' - '), x.description) > 0
WHERE x.type = 'PromoHosting' AND x.amount < 0 AND i.status <> 'Cancelled' AND (pr.recurring = 0 OR pr.recurfor > 0)
GROUP BY h.id, h.userid, h.domainstatus, pr.id, pr.code, pr.recurring, pr.recurfor
HAVING used > allowed
ORDER BY used DESC, h.id;
