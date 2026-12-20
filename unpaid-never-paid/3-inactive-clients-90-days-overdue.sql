-- Unpaid invoices more than 90 days past due on Inactive clients. overdue_notices_off = 0 means WHMCS can still
-- send overdue notices to someone who left. Read only. Run on a copy of the database.
SELECT i.id, i.userid, i.duedate, i.total, c.overideduenotices AS overdue_notices_off
FROM tblinvoices i
JOIN tblclients c ON c.id = i.userid
WHERE c.status = 'Inactive'
  AND i.status = 'Unpaid'
  AND i.duedate < CURDATE() - INTERVAL 90 DAY
ORDER BY i.duedate, i.id;
