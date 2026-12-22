-- The next number WHMCS will hand out is at or below one an invoice already carries, so numbers are about to repeat.
-- Reads both counters: "custom" (given when the invoice is created) and "paid" (given when it is paid). Only counters switched on are checked.
-- {YEAR}, {MONTH} and {DAY} are filled in with today's date, so run it on a fresh copy.
-- Read only. Run on a copy of the database.
SELECT c.counter, c.next_number, COUNT(*) AS numbers_ahead_already_used,
       MIN(CAST(SUBSTRING(c.num, c.head + 1, CHAR_LENGTH(c.num) - c.head - c.tail) AS SIGNED)) AS first_repeat,
       MAX(CAST(SUBSTRING(c.num, c.head + 1, CHAR_LENGTH(c.num) - c.head - c.tail) AS SIGNED)) AS highest_used
FROM (
  SELECT k.counter, k.next_number, i.invoicenum AS num,
         CONVERT(SUBSTRING_INDEX(k.fmt, '{NUMBER}', 1) USING utf8mb4) COLLATE utf8mb4_unicode_ci AS prefix,
         CONVERT(SUBSTRING_INDEX(k.fmt, '{NUMBER}', -1) USING utf8mb4) COLLATE utf8mb4_unicode_ci AS suffix,
         CHAR_LENGTH(SUBSTRING_INDEX(k.fmt, '{NUMBER}', 1)) AS head,
         CHAR_LENGTH(SUBSTRING_INDEX(k.fmt, '{NUMBER}', -1)) AS tail
  FROM (
    SELECT s.counter, CAST(n.value AS SIGNED) AS next_number,
           REPLACE(REPLACE(REPLACE(f.value, '{YEAR}', DATE_FORMAT(CURDATE(), '%Y')),
                   '{MONTH}', DATE_FORMAT(CURDATE(), '%m')), '{DAY}', DATE_FORMAT(CURDATE(), '%d')) AS fmt
    FROM (SELECT 'custom' AS counter, 'TaxCustomInvoiceNumbering' AS on_off,
                 'TaxCustomInvoiceNumberFormat' AS format_key, 'TaxNextCustomInvoiceNumber' AS next_key
          UNION ALL
          SELECT 'paid', 'SequentialInvoiceNumbering', 'SequentialInvoiceNumberFormat', 'SequentialInvoiceNumberValue') s
    JOIN tblconfiguration o ON o.setting = s.on_off AND o.value NOT IN ('', '0')
    JOIN tblconfiguration f ON f.setting = s.format_key AND f.value LIKE '%{NUMBER}%'
    JOIN tblconfiguration n ON n.setting = s.next_key AND n.value REGEXP '^[0-9]+$'
  ) k
  JOIN tblinvoices i ON i.invoicenum <> ''
) c
WHERE LEFT(CONVERT(c.num USING utf8mb4), c.head) COLLATE utf8mb4_unicode_ci = c.prefix
  AND RIGHT(CONVERT(c.num USING utf8mb4), c.tail) COLLATE utf8mb4_unicode_ci = c.suffix
  AND SUBSTRING(c.num, c.head + 1, CHAR_LENGTH(c.num) - c.head - c.tail) REGEXP '^[0-9]+$'
  AND CAST(SUBSTRING(c.num, c.head + 1, CHAR_LENGTH(c.num) - c.head - c.tail) AS SIGNED) >= c.next_number
GROUP BY c.counter, c.next_number
ORDER BY c.counter;
