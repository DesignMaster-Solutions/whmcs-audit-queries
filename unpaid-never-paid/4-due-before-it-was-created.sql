-- Unpaid invoices whose due date is earlier than the invoice date: born overdue, so reminders, late fees and
-- suspension can fire on day one. Read only. Run on a copy of the database.
SELECT id, userid, date AS created, duedate, total
FROM tblinvoices
WHERE status = 'Unpaid'
  AND total > 0
  AND duedate < date
ORDER BY duedate, id;
