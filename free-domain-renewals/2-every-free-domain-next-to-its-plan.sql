-- Every active domain at 0.00 next to the services on the same name, healthy ones included, so you can see why a domain lost its cover:
-- a cancelled service, a billing cycle missing from the payment terms, an extension missing from the list, or freedomain empty or "once".
-- service_id NULL = the client has no service on that domain at all. Read only. Run on a copy of the database.
SELECT d.id AS domain_id, d.domain, h.id AS service_id, h.domainstatus AS service_status, h.billingcycle,
       p.name AS product, p.freedomain, p.freedomainpaymentterms, p.freedomaintlds
FROM tbldomains d
LEFT JOIN tblhosting h ON h.userid = d.userid AND LOWER(TRIM(h.domain)) = LOWER(TRIM(d.domain))
LEFT JOIN tblproducts p ON p.id = h.packageid
WHERE d.status = 'Active' AND d.recurringamount = 0 AND d.donotrenew = 0
ORDER BY d.id, h.id;
