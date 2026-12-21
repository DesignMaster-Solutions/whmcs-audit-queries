-- Active product add-ons billed under today's add-on price for their billing cycle, in the client's currency.
-- Read only. Run on a copy of the database.
SELECT a.id AS addon_service_id, a.hostingid AS service_id, a.userid, ad.name AS addon,
       a.billingcycle, cur.code AS currency, a.recurring AS billed_at,
       ELT(FIELD(a.billingcycle, 'Monthly', 'Quarterly', 'Semi-Annually', 'Annually', 'Biennially',
    'Triennially'), r.monthly, r.quarterly, r.semiannually, r.annually, r.biennially, r.triennially) AS price_today
FROM tblhostingaddons a
JOIN tblclients c ON c.id = a.userid
JOIN tblcurrencies cur ON cur.id = c.currency
JOIN tbladdons ad ON ad.id = a.addonid
JOIN tblpricing r ON r.type = 'addon' AND r.relid = a.addonid AND r.currency = c.currency
LEFT JOIN tblclientgroups g ON g.id = c.groupid
WHERE a.status = 'Active' AND COALESCE(g.discountpercent, 0) = 0
  AND a.recurring > 0 AND a.recurring < ELT(FIELD(a.billingcycle, 'Monthly', 'Quarterly', 'Semi-Annually', 'Annually', 'Biennially',
    'Triennially'), r.monthly, r.quarterly, r.semiannually, r.annually, r.biennially, r.triennially) - 0.01
ORDER BY ad.name, a.recurring, a.id;
