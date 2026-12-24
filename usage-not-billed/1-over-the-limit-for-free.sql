-- Accounts over the disk or bandwidth of their plan, on a product that charges for neither overages nor disk and bandwidth metrics.
-- Usage and limits are in MB, as WHMCS reads them from the server. A limit of 0 is unlimited and is left out.
-- Read only. Run on a copy of the database.
SELECT h.id AS service_id, h.userid AS client_id, h.domain, p.name AS product,
       h.diskusage AS disk_mb, h.disklimit AS disk_limit_mb, h.bwusage AS bandwidth_mb, h.bwlimit AS bandwidth_limit_mb,
       h.lastupdate AS read_at
FROM tblhosting h
JOIN tblproducts p ON p.id = h.packageid
WHERE h.domainstatus = 'Active'
  AND ((h.disklimit > 0 AND h.diskusage > h.disklimit) OR (h.bwlimit > 0 AND h.bwusage > h.bwlimit))
  AND p.overagesenabled NOT LIKE '1%'
  AND NOT EXISTS (SELECT 1 FROM tblusage_items m WHERE m.rel_id = p.id AND m.rel_type NOT LIKE '%Addon%'
                  AND m.metric IN ('diskusage', 'bandwidthusage') AND m.is_hidden = 0 AND m.deleted_at IS NULL)
ORDER BY h.diskusage - h.disklimit DESC, h.id;
