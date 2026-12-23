-- The same install after every row was dealt with: no query may list anything.
DELETE FROM tblbillableitems WHERE id IN (1, 2, 10, 12, 15, 16, 21, 22, 25, 29, 30, 31, 32, 40, 41, 45);
UPDATE tblbillableitems SET recurfor = 0 WHERE id IN (50, 51);
UPDATE tblquotes SET stage = 'Dead' WHERE id IN (1, 6, 7, 8, 9);
