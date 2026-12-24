-- One client paying for two different plans of the same kind on the same domain: usually a new order where an upgrade was meant.
-- Same kind = same server module, or the same product group when the product has no module. Hosting next to SEO or e-mail is not listed.
-- Read only. Run on a copy of the database.
SELECT client_id, site, kind, COUNT(*) AS live_services, MAX(regdate) AS newest_since,
       GROUP_CONCAT(CONCAT('#', id, ' ', product, ' ', billingcycle, ' ', amount, ' due ', nextduedate) ORDER BY id SEPARATOR ', ') AS services
FROM (
  SELECT h.id, h.userid AS client_id, h.packageid, p.name AS product, h.amount, h.billingcycle, h.regdate, h.nextduedate,
         TRIM(LEADING 'www.' FROM LOWER(TRIM(h.domain))) AS site,
         CASE WHEN p.servertype <> '' THEN p.servertype ELSE CONCAT('group ', p.gid) END AS kind
  FROM tblhosting h
  JOIN tblproducts p ON p.id = h.packageid
  WHERE h.domainstatus IN ('Active', 'Suspended') AND h.domain <> ''
    AND h.amount > 0 AND h.billingcycle NOT IN ('Free Account', 'One Time')
) AS s
GROUP BY client_id, site, kind
HAVING COUNT(DISTINCT packageid) > 1
ORDER BY newest_since DESC, client_id, site, kind;
