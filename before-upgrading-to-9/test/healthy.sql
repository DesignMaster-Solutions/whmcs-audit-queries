-- Same install after the update, with everything moved: every query must return nothing. The version is one with no end date in query 1.
UPDATE tblconfiguration SET value = '10.0.0-release.1' WHERE setting = 'Version';
UPDATE tblconfiguration SET value = '8.4.2' WHERE setting = 'CronPHPVersion';
UPDATE tblconfiguration SET value = 'nexus' WHERE setting = 'Template';
UPDATE tblconfiguration SET value = 'nexus_cart' WHERE setting = 'OrderFormTemplate';
UPDATE tblconfiguration SET value = 'staffboard,project_management' WHERE setting = 'ActiveAddonModules';
DELETE FROM tblpaymentgateways WHERE setting = 'name' AND gateway IN ('paypal', 'paypalcheckout', 'trustcommerce', 'cashu', 'asiapay', 'gate2shop', 'inpay', 'paypoint', 'acme_pay', 'acme_unused');
DELETE FROM tblregistrars WHERE registrar <> 'enom';
UPDATE tblhosting SET domainstatus = 'Terminated' WHERE packageid IN (3, 6);
UPDATE tblnotificationproviders SET active = 0 WHERE name IN ('Hipchat', 'AcmeChat');
UPDATE tblproductgroups SET hidden = 1 WHERE orderfrmtpl NOT IN ('', 'standard_cart');
UPDATE tblemailtemplates SET disabled = 1 WHERE id IN (1, 3, 4, 7, 8, 10, 11, 12, 13);
UPDATE tblticketdepartments SET host = 'mail.example.com' WHERE id IN (1, 2, 3, 6);
