-- Same install after the cleanup: one live copy of each thing and the leftover orders cancelled. Every query must return nothing.
UPDATE tblhosting SET domainstatus = 'Cancelled' WHERE id IN (2, 4, 5, 6, 8, 10, 12, 14);
UPDATE tbldomains SET donotrenew = 1 WHERE id IN (2, 3);
UPDATE tblhostingaddons SET status = 'Cancelled' WHERE id IN (2, 4);
UPDATE tblinvoices SET status = 'Cancelled' WHERE id IN (100, 101, 104, 105, 106, 107);
