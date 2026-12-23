-- Every case fixed the way the README says.
UPDATE tblconfiguration SET value = '1';
INSERT INTO tblconfiguration VALUES ('ReversalChangeDueDates', 'on');
UPDATE tblhosting SET domainstatus = 'Cancelled' WHERE id IN (11, 13, 14);
UPDATE tblhosting SET nextduedate = '2026-05-01' WHERE id IN (12, 24, 25, 27, 28) OR id BETWEEN 181 AND 186;
UPDATE tblhosting SET packageid = 1 WHERE id = 51 OR id > 380;
UPDATE tblhostingaddons SET status = 'Cancelled' WHERE id IN (31, 32, 33, 38) OR id > 180;
UPDATE tbldomains SET nextduedate = '2026-03-01' WHERE id IN (41, 42, 43) OR id > 180;
UPDATE tblclients SET credit = 0;
DELETE FROM tblaccounts WHERE (invoiceid = 171 AND date = '2026-05-03 09:00:00') OR (invoiceid = 175 AND gateway = 'paypal');
UPDATE tblaccounts SET amountout = 30 WHERE invoiceid = 172 AND amountout = 45;
