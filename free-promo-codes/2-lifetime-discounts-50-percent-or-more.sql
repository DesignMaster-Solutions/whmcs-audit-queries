-- Recurring percentage codes of 50% or more with no end (recurfor = 0): every renewal, for as long as the service lives.
-- Read only. Run on a copy of the database.
SELECT id, code, value, uses, expirationdate
FROM tblpromotions
WHERE type = 'Percentage' AND recurring = 1 AND recurfor = 0 AND value >= 50 AND value < 100
  AND maxuses = 0
  AND (expirationdate IS NULL OR expirationdate < '1000-01-01' OR expirationdate >= CURDATE())
ORDER BY id;
