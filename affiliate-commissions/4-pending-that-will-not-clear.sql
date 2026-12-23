-- Pending commissions the affiliate can see and will not receive as things stand. WHMCS pays a commission only if the service
-- is Active on the clearing date and removes it otherwise. past the clearing date = the daily cron did not process it.
-- Read only. Run on a copy of the database.
SELECT p.id AS pending_id, p.clearingdate, p.amount, aa.affiliateid AS affiliate_id, p.affaccid AS referral_id,
       aa.relid AS service_id, h.domain, h.domainstatus AS service_status,
       CASE WHEN h.id IS NULL THEN 'service or referral deleted'
            WHEN h.domainstatus <> 'Active' THEN 'service not active'
            ELSE 'past the clearing date' END AS reason
FROM tblaffiliatespending p
LEFT JOIN tblaffiliatesaccounts aa ON aa.id = p.affaccid
LEFT JOIN tblhosting h ON h.id = aa.relid
WHERE h.id IS NULL OR h.domainstatus <> 'Active' OR p.clearingdate < CURDATE() - INTERVAL 1 DAY
ORDER BY p.clearingdate, p.id;
