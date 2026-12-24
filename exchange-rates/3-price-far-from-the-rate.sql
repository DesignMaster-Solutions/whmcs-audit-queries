-- Prices in a second currency more than 10% away from the default currency price at the rate WHMCS holds now.
-- percent_off below zero = you charge clients in that currency less than the others.
-- Domains are compared on the 1-year price. Retired items, free prices and disabled cycles are left out.
-- Read only. Run on a copy of the database.
SELECT x.item_type, x.item_id, x.name, x.cycle, x.currency, x.price, ROUND(x.expected, 2) AS price_at_rate,
  ROUND((x.price / x.expected - 1) * 100) AS percent_off
FROM (
  SELECT r.type AS item_type, r.relid AS item_id, COALESCE(p.name, a.name, o.optionname, t.extension) AS name, cy.cycle, cur.code AS currency,
    CASE cy.cycle WHEN 'Monthly' THEN r.monthly WHEN 'Quarterly' THEN r.quarterly WHEN 'Semi-Annually' THEN r.semiannually
      WHEN 'Annually' THEN r.annually WHEN 'Biennially' THEN r.biennially WHEN 'Triennially' THEN r.triennially ELSE r.msetupfee END AS price,
    CASE cy.cycle WHEN 'Monthly' THEN d.monthly WHEN 'Quarterly' THEN d.quarterly WHEN 'Semi-Annually' THEN d.semiannually
      WHEN 'Annually' THEN d.annually WHEN 'Biennially' THEN d.biennially WHEN 'Triennially' THEN d.triennially ELSE d.msetupfee END * cur.rate AS expected
  FROM tblpricing r
  JOIN tblcurrencies cur ON cur.id = r.currency AND cur.`default` = 0 AND cur.rate > 0 AND cur.rate <> 1
  JOIN tblcurrencies base ON base.`default` = 1
  JOIN tblpricing d ON d.type = r.type AND d.relid = r.relid AND d.currency = base.id
    AND (r.type NOT LIKE 'domain%' OR d.tsetupfee = r.tsetupfee) -- on domains this column is the client group
  JOIN (SELECT 'Monthly' AS cycle UNION ALL SELECT 'Quarterly' UNION ALL SELECT 'Semi-Annually' UNION ALL SELECT 'Annually'
    UNION ALL SELECT 'Biennially' UNION ALL SELECT 'Triennially' UNION ALL SELECT '1 year') cy
    ON (cy.cycle = '1 year') = (r.type LIKE 'domain%')
  LEFT JOIN tblproducts p ON r.type = 'product' AND p.id = r.relid AND p.retired = 0 AND (p.paytype = 'recurring' OR (p.paytype = 'onetime' AND cy.cycle = 'Monthly'))
  LEFT JOIN tbladdons a ON r.type = 'addon' AND a.id = r.relid AND a.retired = 0
  LEFT JOIN tblproductconfigoptionssub o ON r.type = 'configoptions' AND o.id = r.relid AND o.hidden = 0
  LEFT JOIN tbldomainpricing t ON r.type IN ('domainregister', 'domaintransfer', 'domainrenew') AND t.id = r.relid
) x
WHERE x.name IS NOT NULL AND x.price > 0 AND x.expected > 0
  AND ABS(x.price - x.expected) > x.expected * 0.1 AND ABS(x.price - x.expected) > 0.02
ORDER BY x.currency, x.item_type, x.name, x.item_id, x.cycle;
