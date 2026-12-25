-- Saved e-mails of 100 KB or more each, by subject. WHMCS keeps a full copy per client, so one heavy template multiplies.
-- pasted_images = how many carry an image inside the HTML (base64) instead of a link. Slow on a huge tblemails. Read only.
SELECT m.subject, COUNT(*) AS emails, ROUND(SUM(LENGTH(m.message)) / 1048576, 1) AS mb,
  SUM(m.message LIKE '%;base64,%') AS pasted_images, MAX(m.date) AS last_sent
FROM tblemails m
WHERE LENGTH(m.message) >= 102400
GROUP BY m.subject
ORDER BY SUM(LENGTH(m.message)) DESC, m.subject;
