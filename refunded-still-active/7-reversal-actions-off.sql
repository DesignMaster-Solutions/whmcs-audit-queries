-- Payment reversal actions that are switched off: with these off, a reversal leaves the invoice or the due date as if the client had paid.
-- Read only. Run on a copy of the database.
SELECT s.setting, s.label AS turn_on, COALESCE(c.value, 'not set') AS value_now
FROM (
  SELECT 'ReversalChangeInvoiceStatus' AS setting, 'Change Invoice Status' AS label
  UNION ALL SELECT 'ReversalChangeDueDates', 'Change Due Dates'
) s
LEFT JOIN tblconfiguration c ON c.setting = s.setting
WHERE COALESCE(c.value, '') NOT IN ('1', 'on')
ORDER BY s.setting;
