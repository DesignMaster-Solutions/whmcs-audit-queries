-- Credit a mass payment gave the client for one invoice and that never went onto that invoice. It is still on the balance.
-- WHMCS writes "Mass Invoice Payment Credit for Invoice #N" and right after it the line that spends it on the same invoice
-- ("Credit Applied to Invoice #N", or "Fund Credit Note ... for Invoice #N" in WHMCS 9).
-- not_applied is capped at today's balance, so credit already spent elsewhere is not listed. Read only. Run on a copy of the database.
SELECT s.client_id, s.invoice_id, COALESCE(i.status, 'Deleted') AS invoice_status, s.credited, s.applied, c.credit AS balance_now,
       LEAST(s.credited - s.applied, c.credit) AS not_applied
FROM (
  SELECT clientid AS client_id, CAST(SUBSTRING_INDEX(SUBSTRING_INDEX(description, '#', -1), ' ', 1) AS UNSIGNED) AS invoice_id,
         SUM(CASE WHEN description LIKE 'Mass Invoice Payment Credit%' THEN amount ELSE 0 END) AS credited,
         SUM(CASE WHEN description LIKE 'Mass Invoice Payment Credit%' THEN 0 ELSE -amount END) AS applied
  FROM tblcredit
  WHERE description LIKE 'Mass Invoice Payment Credit for Invoice #%'
     OR description LIKE 'Credit Applied to Invoice #%'
     OR description LIKE 'Fund Credit Note % for Invoice #%'
  GROUP BY clientid, invoice_id
) AS s
JOIN tblclients c ON c.id = s.client_id
LEFT JOIN tblinvoices i ON i.id = s.invoice_id
WHERE LEAST(s.credited - s.applied, c.credit) > 0.01
ORDER BY not_applied DESC, s.invoice_id;
