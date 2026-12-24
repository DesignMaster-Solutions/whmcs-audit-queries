-- One client paying for the same product twice on the same domain: a second order for something they already had.
-- One-time, free and 0.00 services are left out. www.example.com and example.com count as one site.
-- Read only. Run on a copy of the database.
SELECT client_id, site, product, COUNT(*) AS live_services, SUM(amount) AS billed_in_total, MAX(regdate) AS newest_since,
       GROUP_CONCAT(CONCAT('#', id, ' ', billingcycle, ' ', amount, ' due ', nextduedate) ORDER BY id SEPARATOR ', ') AS services
FROM (
  SELECT h.id, h.userid AS client_id, h.packageid, p.name AS product, h.amount, h.billingcycle, h.regdate, h.nextduedate,
         TRIM(LEADING 'www.' FROM LOWER(TRIM(h.domain))) AS site
  FROM tblhosting h
  JOIN tblproducts p ON p.id = h.packageid
  WHERE h.domainstatus IN ('Active', 'Suspended') AND h.domain <> ''
    AND h.amount > 0 AND h.billingcycle NOT IN ('Free Account', 'One Time')
) AS s
GROUP BY client_id, site, packageid, product
HAVING COUNT(*) > 1
ORDER BY newest_since DESC, client_id, site, product;
