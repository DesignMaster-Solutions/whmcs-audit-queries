-- Expected rows; dates move with the clock.
SELECT 13 AS service_id, 4 AS client_id, 'trialover.example' AS domain, '30-day trial' AS product, 'Active' AS status, CURDATE() - INTERVAL 40 DAY AS regdate, 30 AS term_days, 10 AS days_past_term
UNION ALL SELECT 15, 4, 'trialoneday.example', '30-day trial', 'Suspended', CURDATE() - INTERVAL 32 DAY, 30, 2;
