-- Paid, visible products and add-ons with Apply Tax off. Returns nothing when there is no tax rule at all.
SELECT 'product' AS kind, id, name FROM tblproducts
WHERE tax = 0 AND paytype <> 'free' AND hidden = 0 AND retired = 0
  AND EXISTS (SELECT 1 FROM tbltax)
UNION ALL
SELECT 'addon', id, name FROM tbladdons
WHERE tax = 0 AND hidden = 0
  AND LOWER(REPLACE(REPLACE(billingcycle, '-', ''), ' ', '')) NOT IN ('free', 'freeaccount')
  AND EXISTS (SELECT 1 FROM tbltax)
ORDER BY kind DESC, id;
