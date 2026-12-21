-- Billing cycles sold in the default currency that are disabled (off_here) or 0.00 (free_here) in another currency.
-- One-time products use only the Monthly column, so the other cycles are not compared for them.
-- Read only. Run on a copy of the database.
SELECT p.id, p.name, cur.code AS currency,
       CONCAT_WS(', ',
         IF(d.monthly >= 0 AND o.monthly < 0, 'Monthly', NULL),
         IF(p.paytype = 'recurring' AND d.quarterly >= 0 AND o.quarterly < 0, 'Quarterly', NULL),
         IF(p.paytype = 'recurring' AND d.semiannually >= 0 AND o.semiannually < 0, 'Semi-Annually', NULL),
         IF(p.paytype = 'recurring' AND d.annually >= 0 AND o.annually < 0, 'Annually', NULL),
         IF(p.paytype = 'recurring' AND d.biennially >= 0 AND o.biennially < 0, 'Biennially', NULL),
         IF(p.paytype = 'recurring' AND d.triennially >= 0 AND o.triennially < 0, 'Triennially', NULL)) AS off_here,
       CONCAT_WS(', ',
         IF(d.monthly > 0 AND o.monthly = 0, 'Monthly', NULL),
         IF(p.paytype = 'recurring' AND d.quarterly > 0 AND o.quarterly = 0, 'Quarterly', NULL),
         IF(p.paytype = 'recurring' AND d.semiannually > 0 AND o.semiannually = 0, 'Semi-Annually', NULL),
         IF(p.paytype = 'recurring' AND d.annually > 0 AND o.annually = 0, 'Annually', NULL),
         IF(p.paytype = 'recurring' AND d.biennially > 0 AND o.biennially = 0, 'Biennially', NULL),
         IF(p.paytype = 'recurring' AND d.triennially > 0 AND o.triennially = 0, 'Triennially', NULL)) AS free_here
FROM tblproducts p
JOIN tblcurrencies dc ON dc.`default` = 1
JOIN tblpricing d ON d.type = 'product' AND d.relid = p.id AND d.currency = dc.id
JOIN tblpricing o ON o.type = 'product' AND o.relid = p.id AND o.currency <> dc.id
JOIN tblcurrencies cur ON cur.id = o.currency
WHERE p.retired = 0 AND p.paytype <> 'free'
HAVING off_here <> '' OR free_here <> ''
ORDER BY currency, p.name;
