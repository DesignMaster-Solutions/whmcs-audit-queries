-- Services the client paid for at least a day ago that are still Pending: money in, nothing delivered.
-- setup_rule is the product's automation setting: payment or order = WHMCS should have created it (look for an error in query 4),
-- on = waits for you to accept the order, empty = never created automatically.
-- Read only. Run on a copy of the database.
SELECT h.id, h.userid, h.domain, p.name AS product, p.autosetup AS setup_rule,
       h.orderid AS order_id, o.status AS order_status, MIN(i.id) AS invoice_id, MIN(i.datepaid) AS paid_on
FROM tblhosting h
JOIN tblinvoiceitems ii ON ii.type = 'Hosting' AND ii.relid = h.id
JOIN tblinvoices i ON i.id = ii.invoiceid
LEFT JOIN tblproducts p ON p.id = h.packageid
LEFT JOIN tblorders o ON o.id = h.orderid
WHERE h.domainstatus = 'Pending' AND i.status = 'Paid' AND ii.amount > 0
  AND i.datepaid < CURDATE() - INTERVAL 1 DAY
GROUP BY h.id, h.userid, h.domain, p.name, p.autosetup, h.orderid, o.status
ORDER BY paid_on, h.id;
