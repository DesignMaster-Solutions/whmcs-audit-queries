-- Two client accounts paying for a plan of the same kind on the same domain: the site changed hands or the client signed up again,
-- and the old account is still billed. Same kind = same server module, or the same product group when there is no module.
-- Read only. Run on a copy of the database.
SELECT site, kind, COUNT(DISTINCT client_id) AS clients, MAX(regdate) AS newest_since,
       GROUP_CONCAT(CONCAT('client ', client_id, ' #', id, ' ', product, ' ', billingcycle, ' ', amount, ' due ', nextduedate) ORDER BY id SEPARATOR ', ') AS services
FROM (
  SELECT h.id, h.userid AS client_id, p.name AS product, h.amount, h.billingcycle, h.regdate, h.nextduedate,
         TRIM(LEADING 'www.' FROM LOWER(TRIM(h.domain))) AS site,
         CASE WHEN p.servertype <> '' THEN p.servertype ELSE CONCAT('group ', p.gid) END AS kind
  FROM tblhosting h
  JOIN tblproducts p ON p.id = h.packageid
  WHERE h.domainstatus IN ('Active', 'Suspended') AND h.domain <> ''
    AND h.amount > 0 AND h.billingcycle NOT IN ('Free Account', 'One Time')
) AS s
GROUP BY site, kind
HAVING COUNT(DISTINCT client_id) > 1
ORDER BY newest_since DESC, site, kind;
