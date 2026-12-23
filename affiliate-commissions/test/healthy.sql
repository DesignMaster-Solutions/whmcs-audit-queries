-- Same install after the affiliate accounts were sorted out: every query must return nothing.
DELETE FROM tblaffiliateshistory WHERE id IN (2, 3, 7, 8);
DELETE FROM tblaffiliatespending WHERE id IN (1, 2, 3, 5, 6, 7, 8, 9);
DELETE FROM tblaffiliatesaccounts WHERE id IN (102, 103, 107, 108, 106, 109);
INSERT INTO tblaffiliateshistory VALUES (20, 5, '2026-05-12', 112, 212, 8), (21, 5, '2026-05-13', 113, 313, 4), (22, 5, '2026-05-16', 116, 216, 3), (25, 5, '2026-05-25', 124, 225, 2);
UPDATE tblaffiliates a SET a.balance = (SELECT COALESCE(SUM(h.amount), 0) FROM tblaffiliateshistory h WHERE h.affiliateid = a.id);
DELETE FROM tblaffiliateswithdrawals;
