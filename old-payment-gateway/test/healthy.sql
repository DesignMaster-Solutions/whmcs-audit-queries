-- Same install after every record moved to a working gateway and the legacy PayPal modules were hidden with PayPal Payments on.
INSERT INTO tblpaymentgateways (gateway, setting, value) VALUES ('paypal_ppcpv', 'name', 'PayPal'), ('paypal_ppcpv', 'visible', 'on');
UPDATE tblpaymentgateways SET value = '' WHERE gateway = 'paypalcheckout' AND setting = 'visible';
UPDATE tblinvoices SET paymentmethod = 'stripe' WHERE status = 'Unpaid';
UPDATE tblhosting SET paymentmethod = 'stripe' WHERE domainstatus IN ('Active', 'Suspended');
UPDATE tblhostingaddons SET paymentmethod = 'stripe' WHERE status IN ('Active', 'Suspended');
UPDATE tbldomains SET paymentmethod = 'paypal_ppcpv' WHERE status = 'Active';
UPDATE tblclients SET defaultgateway = 'stripe' WHERE status <> 'Closed' AND defaultgateway <> '';
UPDATE tblpaymethods SET deleted_at = NOW() WHERE gateway_name IN ('gone', 'oldgate');
