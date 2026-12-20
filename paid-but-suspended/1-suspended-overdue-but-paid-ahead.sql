-- Services suspended for non-payment whose next due date is today or later, so they are paid up and still off.
-- Usually the date was fixed after the suspension and nobody clicked Unsuspend.
-- Read only. Run on a copy of the database.
SELECT id, userid, domain, nextduedate, suspendreason
FROM tblhosting
WHERE domainstatus = 'Suspended' AND suspendreason LIKE 'Overdue%'
  AND nextduedate >= CURDATE()
ORDER BY id;
