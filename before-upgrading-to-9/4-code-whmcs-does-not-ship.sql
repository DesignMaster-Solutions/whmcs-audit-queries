-- Every active module, theme and order form that does not come with WHMCS 9.1.3: ask each vendor for a version that runs on WHMCS 9.1 and PHP 8.2 or newer.
-- in_use = active and suspended services on that gateway or server module, active domains at that registrar, product groups set to that order form.
-- It is empty for add-on modules, themes and notifications, which have nothing to count.
-- Read only. Run on a copy of the database.
SELECT x.kind, x.module, x.module_version, x.in_use
FROM (
  SELECT 'gateway' AS kind, g.gateway AS module, NULL AS module_version,
         (SELECT COUNT(*) FROM tblhosting h WHERE h.paymentmethod = g.gateway AND h.domainstatus IN ('Active', 'Suspended')) AS in_use
  FROM tblpaymentgateways g
  WHERE g.setting = 'name' AND g.gateway NOT IN ('acceptjs', 'authorize', 'authorizecim', 'authorizeecheck', 'banktransfer', 'bluepay', 'bluepayecheck', 'bluepayremote', 'boleto', 'bp',
    'ccavenue', 'ccavenuev2', 'directdebit', 'eeecurrency', 'epath', 'eprocessingnetwork', 'ewaytokens', 'ewayv4', 'f2b', 'finansbank', 'garantibank', 'gocardless', 'ippay', 'mailin',
    'merchantpartners', 'mollieideal', 'moneris', 'monerisvault', 'moneybookers', 'mwarrior', 'navigate', 'netbilling', 'netregistrypay', 'nocheck', 'nochex', 'offlinecc', 'optimalpayments',
    'payflowpro', 'payjunction', 'paymentexpress', 'paymentsgateway', 'paypal_acdc', 'paypal_ppcpv', 'paypalpaymentspro', 'paypalpaymentsproref', 'planetauthorize', 'protx', 'protxvspform',
    'psigate', 'quantumgateway', 'quantumvault', 'sagepayrepeats', 'sagepaytokensv2', 'securepay', 'securepayau', 'securetrading', 'skrill', 'stripe', 'stripe_ach', 'stripe_dynamic',
    'stripe_sepa', 'tco', 'usaepay', 'worldpay', 'worldpayfuturepay',
    -- Removed by WHMCS, listed in query 3:
    'paypal', 'paypalcheckout', 'trustcommerce', 'cashu', 'asiapay', 'gate2shop', 'inpay', 'paypoint')
  UNION ALL
  SELECT 'registrar', r.registrar, NULL, (SELECT COUNT(*) FROM tbldomains d WHERE d.registrar = r.registrar AND d.status = 'Active')
  FROM (SELECT DISTINCT registrar FROM tblregistrars) r
  WHERE r.registrar NOT IN ('affordabledomains', 'centralnic', 'email', 'enom', 'godaddy', 'hexonet', 'internetbs', 'ipmirror', 'm101domain', 'namecheap', 'netearthone', 'nominet',
    'onlinenic', 'opensrs', 'registercom', 'registereu', 'resellercamp', 'resellerclub', 'stargate', 'tppwregistrar', 'transip', 'webnic')
  UNION ALL
  SELECT 'server', p.servertype, NULL, COUNT(*)
  FROM tblproducts p JOIN tblhosting h ON h.packageid = p.id AND h.domainstatus IN ('Active', 'Suspended')
  WHERE p.servertype NOT IN ('', 'autorelease', 'centovacast', 'cloudmin', 'cpanel', 'directadmin', 'enomssl', 'globalsignssl', 'helm', 'helm4', 'hypervm', 'interworx', 'licensing',
    'marketconnect', 'plesk', 'resellercentral', 'resellerclubssl', 'scpanel', 'tcadmin', 'virtualmin', 'vpsnet', 'websitepanel', 'whmsonic', 'wpsquared')
  GROUP BY p.servertype
  UNION ALL
  SELECT 'addon', a.module, a.value, NULL
  FROM tbladdonmodules a JOIN tblconfiguration c ON c.setting = 'ActiveAddonModules' AND FIND_IN_SET(a.module, c.value)
  WHERE a.setting = 'version'
    AND a.module NOT IN ('ai_copilot', 'bulkpricingupdater', 'google_analytics', 'licensing', 'mailchimp', 'paypal_addon', 'project_management', 'staffboard')
  UNION ALL
  SELECT 'notification', n.name, NULL, NULL
  FROM tblnotificationproviders n WHERE n.active = 1 AND n.name NOT IN ('Email', 'Slack', 'Hipchat')
  UNION ALL
  SELECT 'theme', c.value, NULL, NULL
  FROM tblconfiguration c WHERE c.setting = 'Template' AND c.value NOT IN ('six', 'twenty-one', 'nexus')
  UNION ALL
  SELECT 'order form', o.form, NULL, (SELECT COUNT(*) FROM tblproductgroups g WHERE g.orderfrmtpl = o.form)
  FROM (
    SELECT value AS form FROM tblconfiguration WHERE setting = 'OrderFormTemplate'
    UNION SELECT orderfrmtpl FROM tblproductgroups WHERE hidden = 0
  ) o
  WHERE o.form NOT IN ('', 'standard_cart', 'nexus_cart', 'premium_comparison', 'pure_comparison', 'supreme_comparison', 'universal_slider', 'cloud_slider', 'legacy_boxes', 'legacy_modern')
) x
ORDER BY x.kind, x.in_use DESC, x.module;
