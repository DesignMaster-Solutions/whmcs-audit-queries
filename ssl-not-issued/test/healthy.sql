-- Same install with every certificate issued and on the site, closed orders closed, and each failed renewal run again: every query must return nothing.
INSERT INTO tblsslorders SELECT 1000 + id, userid, id, 0, 'certmodule', 'Completed' FROM tblhosting WHERE packageid IN (2, 99) AND domainstatus = 'Active';
INSERT INTO tblsslorders SELECT 2000 + id, 0, hostingid, id, 'marketconnect', 'Completed' FROM tblhostingaddons WHERE addonid = 1 AND status = 'Active';
UPDATE tblsslorders SET status = 'Cancelled' WHERE id < 1000 AND status <> 'Completed';
UPDATE tblsslstatus SET issuer_org = 'DigiCert Inc', expiry_date = '2099-01-01 00:00:00', active = 1;
INSERT INTO tblactivitylog SELECT 1000 + id, '2026-08-01 09:00:00', CONCAT('Module Renew Successful - Service ID: ', id) FROM tblhosting WHERE id IN (71, 74, 76, 77, 81);
INSERT INTO tblactivitylog SELECT 2000 + id, '2026-08-01 09:00:00', CONCAT('Module Renew Successful - Addon ID: ', id) FROM tblhostingaddons WHERE id IN (71, 180, 185);
