-- Referred services that look like the affiliate's own: same client account, same phone (last 10 digits) or same last login IP.
-- WHMCS pays no commission on the affiliate's own account, but a second account or a manual assignment gets past that.
-- An IP can be shared by an office or a mobile network: with nothing else in common, it is a weak lead.
-- Read only. Run on a copy of the database.
SELECT m.matched_on, m.affiliate_id, m.affiliate_client_id, m.referred_client_id, m.referral_id, m.service_id, m.domain, m.service_status,
       COALESCE(e.commission, 0) AS commission
FROM (
  SELECT CASE WHEN h.userid = a.clientid THEN 'same account'
              WHEN CHAR_LENGTH(REGEXP_REPLACE(ca.phonenumber, '[^0-9]', '')) >= 8
               AND RIGHT(REGEXP_REPLACE(ca.phonenumber, '[^0-9]', ''), 10) = RIGHT(REGEXP_REPLACE(cr.phonenumber, '[^0-9]', ''), 10) THEN 'phone'
              WHEN ca.ip <> '' AND ca.ip = cr.ip THEN 'ip' END AS matched_on,
         a.id AS affiliate_id, a.clientid AS affiliate_client_id, h.userid AS referred_client_id,
         aa.id AS referral_id, h.id AS service_id, h.domain, h.domainstatus AS service_status
  FROM tblaffiliatesaccounts aa
  JOIN tblaffiliates a ON a.id = aa.affiliateid
  JOIN tblhosting h ON h.id = aa.relid
  JOIN tblclients ca ON ca.id = a.clientid
  JOIN tblclients cr ON cr.id = h.userid
) m
LEFT JOIN (
  SELECT affaccid, SUM(amount) AS commission FROM (
    SELECT affaccid, amount FROM tblaffiliateshistory
    UNION ALL
    SELECT affaccid, amount FROM tblaffiliatespending
  ) x GROUP BY affaccid
) e ON e.affaccid = m.referral_id
WHERE m.matched_on IS NOT NULL
ORDER BY commission DESC, m.referral_id;
