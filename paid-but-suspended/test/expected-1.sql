SELECT 1 AS id, 1 AS userid, 'paidahead.example' AS domain, CURDATE() + INTERVAL 20 DAY AS nextduedate, 'Overdue on Payment' AS suspendreason;
