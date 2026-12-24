-- Domains whose next due date is at least one renewal after the last one the client paid. A renewal paid for several years at once is left out.
-- skipped_invoices = status of the invoices for those renewals. Empty = none exists (never created, or deleted).
-- Read only. Run on a copy of the database.
SELECT x.item_id AS domain_id, x.userid AS client_id, x.domain, x.period_months AS cycle_months, x.months AS months_paid, x.paid_period AS last_paid_period, x.nextduedate,
       FLOOR((TIMESTAMPDIFF(MONTH, x.paid_period, x.nextduedate + INTERVAL 7 DAY) - x.months) / x.period_months) AS periods_skipped,
       FLOOR((TIMESTAMPDIFF(MONTH, x.paid_period, x.nextduedate + INTERVAL 7 DAY) - x.months) / x.period_months) * x.amount AS amount_not_billed,
       (SELECT GROUP_CONCAT(DISTINCT i.status ORDER BY i.status SEPARATOR ', ')
        FROM tblinvoiceitems it JOIN tblinvoices i ON i.id = it.invoiceid
        WHERE it.type IN ('Domain', 'DomainRegister') AND it.relid = x.item_id AND it.duedate > x.paid_period AND it.duedate < x.nextduedate) AS skipped_invoices
FROM (
  SELECT d.id AS item_id, d.userid, d.domain, d.recurringamount AS amount, d.nextduedate, l.paid_period, d.registrationperiod * 12 AS period_months,
         d.registrationperiod * 12 * GREATEST(1, ROUND(l.paid_amount / d.recurringamount)) AS months
  FROM tbldomains d
  JOIN (
    SELECT it.relid, MAX(it.duedate) AS paid_period,
           CAST(SUBSTRING_INDEX(GROUP_CONCAT(it.amount ORDER BY it.duedate DESC, it.amount DESC), ',', 1) AS DECIMAL(16,2)) AS paid_amount
    FROM tblinvoiceitems it JOIN tblinvoices i ON i.id = it.invoiceid AND i.status = 'Paid'
    WHERE it.type IN ('Domain', 'DomainRegister') AND it.duedate > '1000-01-01'
    GROUP BY it.relid
  ) l ON l.relid = d.id
  WHERE d.status = 'Active' AND d.recurringamount > 0 AND d.registrationperiod > 0
) x
WHERE FLOOR((TIMESTAMPDIFF(MONTH, x.paid_period, x.nextduedate + INTERVAL 7 DAY) - x.months) / x.period_months) > 0
ORDER BY amount_not_billed DESC, x.item_id;
