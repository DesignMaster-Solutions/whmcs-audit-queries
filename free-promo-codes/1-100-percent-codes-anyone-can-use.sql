-- Percentage codes at 100% or more with no use limit and no end date in the past: anyone who finds the code orders free.
-- A far-off end date counts as no limit. A code with products in `requires` only works next to one of them: check their prices.
-- Read only. Run on a copy of the database.
SELECT id, code, recurring, recurfor, uses, expirationdate, requires
FROM tblpromotions
WHERE type = 'Percentage' AND value >= 100 AND maxuses = 0
  AND (expirationdate IS NULL OR expirationdate < '1000-01-01' OR expirationdate >= CURDATE())
ORDER BY id;
