-- Sold, but never renewable. Registration is on and every renewal term is off or missing, so the client cannot renew and the domain lapses.
SELECT t.extension, c.code AS currency, r.msetupfee AS register_1y
FROM tbldomainpricing t
JOIN tblpricing r ON r.type = 'domainregister' AND r.relid = t.id AND r.tsetupfee = 0
JOIN tblcurrencies c ON c.id = r.currency
LEFT JOIN tblpricing n ON n.type = 'domainrenew' AND n.relid = t.id AND n.currency = r.currency AND n.tsetupfee = 0
WHERE r.msetupfee >= 0
  AND (n.id IS NULL OR (n.msetupfee < 0
       AND GREATEST(n.qsetupfee, n.ssetupfee, n.asetupfee, n.bsetupfee, n.monthly,
                    n.quarterly, n.semiannually, n.annually, n.biennially) <= 0))
ORDER BY t.extension, c.code;
