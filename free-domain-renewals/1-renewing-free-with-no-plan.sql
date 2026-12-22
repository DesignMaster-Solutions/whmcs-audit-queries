-- Active domains renewing at 0.00 that no active plan gives free. The registrar still charges you every year and WHMCS bills the client nothing.
-- Covered = the same client has an Active service on that domain whose product has Free Domain on (renews free, not "once"),
-- for the service's billing cycle and the domain's extension. price_today is your renewal price for the same term in the client's currency.
-- Read only. Run on a copy of the database.
SELECT d.id AS domain_id, d.userid AS client_id, d.domain, d.nextduedate, d.registrationperiod AS years,
       ELT(d.registrationperiod, r.msetupfee, r.qsetupfee, r.ssetupfee, r.asetupfee, r.bsetupfee) AS price_today,
       (SELECT COUNT(*) FROM tblhosting s
        WHERE s.userid = d.userid AND s.domainstatus = 'Active' AND LOWER(TRIM(s.domain)) = LOWER(TRIM(d.domain))) AS active_services
FROM tbldomains d
JOIN tblclients c ON c.id = d.userid
LEFT JOIN tbldomainpricing t ON t.extension = SUBSTRING(d.domain, LOCATE('.', d.domain))
LEFT JOIN tblpricing r ON r.type = 'domainrenew' AND r.relid = t.id AND r.currency = c.currency AND r.tsetupfee = 0
WHERE d.status = 'Active' AND d.donotrenew = 0 AND d.promoid = 0 AND d.recurringamount = 0
  AND COALESCE(ELT(d.registrationperiod, r.msetupfee, r.qsetupfee, r.ssetupfee, r.asetupfee, r.bsetupfee), -1) <> 0
  AND NOT EXISTS (
    SELECT 1 FROM tblhosting h
    JOIN tblproducts p ON p.id = h.packageid
    WHERE h.userid = d.userid AND LOWER(TRIM(h.domain)) = LOWER(TRIM(d.domain))
      AND h.domainstatus = 'Active' AND p.freedomain = 'on'
      AND FIND_IN_SET(LOWER(REPLACE(REPLACE(h.billingcycle, '-', ''), ' ', '')), LOWER(REPLACE(p.freedomainpaymentterms, ' ', '')))
      AND FIND_IN_SET(LOWER(SUBSTRING(d.domain, LOCATE('.', d.domain))), LOWER(REPLACE(p.freedomaintlds, ' ', ''))))
ORDER BY d.nextduedate, d.id;
