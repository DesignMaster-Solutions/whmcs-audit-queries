-- Charges WHMCS itself saw completed at the gateway, with a transaction ID that is on no transaction in WHMCS.
-- Read only. Run on a copy of the database.
SELECT h.id AS history_id, h.created_at, h.gateway, h.transaction_id, h.invoice_id, i.userid AS client_id,
       COALESCE(i.status, 'deleted') AS invoice_status, h.amount
FROM tbltransaction_history h
LEFT JOIN tblinvoices i ON i.id = h.invoice_id
WHERE h.completed = 1 AND h.transaction_id <> ''
  AND NOT EXISTS (SELECT 1 FROM tblaccounts a WHERE a.transid = h.transaction_id)
ORDER BY h.created_at DESC, h.id DESC;
