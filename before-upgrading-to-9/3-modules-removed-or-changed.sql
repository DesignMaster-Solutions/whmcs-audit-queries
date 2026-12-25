-- Active modules that WHMCS 8.13, 9.0 or 9.1 removed, or that need something new from you to keep working after the update.
-- in_use = active and suspended services, add-ons and domains plus unpaid invoices on that gateway, services on that server module, or notification rules.
-- A removed module is listed on any version. One that only needs a new setting is listed until you are on the version that asks for it.
-- Read only. Run on a copy of the database.
SELECT m.kind, m.name, m.module, m.version AS changed_in, m.what_to_do,
       CASE m.kind
         WHEN 'gateway' THEN (SELECT COUNT(*) FROM tblhosting h WHERE h.paymentmethod = m.module AND h.domainstatus IN ('Active', 'Suspended'))
           + (SELECT COUNT(*) FROM tblhostingaddons a WHERE a.paymentmethod = m.module AND a.status IN ('Active', 'Suspended'))
           + (SELECT COUNT(*) FROM tbldomains d WHERE d.paymentmethod = m.module AND d.status = 'Active')
           + (SELECT COUNT(*) FROM tblinvoices i WHERE i.paymentmethod = m.module AND i.status = 'Unpaid')
         WHEN 'server' THEN (SELECT COUNT(*) FROM tblhosting h JOIN tblproducts p ON p.id = h.packageid WHERE p.servertype = m.module AND h.domainstatus IN ('Active', 'Suspended'))
         ELSE (SELECT COUNT(*) FROM tblnotificationrules r WHERE r.provider = m.module AND r.active = 1)
       END AS in_use
FROM (
  SELECT 'gateway' AS kind, 'PayPal Basic' AS name, 'paypal' AS module, '9.1' AS version, 9001 AS branch, 1 AS removed, 'Move to PayPal Payments' AS what_to_do
  UNION ALL SELECT 'gateway', 'PayPal Checkout', 'paypalcheckout', '9.1', 9001, 1, 'Move to PayPal Payments'
  UNION ALL SELECT 'gateway', 'TrustCommerce', 'trustcommerce', '9.0', 9000, 1, 'Move clients to another gateway'
  UNION ALL SELECT 'gateway', 'CashU', 'cashu', '9.0', 9000, 1, 'Move clients to another gateway'
  UNION ALL SELECT 'gateway', 'AsiaPay', 'asiapay', '8.13', 8013, 1, 'Move clients to another gateway'
  UNION ALL SELECT 'gateway', 'Gate2Shop', 'gate2shop', '8.13', 8013, 1, 'Move clients to another gateway'
  UNION ALL SELECT 'gateway', 'inpay', 'inpay', '8.13', 8013, 1, 'Move clients to another gateway'
  UNION ALL SELECT 'gateway', 'PayPoint.net', 'paypoint', '8.13', 8013, 1, 'Move clients to another gateway'
  UNION ALL SELECT 'gateway', 'BitPay', 'bp', '9.1', 9001, 0, 'Create a POS token in BitPay'
  UNION ALL SELECT 'gateway', 'Skrill Hosted Payment', 'moneybookers', '9.0', 9000, 0, 'Fill in Secret Word'
  UNION ALL SELECT 'gateway', 'Skrill 1-Tap', 'skrill', '9.0', 9000, 0, 'Fill in Secret Word'
  UNION ALL SELECT 'gateway', 'WorldPay', 'worldpay', '9.0', 9000, 0, 'Add Payment Response Password to WorldPay'
  UNION ALL SELECT 'gateway', 'WorldPay FuturePay', 'worldpayfuturepay', '9.0', 9000, 0, 'Add Payment Response Password to WorldPay'
  UNION ALL SELECT 'server', 'Plesk', 'plesk', '9.1', 9001, 0, 'Plesk must be Onyx 17.8, Obsidian 18.0 or newer'
  UNION ALL SELECT 'notification', 'HipChat', 'Hipchat', '8.13', 8013, 1, 'Move the rules to Slack or e-mail'
) m
JOIN (
  SELECT SUBSTRING_INDEX(value, '.', 1) * 1000 + SUBSTRING_INDEX(SUBSTRING_INDEX(value, '.', 2), '.', -1) AS branch
  FROM tblconfiguration WHERE setting = 'Version'
) v ON m.removed = 1 OR v.branch < m.branch
WHERE (m.kind = 'gateway' AND EXISTS (SELECT 1 FROM tblpaymentgateways g WHERE g.gateway = m.module AND g.setting = 'name'))
   OR (m.kind = 'server' AND EXISTS (SELECT 1 FROM tblservers s WHERE s.type = m.module AND s.disabled = 0))
   OR (m.kind = 'notification' AND EXISTS (SELECT 1 FROM tblnotificationproviders n WHERE n.name = m.module AND n.active = 1))
ORDER BY m.removed DESC, in_use DESC, m.name;
