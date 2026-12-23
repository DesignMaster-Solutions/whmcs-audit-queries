-- Active SSL certificates with a Completed order whose site showed something else the last time WHMCS looked:
-- no valid certificate, one that has expired since, or a free one (Let's Encrypt, cPanel, Google Trust Services, Cloudflare, ZeroSSL).
-- WHMCS looks once a day (Domains > SSL Monitoring). last_checked tells you how old the answer is.
-- Read only. Run on a copy of the database.
SELECT s.id AS ssl_order_id, h.userid AS client_id, h.id AS service_id, NULLIF(s.addon_id, 0) AS addon_id,
       CASE WHEN s.addon_id > 0 THEN COALESCE(NULLIF(ha.name, ''), a.name) ELSE p.name END AS product, h.domain,
       CASE WHEN t.active = 0 THEN 'no valid certificate' WHEN t.expiry_date < NOW() THEN 'expired since the last check' ELSE 'free certificate' END AS site_shows,
       t.issuer_org, DATE(t.expiry_date) AS expires, DATE(t.last_synced_date) AS last_checked
FROM tblsslorders s
JOIN tblhosting h ON h.id = s.serviceid
LEFT JOIN tblproducts p ON p.id = h.packageid
LEFT JOIN tblhostingaddons ha ON ha.id = s.addon_id
LEFT JOIN tbladdons a ON a.id = ha.addonid
JOIN tblsslstatus t ON t.domain_name = h.domain AND t.user_id = h.userid
WHERE s.status = 'Completed'
  AND CASE WHEN s.addon_id > 0 THEN ha.status ELSE h.domainstatus END = 'Active'
  AND NOT EXISTS (SELECT 1 FROM tblsslorders n WHERE n.serviceid = s.serviceid AND n.addon_id = s.addon_id AND n.id > s.id)
  AND NOT EXISTS (SELECT 1 FROM tblsslstatus n WHERE n.domain_name = t.domain_name AND n.user_id = t.user_id AND n.id > t.id)
  AND (t.active = 0 OR t.expiry_date < NOW() OR t.issuer_org LIKE 'Let%s Encrypt%' OR t.issuer_org LIKE 'cPanel%'
    OR t.issuer_org LIKE 'Google Trust%' OR t.issuer_org LIKE '%Cloudflare%' OR t.issuer_org LIKE 'ZeroSSL%')
ORDER BY s.id;
