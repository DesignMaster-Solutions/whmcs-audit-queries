-- Add-ons with a 0.00 billing cycle and no setup fee, one row per currency. An add-on on one cycle is checked only on that cycle; Recurring is checked on all six.
SELECT a.id, a.name, c.code AS currency, a.hidden,
       CONCAT_WS(' ',
         IF(a.cycle IN ('monthly', 'onetime', 'any') AND pr.monthly = 0 AND pr.msetupfee <= 0, a.cycle, NULL),
         IF(a.cycle IN ('quarterly', 'any') AND pr.quarterly = 0 AND pr.qsetupfee <= 0, 'quarterly', NULL),
         IF(a.cycle IN ('semiannually', 'any') AND pr.semiannually = 0 AND pr.ssetupfee <= 0, 'semiannually', NULL),
         IF(a.cycle IN ('annually', 'any') AND pr.annually = 0 AND pr.asetupfee <= 0, 'annually', NULL),
         IF(a.cycle IN ('biennially', 'any') AND pr.biennially = 0 AND pr.bsetupfee <= 0, 'biennially', NULL),
         IF(a.cycle IN ('triennially', 'any') AND pr.triennially = 0 AND pr.tsetupfee <= 0, 'triennially', NULL)) AS free_cycles
FROM (SELECT id, name, hidden,
             IF(LOWER(REPLACE(REPLACE(billingcycle, '-', ''), ' ', '')) IN
                ('monthly', 'quarterly', 'semiannually', 'annually', 'biennially', 'triennially', 'onetime'),
                LOWER(REPLACE(REPLACE(billingcycle, '-', ''), ' ', '')), 'any') AS cycle
      FROM tbladdons
      WHERE retired = 0
        AND LOWER(REPLACE(REPLACE(billingcycle, '-', ''), ' ', '')) NOT IN ('free', 'freeaccount')) a
JOIN tblpricing pr ON pr.type = 'addon' AND pr.relid = a.id
JOIN tblcurrencies c ON c.id = pr.currency
HAVING free_cycles <> ''
ORDER BY a.hidden, a.id;
