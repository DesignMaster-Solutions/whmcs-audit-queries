-- Gateways that took 5 payments or more in the 90 days before, none in the last 30, and still have overdue invoices.
-- Read only. Run on a copy of the database.
SELECT p.gateway, p.last_payment, p.payments_before,
       COUNT(*) AS overdue_invoices, MIN(i.duedate) AS oldest_due
FROM (
  SELECT a.gateway, MAX(a.date) AS last_payment, COUNT(*) AS payments_before
  FROM tblaccounts a
  WHERE a.amountin > 0 AND a.date >= CURDATE() - INTERVAL 120 DAY
  GROUP BY a.gateway
  HAVING last_payment < CURDATE() - INTERVAL 30 DAY AND payments_before >= 5
) p
JOIN tblinvoices i ON i.paymentmethod = p.gateway AND i.status = 'Unpaid' AND i.total > 0
 AND i.duedate < CURDATE() AND i.duedate >= CURDATE() - INTERVAL 30 DAY
GROUP BY p.gateway, p.last_payment, p.payments_before
ORDER BY overdue_invoices DESC, p.gateway;
