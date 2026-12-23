-- The other way round: a recurring code was put on the service by hand, the recurring amount was not recalculated, and the client still pays full price.
-- Services with configurable options are left out: options add to the price, so the comparison would not hold.
-- Read only. Run on a copy of the database.
SELECT h.id AS service_id, h.userid, p.name AS product, h.billingcycle, h.nextduedate, pr.code, pr.type, pr.value, h.amount AS billed_now,
       CAST(ELT(FIELD(h.billingcycle, 'Monthly', 'Quarterly', 'Semi-Annually', 'Annually', 'Biennially', 'Triennially'),
         r.monthly, r.quarterly, r.semiannually, r.annually, r.biennially, r.triennially) AS DECIMAL(16,2)) * GREATEST(h.qty, 1) AS list_price
FROM tblhosting h
JOIN tblclients c ON c.id = h.userid
JOIN tblproducts p ON p.id = h.packageid
JOIN tblpricing r ON r.type = 'product' AND r.relid = h.packageid AND r.currency = c.currency
JOIN tblpromotions pr ON pr.id = h.promoid
WHERE h.domainstatus IN ('Active', 'Suspended') AND h.amount > 0
  AND pr.recurring = 1 AND pr.type IN ('Percentage', 'Fixed Amount') AND pr.value > 0
  AND FIND_IN_SET(h.packageid, pr.appliesto) > 0 AND (pr.cycles = '' OR FIND_IN_SET(h.billingcycle, pr.cycles) > 0)
  AND (pr.recurfor = 0 OR pr.recurfor > (
    SELECT COUNT(DISTINCT x.invoiceid) FROM tblinvoiceitems x JOIN tblinvoices i ON i.id = x.invoiceid
    WHERE x.type = 'PromoHosting' AND x.relid = h.id AND i.status <> 'Cancelled'))
  AND NOT EXISTS (SELECT 1 FROM tblhostingconfigoptions o WHERE o.relid = h.id)
  AND h.amount >= CAST(ELT(FIELD(h.billingcycle, 'Monthly', 'Quarterly', 'Semi-Annually', 'Annually', 'Biennially', 'Triennially'),
        r.monthly, r.quarterly, r.semiannually, r.annually, r.biennially, r.triennially) AS DECIMAL(16,2)) * GREATEST(h.qty, 1) - 0.01
ORDER BY h.nextduedate, h.id;
