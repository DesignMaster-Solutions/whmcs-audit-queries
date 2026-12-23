-- Same install after every service got its server, the accounts were told apart and each product had somewhere to go.
UPDATE tblservers SET disabled = 0, maxaccounts = 500;
UPDATE tblservers SET active = 1 WHERE id = 4;
INSERT INTO tblservers VALUES (8, 'game1', 'tcadmin', 0, 1, 0);
UPDATE tblhosting SET server = 1 WHERE id IN (101, 102, 104, 202);
UPDATE tblhosting SET server = 8 WHERE id = 103;
UPDATE tblhosting SET server = 4 WHERE id = 201;
UPDATE tblhosting SET username = CONCAT('u', id) WHERE id IN (601, 604);
UPDATE tblproducts SET servergroup = 1 WHERE id IN (5, 6, 7, 8);
UPDATE tblproducts SET servergroup = 0 WHERE id = 13;
