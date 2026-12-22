-- Domains that expire more than 60 days before their next due date: WHMCS will not invoice or renew them in time.
-- Usually the due date was moved by hand, or it advanced with a payment and the renewal never happened (then query 1 lists it too).
-- Domains set to Do Not Renew are left out. Read only. Run on a copy of the database.
SELECT id, userid, domain, status, registrar, expirydate, nextduedate, recurringamount
FROM tbldomains
WHERE status IN ('Active', 'Grace', 'Redemption')
  AND donotrenew = 0
  AND nextduedate > expirydate + INTERVAL 60 DAY
ORDER BY expirydate, id;
