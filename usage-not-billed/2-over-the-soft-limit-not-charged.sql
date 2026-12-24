-- Overages Billing is on, the account is over the soft limit, and no invoice of this client has an overage line for the domain in the last 45 days.
-- disk_over and bandwidth_over are in the unit set on the product. A client who went over this month is listed too: WHMCS charges on the last day.
-- Read only. Run on a copy of the database.
SELECT s.service_id, s.client_id, s.domain, s.product,
       ROUND(GREATEST(s.disk_used - s.disk_soft_limit, 0), 1) AS disk_over, s.disk_unit, s.disk_price,
       ROUND(GREATEST(s.bw_used - s.bw_soft_limit, 0), 1) AS bandwidth_over, s.bw_unit, s.bw_price
FROM (
  SELECT u.*,
         u.diskusage / CASE u.disk_unit WHEN 'TB' THEN 1048576 WHEN 'GB' THEN 1024 ELSE 1 END AS disk_used,
         u.bwusage / CASE u.bw_unit WHEN 'TB' THEN 1048576 WHEN 'GB' THEN 1024 ELSE 1 END AS bw_used
  FROM (
    SELECT h.id AS service_id, h.userid AS client_id, h.domain, p.name AS product, h.diskusage, h.bwusage,
           p.overagesdisklimit AS disk_soft_limit, p.overagesbwlimit AS bw_soft_limit,
           p.overagesdiskprice AS disk_price, p.overagesbwprice AS bw_price,
           SUBSTRING_INDEX(SUBSTRING_INDEX(p.overagesenabled, ',', 2), ',', -1) AS disk_unit,
           SUBSTRING_INDEX(p.overagesenabled, ',', -1) AS bw_unit
    FROM tblhosting h
    JOIN tblproducts p ON p.id = h.packageid
    WHERE h.domainstatus = 'Active' AND p.overagesenabled LIKE '1%'
  ) u
) s
WHERE ((s.disk_price > 0 AND s.disk_used > s.disk_soft_limit) OR (s.bw_price > 0 AND s.bw_used > s.bw_soft_limit))
  AND NOT EXISTS (SELECT 1 FROM tblinvoiceitems ii JOIN tblinvoices i ON i.id = ii.invoiceid
                  WHERE i.userid = s.client_id AND i.date >= CURDATE() - INTERVAL 45 DAY
                    AND ii.description LIKE '%Overage%' AND LOCATE(s.domain, ii.description) > 0)
ORDER BY s.service_id;
