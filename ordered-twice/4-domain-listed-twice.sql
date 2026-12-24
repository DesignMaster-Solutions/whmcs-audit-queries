-- The same domain name on two live domain records that both renew: two renewal invoices for one registration.
-- Records set to Disable Auto Renew are left out. Read only. Run on a copy of the database.
SELECT LOWER(TRIM(d.domain)) AS domain_name, COUNT(*) AS live_records, COUNT(DISTINCT d.userid) AS clients,
       GROUP_CONCAT(CONCAT('client ', d.userid, ' #', d.id, ' ', d.status, ' ', COALESCE(NULLIF(d.registrar, ''), 'no registrar'), ' ',
                           d.recurringamount, ' due ', d.nextduedate) ORDER BY d.id SEPARATOR ', ') AS records
FROM tbldomains d
WHERE d.status IN ('Active', 'Grace', 'Redemption') AND d.donotrenew = 0
GROUP BY LOWER(TRIM(d.domain))
HAVING COUNT(*) > 1
ORDER BY domain_name;
