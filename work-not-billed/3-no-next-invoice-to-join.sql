-- Billable items set to "Add to User's Next Invoice" for a client who has no renewal coming, or none in the next 60 days.
-- The item only goes out with an automatic recurring invoice. next_renewal NULL = nothing will ever pull it in.
-- Read only. Run on a copy of the database.
SELECT w.item_id, w.userid, w.description, w.amount, w.next_renewal
FROM (
  SELECT b.id AS item_id, b.userid, b.description, b.amount,
         (SELECT MIN(r.due) FROM (
            SELECT h.userid, h.nextduedate AS due FROM tblhosting h
            WHERE h.domainstatus IN ('Active', 'Suspended') AND h.amount > 0 AND h.billingcycle NOT IN ('Free Account', 'One Time')
            UNION ALL
            SELECT s.userid, a.nextduedate FROM tblhostingaddons a JOIN tblhosting s ON s.id = a.hostingid
            WHERE a.status IN ('Active', 'Suspended') AND a.recurring > 0 AND a.billingcycle NOT IN ('Free', 'Free Account', 'One Time', 'onetime')
            UNION ALL
            SELECT d.userid, d.nextduedate FROM tbldomains d
            WHERE d.status = 'Active' AND d.donotrenew = 0 AND d.recurringamount > 0
          ) r WHERE r.userid = b.userid AND r.due > '1000-01-01') AS next_renewal
  FROM tblbillableitems b
  WHERE b.invoiceaction = 2 AND b.invoicecount = 0 AND b.amount <> 0
) w
WHERE w.next_renewal IS NULL OR w.next_renewal > CURDATE() + INTERVAL 60 DAY
ORDER BY w.next_renewal, w.item_id;
