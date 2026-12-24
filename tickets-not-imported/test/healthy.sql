-- The same help desk after the fixes: no query may list anything.
UPDATE tblticketmaillog SET status = 'successfulReply' WHERE status NOT LIKE '%successful%';
UPDATE tblactivitylog SET date = '2026-05-17 10:00:00' WHERE date > '2026-05-17';  -- 7 days exactly: a quiet week
DELETE FROM tblticketspamfilters WHERE id IN (1, 2, 3, 8);
UPDATE tblticketdepartments SET email = CONCAT('d', id, '@host.example') WHERE email <> '';
UPDATE tblticketdepartments SET login = CONCAT('d', id, '@host.example') WHERE host <> '' AND login <> '';
UPDATE tbladmins SET email = CONCAT(username, '@host.example') WHERE id IN (1, 6, 7, 8);
