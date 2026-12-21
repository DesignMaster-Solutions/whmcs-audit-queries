-- Three or more new accounts that ordered from one IP on the day they signed up.
-- Reads the IP of the order: tblclients.ip is overwritten at every login, so it is not the signup IP.
-- Accounts that never ordered are not here. Staff placing orders for several new clients can show up.
-- Read only. Run on a copy of the database.
SELECT o.ipaddress AS ip, c.datecreated AS day, COUNT(DISTINCT c.id) AS signups,
       GROUP_CONCAT(DISTINCT c.id ORDER BY c.id) AS client_ids
FROM tblclients c
JOIN tblorders o ON o.userid = c.id AND DATE(o.date) = c.datecreated
WHERE o.ipaddress <> ''
GROUP BY o.ipaddress, c.datecreated
HAVING COUNT(DISTINCT c.id) >= 3
ORDER BY day DESC, ip;
