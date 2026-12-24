-- The same store after the fixes: no query may list anything.
UPDATE tblproductgroups SET hidden = 0, disabledgateways = '' WHERE id IN (1, 2, 4, 5, 9, 12);
UPDATE tblproductgroups SET hidden = 1 WHERE id IN (6, 7);
UPDATE tblbundles SET showgroup = 1;
UPDATE tblproducts SET qty = 10 WHERE stockcontrol = 1;
INSERT INTO tblpricing VALUES ('product', 8, 1, 30, -1, -1, -1, -1, -1), ('product', 15, 1, 30, -1, -1, -1, -1, -1);
UPDATE tblpricing SET monthly = 20 WHERE type = 'product' AND relid IN (7, 10) AND currency = 1;
UPDATE tbladdons SET packages = '1' WHERE id IN (2, 3, 4, 9);
INSERT INTO tblproduct_upgrade_products VALUES (2, 4), (3, 4), (15, 14);
