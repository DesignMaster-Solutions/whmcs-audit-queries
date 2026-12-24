SELECT 9 AS service_id, 19 AS client_id, 'moved.test' AS domain, CURDATE() AS service_next_due, 2 AS late_invoices, 101 AS first_invoice_id, CURDATE() - INTERVAL 60 DAY AS oldest_due_date;
