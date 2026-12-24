-- Transactions saved with a rate that cannot be right: 1.00000 on a second currency, or anything else on the default one.
-- WHMCS divides by this rate to add the money up in your default currency, so income reports are wrong by that much.
-- Read only. Run on a copy of the database.
SELECT a.id, a.date, a.userid, a.invoiceid, a.gateway, a.amountin, a.amountout, cur.code AS currency, a.rate AS saved_rate, cur.rate AS rate_now
FROM tblaccounts a
LEFT JOIN tblclients c ON c.id = a.userid
JOIN tblcurrencies cur ON cur.id = COALESCE(c.currency, a.currency)
WHERE (a.amountin <> 0 OR a.amountout <> 0)
  AND ((cur.`default` = 0 AND a.rate = 1 AND cur.rate <> 1) OR (cur.`default` = 1 AND a.rate <> 1))
ORDER BY a.date DESC, a.id DESC;
