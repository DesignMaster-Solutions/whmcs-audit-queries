-- Synthetic data. Only the columns the queries read.
CREATE TABLE tblconfiguration (setting TEXT, value TEXT);
CREATE TABLE tblpaymentgateways (gateway TEXT, setting TEXT, value TEXT);
CREATE TABLE tblregistrars (registrar TEXT, setting TEXT, value TEXT);
CREATE TABLE tblservers (id INT PRIMARY KEY, type TEXT, disabled INT DEFAULT 0);
CREATE TABLE tblproducts (id INT PRIMARY KEY, servertype TEXT);
CREATE TABLE tblproductgroups (id INT PRIMARY KEY, orderfrmtpl TEXT, hidden TINYINT DEFAULT 0);
CREATE TABLE tbladdonmodules (module TEXT, setting TEXT, value TEXT);
CREATE TABLE tblnotificationproviders (id INT PRIMARY KEY, name VARCHAR(255), active TINYINT);
CREATE TABLE tblnotificationrules (id INT PRIMARY KEY, provider VARCHAR(255), active TINYINT);
CREATE TABLE tblhosting (id INT PRIMARY KEY, packageid INT, paymentmethod TEXT, domainstatus VARCHAR(20) DEFAULT 'Active');
CREATE TABLE tblhostingaddons (id INT PRIMARY KEY, paymentmethod TEXT, status VARCHAR(20) DEFAULT 'Active');
CREATE TABLE tbldomains (id INT PRIMARY KEY, registrar TEXT, paymentmethod TEXT, status VARCHAR(20) DEFAULT 'Active');
CREATE TABLE tblinvoices (id INT PRIMARY KEY, paymentmethod TEXT, status VARCHAR(20) DEFAULT 'Unpaid');
CREATE TABLE tblemailtemplates (id INT PRIMARY KEY, type TEXT, name TEXT, subject TEXT, message TEXT, disabled TINYINT DEFAULT 0, language TEXT);
CREATE TABLE tblticketdepartments (id INT PRIMARY KEY, name TEXT, host TEXT, mail_auth_config TEXT);

-- One install on 8.13 with PHP 8.1. test/before-1, 2 and 3 add more versions for the queries that depend on it.
INSERT INTO tblconfiguration VALUES ('Version', '8.13.4-release.1'), ('CronPHPVersion', '8.1.29'), ('CompanyName', '7.4.0'),
 ('Template', 'acme_theme'), ('OrderFormTemplate', 'acme_cart'),
 ('ActiveAddonModules', 'acme_reports,staffboard,project_management,acme_backup');  -- acme_old was turned off

-- Query 3: every module on its list is active. healthy.sql turns the removed ones off and keeps the leftover settings of two.
INSERT INTO tblpaymentgateways VALUES
 ('paypal', 'name', 'PayPal'), ('paypal', 'visible', 'on'), ('paypalcheckout', 'name', 'PayPal'), ('trustcommerce', 'name', 'Card'), ('cashu', 'name', 'CashU'), ('cashu', 'visible', 'on'),
 ('asiapay', 'name', 'Card'), ('gate2shop', 'name', 'Card'), ('inpay', 'name', 'Bank'), ('paypoint', 'name', 'Card'),
 ('bp', 'name', 'Bitcoin'), ('moneybookers', 'name', 'Skrill'), ('skrill', 'name', 'Skrill 1-Tap'), ('worldpay', 'name', 'Card'), ('worldpayfuturepay', 'name', 'Card'),
 ('banktransfer', 'name', 'Bank Transfer'), ('stripe', 'name', 'Card'), ('paypal_ppcpv', 'name', 'PayPal'),   -- shipped and unchanged: in no list
 ('acme_pay', 'name', 'Acme Pay'), ('acme_pay', 'visible', 'on'), ('acme_unused', 'name', 'Acme Unused'), ('acme_gone', 'visible', '');   -- query 4 lists the first two
INSERT INTO tblservers VALUES (1, 'plesk', 0), (2, 'cpanel', 0), (3, 'acme_vps', 0);
INSERT INTO tblproducts VALUES (1, 'cpanel'), (2, 'plesk'), (3, 'acme_vps'), (4, ''), (5, 'acme_nobody'), (6, 'acme_vps');
INSERT INTO tblhosting (id, packageid, paymentmethod, domainstatus) VALUES
 (1, 1, 'paypal', 'Active'), (2, 1, 'paypal', 'Suspended'), (3, 1, 'paypal', 'Cancelled'), (4, 2, 'stripe', 'Active'), (5, 2, 'stripe', 'Suspended'), (6, 2, 'stripe', 'Terminated'),
 (7, 3, 'acme_pay', 'Active'), (8, 6, 'acme_pay', 'Suspended'), (9, 3, 'acme_pay', 'Pending'), (10, 5, 'stripe', 'Cancelled'), (11, 4, 'worldpay', 'Active'), (12, 6, 'stripe', 'Active');
