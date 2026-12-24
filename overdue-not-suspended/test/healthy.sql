-- The late clients pay and nobody keeps an endless override: every query must return nothing.
UPDATE tblhosting SET nextduedate = CURDATE() + INTERVAL 30 DAY WHERE id IN (1, 12, 3, 7, 8, 11);
UPDATE tblhosting SET overideautosuspend = 0, nextduedate = CURDATE() + INTERVAL 30 DAY WHERE id IN (4, 5, 6, 10);
UPDATE tblinvoices SET status = 'Paid' WHERE id IN (101, 102, 108);
UPDATE tblhostingaddons SET nextduedate = CURDATE() + INTERVAL 30 DAY WHERE id IN (1, 2, 3, 4, 5, 25);
