-- PayPal payments that are not linked to any invoice: money arrived and WHMCS was not asking for it.
-- open_items = 0 means the client has nothing open any more: most likely a subscription nobody cancelled.
-- Read only. Run on a copy of the database.
SELECT a.id AS transaction_id, a.userid AS client_id, DATE(a.date) AS paid_on, a.gateway, a.transid, a.amountin AS amount,
       COALESCE(o.open_items, 0) AS open_items
FROM tblaccounts a
LEFT JOIN (
  SELECT userid, COUNT(*) AS open_items FROM (
    SELECT userid, domainstatus AS status FROM tblhosting
    UNION ALL SELECT userid, status FROM tblhostingaddons
    UNION ALL SELECT userid, status FROM tbldomains
  ) s
  WHERE status NOT IN ('Cancelled', 'Terminated', 'Fraud', 'Completed', 'Expired', 'Transferred Away')
  GROUP BY userid
) o ON o.userid = a.userid
WHERE a.gateway LIKE '%paypal%' AND a.amountin > 0 AND a.invoiceid = 0
ORDER BY a.date DESC, a.id DESC;
