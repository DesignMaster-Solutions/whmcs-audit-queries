-- Replies held back from a ticket that already exists. The ticket shows a Blocked Replies message until someone imports them.
-- answered_after = 1 means the ticket had a newer reply than the last blocked one, so it may be settled already.
-- Read only. Run on a copy of the database.
SELECT t.id AS ticket_id, t.tid, t.userid AS client_id, t.title, t.status AS ticket_status, COUNT(*) AS blocked,
  MAX(m.date) AS last_blocked, t.lastreply > MAX(m.date) AS answered_after
FROM tblticketpendingimports p
JOIN tblticketmaillog m ON m.id = p.ticketmaillog_id
JOIN tbltickets t ON t.id = p.ticket_id
WHERE m.status NOT LIKE '%successful%'
GROUP BY t.id, t.tid, t.userid, t.title, t.status, t.lastreply
ORDER BY answered_after, last_blocked DESC, t.id;
