SELECT 4 AS id, 2 AS userid, 'stuckdate.example' AS domain, CURDATE() - INTERVAL 3 DAY AS nextduedate, 401 AS invoice_id, TIMESTAMP(CURDATE() - INTERVAL 5 DAY, '10:00:00') AS datepaid;
