-- Products with a 0.00 billing cycle and no setup fee, one row per currency. Disabled cycles (-1.00) and products set to Free are left out; hidden = 1 still sells through a direct link.
SELECT p.id, p.name, c.code AS currency, p.hidden,
       CONCAT_WS(' ',
         IF(pr.monthly = 0 AND pr.msetupfee <= 0, IF(p.paytype = 'onetime', 'onetime', 'monthly'), NULL),
         IF(p.paytype <> 'onetime' AND pr.quarterly = 0 AND pr.qsetupfee <= 0, 'quarterly', NULL),
         IF(p.paytype <> 'onetime' AND pr.semiannually = 0 AND pr.ssetupfee <= 0, 'semiannually', NULL),
         IF(p.paytype <> 'onetime' AND pr.annually = 0 AND pr.asetupfee <= 0, 'annually', NULL),
         IF(p.paytype <> 'onetime' AND pr.biennially = 0 AND pr.bsetupfee <= 0, 'biennially', NULL),
         IF(p.paytype <> 'onetime' AND pr.triennially = 0 AND pr.tsetupfee <= 0, 'triennially', NULL)) AS free_cycles
FROM tblproducts p
JOIN tblpricing pr ON pr.type = 'product' AND pr.relid = p.id
JOIN tblcurrencies c ON c.id = pr.currency
WHERE p.paytype <> 'free' AND p.retired = 0
HAVING free_cycles <> ''
ORDER BY p.hidden, p.id;
