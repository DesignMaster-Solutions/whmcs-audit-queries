-- Holes in the invoice numbers: 1041 exists, 1043 exists, no invoice carries 1042.
-- The digits at the end are the number and everything before them is the series, so INV-2025- and INV-2026- are checked apart.
-- Needs the number at the end of the format: a format such as {NUMBER}/{YEAR} returns nothing here.
-- Read only. Run on a copy of the database.
SELECT s.series, s.n AS number_before, s.next_n AS number_after, s.next_n - s.n - 1 AS missing,
       s.id AS invoice_before, s.next_id AS invoice_after
FROM (
  SELECT p.series, p.n, p.id,
         LEAD(p.n) OVER (PARTITION BY p.series ORDER BY p.n, p.id) AS next_n,
         LEAD(p.id) OVER (PARTITION BY p.series ORDER BY p.n, p.id) AS next_id
  FROM (
    SELECT i.id, REGEXP_REPLACE(i.invoicenum, '[0-9]+$', '') AS series,
           CAST(REGEXP_SUBSTR(i.invoicenum, '[0-9]+$') AS SIGNED) AS n
    FROM tblinvoices i
    WHERE i.invoicenum REGEXP '[0-9]$'
  ) p
) s
WHERE s.next_n > s.n + 1
ORDER BY s.series, s.n;
