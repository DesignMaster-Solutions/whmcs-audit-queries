UPDATE tblconfiguration SET value = 'on' WHERE setting <> 'UpdateStatsAuto';
UPDATE tblproducts SET overagesenabled = '';
UPDATE tblhosting SET diskusage = 0, bwusage = 0, billingcycle = 'Monthly', lastupdate = TIMESTAMP(CURDATE() - INTERVAL 1 DAY, '09:00:00'), username = 'user';
DELETE t FROM tblserver_tenants t LEFT JOIN tblhosting h ON h.domain = t.tenant AND h.server = t.server_id AND h.domainstatus IN ('Active', 'Suspended') WHERE h.id IS NULL;
