-- Domains whose renewal the client paid at least a day ago while the expiry date is still the old one: money in, domain not renewed.
-- Status Expired = the client paid and lost the name anyway. An empty registrar = WHMCS has nobody to send the renewal to.
-- 300 days: a renewal adds a year or more to the expiry date, so a renewed domain is always further away than that.
-- Read only. Run on a copy of the database.
SELECT d.id, d.userid, d.domain, d.status, d.registrar, d.expirydate,
       COUNT(*) AS renewals_paid, MIN(i.id) AS first_invoice, MIN(i.datepaid) AS paid_on
FROM tbldomains d
JOIN tblinvoiceitems ii ON ii.type = 'Domain' AND ii.relid = d.id
JOIN tblinvoices i ON i.id = ii.invoiceid
WHERE i.status = 'Paid' AND ii.amount > 0
  AND i.datepaid < CURDATE() - INTERVAL 1 DAY
  AND d.status IN ('Active', 'Grace', 'Redemption', 'Expired')
  AND d.expirydate > '1000-01-01'
  AND d.expirydate < ii.duedate + INTERVAL 300 DAY
GROUP BY d.id, d.userid, d.domain, d.status, d.registrar, d.expirydate
ORDER BY d.expirydate, d.id;
