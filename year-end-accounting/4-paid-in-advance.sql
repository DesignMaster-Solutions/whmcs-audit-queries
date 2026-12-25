-- Deferred revenue on the last day of last month: services, add-ons and domains already paid for whose period runs past that day.
-- Another day? Replace LAST_DAY(...) with your own, for example CAST('2026-12-31' AS DATE).
-- The period is the one WHMCS printed on the invoice line, "(01/07/2026 - 30/06/2027)", split by days. Amounts are after the promo discount and before tax.
-- still_to_earn = the part after the closing day. after_12_months = the piece of it more than one year away.
-- Services terminated or cancelled by the closing day are left out: there is nothing left to deliver.
-- Read only. Run on a copy of the database.
SELECT p.client_id, p.invoice_id, p.paid_on, p.type, p.item_id, p.period_start, p.period_end, ROUND(p.amount, 2) AS amount,
       ROUND(p.amount * p.days_after / p.days, 2) AS still_to_earn, ROUND(p.amount * p.days_after_year / p.days, 2) AS after_12_months,
       cur.code AS currency, SUM(ROUND(p.amount * p.days_after / p.days, 2)) OVER (PARTITION BY cur.id) AS currency_total
FROM (
  SELECT t.*, DATEDIFF(t.period_end, t.period_start) + 1 AS days,
         LEAST(DATEDIFF(t.period_end, t.closing), DATEDIFF(t.period_end, t.period_start) + 1) AS days_after,
         LEAST(GREATEST(DATEDIFF(t.period_end, t.closing + INTERVAL 1 YEAR), 0), DATEDIFF(t.period_end, t.period_start) + 1) AS days_after_year
  FROM (
    SELECT d.closing, i.userid AS client_id, i.id AS invoice_id, DATE(i.datepaid) AS paid_on, it.type, it.relid AS item_id,
           CAST(STR_TO_DATE(REPLACE(REPLACE(SUBSTR(it.period, 2, 10), '.', '/'), '-', '/'), f.fmt) AS DATE) AS period_start,
           CAST(STR_TO_DATE(REPLACE(REPLACE(SUBSTR(it.period, 15, 10), '.', '/'), '-', '/'), f.fmt) AS DATE) AS period_end,
           (it.amount + COALESCE((SELECT SUM(x.amount) FROM tblinvoiceitems x WHERE x.invoiceid = i.id AND x.relid = it.relid AND x.duedate = it.duedate
                                  AND x.type = CONCAT('Promo', IF(it.type LIKE 'Domain%', 'Domain', it.type))), 0))
             / IF(it.taxed = 1 AND f.tax_type = 'Inclusive', 1 + (i.taxrate + i.taxrate2) / 100, 1) AS amount
    FROM (SELECT LAST_DAY(CURDATE() - INTERVAL 1 MONTH) AS closing) d
    JOIN (
      SELECT MAX(CASE WHEN setting <> 'DateFormat' THEN NULL WHEN value LIKE 'DD%' THEN '%d/%m/%Y' WHEN value LIKE 'MM%' THEN '%m/%d/%Y' ELSE '%Y/%m/%d' END) AS fmt,
             MAX(IF(setting = 'TaxType', value, NULL)) AS tax_type
      FROM tblconfiguration WHERE setting IN ('DateFormat', 'TaxType')
    ) f
    JOIN tblinvoices i ON (i.status = 'Paid' OR (i.status = 'Refunded' AND DATE(i.date_refunded) > d.closing)) AND DATE(i.datepaid) <= d.closing
    JOIN (
      SELECT invoiceid, relid, type, amount, taxed, duedate,
             REGEXP_SUBSTR(description, '[(][0-9]{2,4}[-/.][0-9]{2}[-/.][0-9]{2,4} - [0-9]{2,4}[-/.][0-9]{2}[-/.][0-9]{2,4}[)]') AS period
      FROM tblinvoiceitems WHERE type IN ('Hosting', 'Addon', 'Domain', 'DomainRegister', 'DomainTransfer')
    ) it ON it.invoiceid = i.id AND it.period <> ''
    LEFT JOIN tblhosting h ON it.type = 'Hosting' AND h.id = it.relid
    LEFT JOIN tblhostingaddons ad ON it.type = 'Addon' AND ad.id = it.relid
    WHERE NOT (COALESCE(h.domainstatus, ad.status, '') IN ('Terminated', 'Cancelled', 'Fraud')
               AND COALESCE(h.termination_date, ad.termination_date, '0000-00-00') BETWEEN '1000-01-01' AND d.closing)
  ) t
  WHERE t.period_end > t.closing AND t.period_end >= t.period_start
) p
JOIN tblclients c ON c.id = p.client_id
JOIN tblcurrencies cur ON cur.id = c.currency
WHERE p.amount > 0
ORDER BY cur.code, still_to_earn DESC, p.invoice_id, p.item_id;
