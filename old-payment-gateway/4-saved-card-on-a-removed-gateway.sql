-- Cards and bank accounts saved through a payment gateway that is not active any more, so nothing can charge them.
-- other_saved counts what the same client has saved on a gateway that still works. 0 = ask them for a card before the next renewal.
-- Read only. Run on a copy of the database.
SELECT p.id AS pay_method_id, p.userid AS client_id, p.gateway_name AS gateway, p.payment_type, DATE(p.created_at) AS saved_on,
       (SELECT COUNT(*) FROM tblpaymethods o WHERE o.userid = p.userid AND o.deleted_at IS NULL
          AND (o.gateway_name = '' OR EXISTS (SELECT 1 FROM tblpaymentgateways g WHERE g.gateway = o.gateway_name AND g.setting = 'name'))) AS other_saved
FROM tblpaymethods p
JOIN tblclients c ON c.id = p.userid AND c.status <> 'Closed'
WHERE p.deleted_at IS NULL AND p.gateway_name <> ''
  AND NOT EXISTS (SELECT 1 FROM tblpaymentgateways g WHERE g.gateway = p.gateway_name AND g.setting = 'name')
ORDER BY other_saved, p.userid, p.id;
