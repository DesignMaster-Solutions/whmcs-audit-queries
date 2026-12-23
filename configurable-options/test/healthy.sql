-- Every option charged where it is sold, every price in order, every stored option still offered.
UPDATE tblhosting SET amount = 17.00 WHERE id = 1;
UPDATE tblhosting SET amount = 220.00 WHERE id = 3;
UPDATE tblhosting SET amount = 62.00 WHERE id = 8;
UPDATE tblpricing SET quarterly = 15 WHERE type = 'configoptions' AND relid = 11 AND currency = 1;
UPDATE tblpricing SET annually = 80 WHERE type = 'configoptions' AND relid = 12 AND currency = 1;
UPDATE tblpricing SET quarterly = 45, annually = 90 WHERE type = 'configoptions' AND relid = 5;
UPDATE tblpricing SET annually = 20 WHERE type = 'configoptions' AND relid = 70;
UPDATE tblpricing SET annually = 30 WHERE type = 'configoptions' AND relid = 30;
UPDATE tblpricing SET monthly = 2, quarterly = 6, semiannually = 12, annually = 20, biennially = 40 WHERE type = 'configoptions' AND relid = 20 AND currency = 2;
INSERT INTO tblpricing (type, relid, currency, monthly, quarterly, semiannually, annually, biennially, triennially) VALUES
 ('configoptions', 12, 2, 7, 21, 42, 70, 140, -1), ('configoptions', 5, 2, 9, 45, 60, 90, -1, -1);
UPDATE tblhosting SET amount = 180.00 WHERE id IN (16, 20);
UPDATE tblhosting SET amount = 560.00 WHERE id = 9;
INSERT INTO tblproductconfiglinks (gid, pid) VALUES (1, 6), (2, 6);
UPDATE tblhosting SET amount = 88.00 WHERE id = 12;
DELETE FROM tblhostingconfigoptions WHERE relid IN (13, 21);
