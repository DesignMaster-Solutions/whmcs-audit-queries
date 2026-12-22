-- Services on a product with Auto Terminate/Fixed Term whose days are over, still Active or Suspended. Usually free trials.
-- Counted from the registration date.
-- Read only. Run on a copy of the database.
SELECT h.id AS service_id, h.userid AS client_id, h.domain, p.name AS product, h.domainstatus AS status, h.regdate,
       p.autoterminatedays AS term_days, DATEDIFF(CURDATE(), h.regdate) - p.autoterminatedays AS days_past_term
FROM tblhosting h
JOIN tblproducts p ON p.id = h.packageid
WHERE p.autoterminatedays > 0 AND h.domainstatus IN ('Active', 'Suspended') AND h.regdate > '1000-01-01'
  AND DATEDIFF(CURDATE(), h.regdate) > p.autoterminatedays + 1
ORDER BY h.regdate, h.id;
