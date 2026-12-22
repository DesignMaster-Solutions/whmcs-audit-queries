-- Overdue invoices on a card gateway although the client has a card that has not expired, or a bank account: the charge was declined or never tried.
-- last_attempt = the last time WHMCS tried the card. NULL = it never tried.
-- Clients with automatic card charges turned off are in query 3. Read only. Run on a copy of the database.
SELECT i.id AS invoice, i.userid, i.paymentmethod, i.duedate, i.total,
       CASE WHEN i.last_capture_attempt > '1971-01-01' THEN i.last_capture_attempt END AS last_attempt
FROM tblinvoices i
JOIN tblpaymentgateways g ON g.gateway = i.paymentmethod AND g.setting = 'type' AND g.value = 'CC'
JOIN tblclients c ON c.id = i.userid AND c.disableautocc = 0
WHERE i.status = 'Unpaid' AND i.total > 0 AND i.duedate < CURDATE()
  AND EXISTS (
    SELECT 1 FROM tblpaymethods p LEFT JOIN tblcreditcards k ON k.pay_method_id = p.id
    WHERE p.userid = i.userid AND p.deleted_at IS NULL
      AND COALESCE(p.gateway_name, '') IN ('', i.paymentmethod)
      AND (k.expiry_date IS NULL OR k.expiry_date < '1971-01-01' OR k.expiry_date >= CURDATE()))
ORDER BY i.duedate, i.id;
