-- Unpaid invoices set to a payment gateway that is not active any more, or to none at all.
-- A gateway counts as active while tblpaymentgateways holds its name.
-- Read only. Run on a copy of the database.
SELECT i.id AS invoice_id, i.userid AS client_id, i.duedate, i.total, i.paymentmethod AS gateway
FROM tblinvoices i
WHERE i.status = 'Unpaid' AND i.total > 0
  AND NOT EXISTS (SELECT 1 FROM tblpaymentgateways g WHERE g.gateway = i.paymentmethod AND g.setting = 'name')
ORDER BY i.duedate, i.id;
