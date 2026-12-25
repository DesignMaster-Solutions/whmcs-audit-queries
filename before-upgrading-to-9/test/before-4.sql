-- Everything that comes with WHMCS 9.1.3, taken from the folders of two installs: query 4 must not list any of it.
INSERT INTO tblpaymentgateways VALUES
 ('acceptjs', 'name', 'x'), ('authorize', 'name', 'x'), ('authorizecim', 'name', 'x'), ('authorizeecheck', 'name', 'x'), ('banktransfer', 'name', 'x'), ('bluepay', 'name', 'x'),
 ('bluepayecheck', 'name', 'x'), ('bluepayremote', 'name', 'x'), ('boleto', 'name', 'x'), ('bp', 'name', 'x'), ('cashu', 'name', 'x'), ('ccavenue', 'name', 'x'),
 ('ccavenuev2', 'name', 'x'), ('directdebit', 'name', 'x'), ('eeecurrency', 'name', 'x'), ('epath', 'name', 'x'), ('eprocessingnetwork', 'name', 'x'), ('ewaytokens', 'name', 'x'),
 ('ewayv4', 'name', 'x'), ('f2b', 'name', 'x'), ('finansbank', 'name', 'x'), ('garantibank', 'name', 'x'), ('gocardless', 'name', 'x'), ('ippay', 'name', 'x'),
 ('mailin', 'name', 'x'), ('merchantpartners', 'name', 'x'), ('mollieideal', 'name', 'x'), ('moneris', 'name', 'x'), ('monerisvault', 'name', 'x'), ('moneybookers', 'name', 'x'),
 ('mwarrior', 'name', 'x'), ('navigate', 'name', 'x'), ('netbilling', 'name', 'x'), ('netregistrypay', 'name', 'x'), ('nocheck', 'name', 'x'), ('nochex', 'name', 'x'),
 ('offlinecc', 'name', 'x'), ('optimalpayments', 'name', 'x'), ('payflowpro', 'name', 'x'), ('payjunction', 'name', 'x'), ('paymentexpress', 'name', 'x'), ('paymentsgateway', 'name', 'x'),
 ('paypal', 'name', 'x'), ('paypal_acdc', 'name', 'x'), ('paypal_ppcpv', 'name', 'x'), ('paypalcheckout', 'name', 'x'), ('paypalpaymentspro', 'name', 'x'), ('paypalpaymentsproref', 'name', 'x'),
 ('planetauthorize', 'name', 'x'), ('protx', 'name', 'x'), ('protxvspform', 'name', 'x'), ('psigate', 'name', 'x'), ('quantumgateway', 'name', 'x'), ('quantumvault', 'name', 'x'),
 ('sagepayrepeats', 'name', 'x'), ('sagepaytokensv2', 'name', 'x'), ('securepay', 'name', 'x'), ('securepayau', 'name', 'x'), ('securetrading', 'name', 'x'), ('skrill', 'name', 'x'),
 ('stripe', 'name', 'x'), ('stripe_ach', 'name', 'x'), ('stripe_dynamic', 'name', 'x'), ('stripe_sepa', 'name', 'x'), ('tco', 'name', 'x'), ('usaepay', 'name', 'x'),
 ('worldpay', 'name', 'x'), ('worldpayfuturepay', 'name', 'x');
INSERT INTO tblregistrars VALUES
 ('affordabledomains', 'Username', 'x'), ('centralnic', 'Username', 'x'), ('email', 'Username', 'x'), ('enom', 'Username', 'x'), ('godaddy', 'Username', 'x'), ('hexonet', 'Username', 'x'),
 ('internetbs', 'Username', 'x'), ('ipmirror', 'Username', 'x'), ('m101domain', 'Username', 'x'), ('namecheap', 'Username', 'x'), ('netearthone', 'Username', 'x'), ('nominet', 'Username', 'x'),
 ('onlinenic', 'Username', 'x'), ('opensrs', 'Username', 'x'), ('registercom', 'Username', 'x'), ('registereu', 'Username', 'x'), ('resellercamp', 'Username', 'x'), ('resellerclub', 'Username', 'x'),
 ('stargate', 'Username', 'x'), ('tppwregistrar', 'Username', 'x'), ('transip', 'Username', 'x'), ('webnic', 'Username', 'x');
INSERT INTO tblproducts VALUES
 (100, 'autorelease'), (101, 'centovacast'), (102, 'cloudmin'), (103, 'cpanel'), (104, 'directadmin'), (105, 'enomssl'), (106, 'globalsignssl'), (107, 'helm'),
 (108, 'helm4'), (109, 'hypervm'), (110, 'interworx'), (111, 'licensing'), (112, 'marketconnect'), (113, 'plesk'), (114, 'resellercentral'), (115, 'resellerclubssl'),
 (116, 'scpanel'), (117, 'tcadmin'), (118, 'virtualmin'), (119, 'vpsnet'), (120, 'websitepanel'), (121, 'whmsonic'), (122, 'wpsquared');
INSERT INTO tblhosting (id, packageid, paymentmethod) VALUES
 (100, 100, 'stripe'), (101, 101, 'stripe'), (102, 102, 'stripe'), (103, 103, 'stripe'), (104, 104, 'stripe'), (105, 105, 'stripe'), (106, 106, 'stripe'), (107, 107, 'stripe'),
 (108, 108, 'stripe'), (109, 109, 'stripe'), (110, 110, 'stripe'), (111, 111, 'stripe'), (112, 112, 'stripe'), (113, 113, 'stripe'), (114, 114, 'stripe'), (115, 115, 'stripe'),
 (116, 116, 'stripe'), (117, 117, 'stripe'), (118, 118, 'stripe'), (119, 119, 'stripe'), (120, 120, 'stripe'), (121, 121, 'stripe'), (122, 122, 'stripe');
INSERT INTO tbladdonmodules VALUES
 ('ai_copilot', 'version', '1.0'), ('bulkpricingupdater', 'version', '1.0'), ('google_analytics', 'version', '1.0'), ('licensing', 'version', '1.0'), ('mailchimp', 'version', '1.0'), ('paypal_addon', 'version', '1.0');
UPDATE tblconfiguration SET value = CONCAT(value, ',ai_copilot,bulkpricingupdater,google_analytics,licensing,mailchimp,paypal_addon') WHERE setting = 'ActiveAddonModules';
INSERT INTO tblconfiguration VALUES
 ('Template', 'nexus'), ('Template', 'six'), ('Template', 'twenty-one');
INSERT INTO tblproductgroups VALUES
 (100, 'cloud_slider', 0), (101, 'legacy_boxes', 0), (102, 'legacy_modern', 0), (103, 'nexus_cart', 0), (104, 'premium_comparison', 0),
 (105, 'pure_comparison', 0), (106, 'standard_cart', 0), (107, 'supreme_comparison', 0), (108, 'universal_slider', 0);
