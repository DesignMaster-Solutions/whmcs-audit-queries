-- Two support departments on the same address, or importing from the same mailbox. WHMCS wants one for each.
-- Read only. Run on a copy of the database.
SELECT a.id AS department_id, a.name AS department, b.id AS other_id, b.name AS other_department,
  IF(a.email <> '' AND a.email = b.email, a.email, '') AS same_address,
  IF(a.host <> '' AND a.login <> '' AND a.host = b.host AND a.login = b.login, a.login, '') AS same_mailbox
FROM tblticketdepartments a
JOIN tblticketdepartments b ON b.id > a.id
  AND ((a.email <> '' AND a.email = b.email) OR (a.host <> '' AND a.login <> '' AND a.host = b.host AND a.login = b.login))
ORDER BY a.id, b.id;