INSERT INTO tblhostingaddons VALUES (1, 'paypal', 'Active'), (2, 'paypal', 'Suspended'), (3, 'paypal', 'Terminated'), (4, 'bp', 'Active');
INSERT INTO tbldomains (id, registrar, paymentmethod, status) VALUES
 (1, 'enom', 'paypal', 'Active'), (2, 'enom', 'paypal', 'Expired'), (3, 'acme_names', 'stripe', 'Active'), (4, 'acme_names', 'stripe', 'Cancelled'), (5, 'acme_names', 'stripe', 'Active');
INSERT INTO tblinvoices (id, paymentmethod, status) VALUES (1, 'paypal', 'Unpaid'), (2, 'paypal', 'Paid'), (3, 'paypalcheckout', 'Unpaid'), (4, 'moneybookers', 'Unpaid'), (5, 'moneybookers', 'Unpaid'), (6, 'gate2shop', 'Cancelled');
INSERT INTO tblnotificationproviders VALUES (1, 'Hipchat', 1), (2, 'Slack', 1), (3, 'Email', 1), (4, 'AcmeChat', 1), (5, 'AcmeOff', 0);
INSERT INTO tblnotificationrules VALUES (1, 'Hipchat', 1), (2, 'Hipchat', 0), (3, 'Slack', 1);

-- Query 4
INSERT INTO tblregistrars VALUES ('enom', 'Username', 'x'), ('acme_names', 'Username', 'x'), ('acme_names', 'Password', 'x'), ('acme_idle', 'Username', 'x');
INSERT INTO tbladdonmodules VALUES ('acme_reports', 'version', '2.4'), ('acme_reports', 'access', '1'), ('acme_backup', 'version', '1.0.3'), ('acme_old', 'version', '0.9'), ('staffboard', 'version', '1.1'), ('project_management', 'version', '2.0');
INSERT INTO tblproductgroups VALUES (1, 'standard_cart', 0), (2, '', 0), (3, 'boxes', 0), (4, 'boxes', 1), (5, 'acme_hidden', 1), (6, 'acme_cart', 1), (7, 'boxes', 0);

-- Query 5
INSERT INTO tblemailtemplates (id, type, name, subject, message, disabled, language) VALUES
 (1, 'invoice', 'Invoice Created', 'Invoice', 'Hi {$client_name} {php}echo date("Y");{/php}', 0, ''),
 (2, 'invoice', 'Invoice Created', 'Factura', 'Hola {$client_name}', 0, 'spanish'),                          -- clean translation
 (3, 'general', 'Welcome', '{include_php file="a.php"}', 'Hi', 0, ''),                                        -- tag in the subject
 (4, 'product', 'Server Ready', 'Ready', '{insert name="banner"} {fetch file="https://example.com/a.txt"}', 0, ''),
 (5, 'product', 'Old Template', 'Old', '{php}1{/php}', 1, ''),                                                -- disabled
 (6, 'support', 'Ticket Opened', 'Ticket', 'We use php and {literal}{phpx}{/literal}, {$insert}, {fetched}', 0, ''),  -- only looks like a tag
 (7, 'support', 'Ticket Closed', 'Closed', '{smarty_template.object}', 0, ''),
 (8, 'support', 'Ticket Reply', 'Reply', 'x {$smarty.template_object->source}', 0, 'german'),
 (9, 'affiliate', 'No Text', NULL, NULL, 0, ''),
 (10, 'affiliate', 'No Subject', NULL, '{php }1', 0, ''),
 (11, 'user', 'Only Closing Tag', 'a', '{/php}', 0, ''),
 (12, 'user', 'Only Insert', 'a', '{insert name="a"} {phpx} php} {include_phpx} include_php} {fetched} fetch}', 0, ''),   -- one tag and near misses of the others
 (13, 'user', 'Only Fetch', 'a', '{fetch file="a.txt"} {insertion} insert} smarty-template-object', 0, '');

-- Query 6
INSERT INTO tblticketdepartments VALUES
 (1, 'Sales', 'imap.gmail.com', NULL), (2, 'Support', 'IMAP.GMAIL.COM', 'def50200aa'), (3, 'Billing', 'pop.googlemail.com', ''), (4, 'Abuse', 'mail.example.com', NULL), (5, 'NOC', '', NULL),
 (6, 'Legacy', 'aspmx.l.google.com', 'def50200bb'), (7, 'None', NULL, NULL);
