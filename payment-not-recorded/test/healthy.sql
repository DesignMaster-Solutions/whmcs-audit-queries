-- Same install after the cleanup: errors fixed, money booked, invoices closed. Every query must return nothing.
UPDATE tblgatewaylog SET result = 'Success' WHERE id < 10;
UPDATE tblinvoices SET status = 'Paid' WHERE id IN (101, 102, 103, 104, 301, 302, 303, 310, 501, 502, 503);
INSERT INTO tblaccounts (userid, gateway, date, description, amountin, amountout, transid, invoiceid) VALUES
 (1, 'stripe', CURDATE() - INTERVAL 7 DAY, 'Payment', 50, 0, 'txn_lost', 101), (3, 'stripe', CURDATE() - INTERVAL 9 DAY, 'Payment', 20, 0, 'txn_noinvoice', 0),
 (3, 'stripe', CURDATE() - INTERVAL 7 DAY, 'Payment', 50, 0, 'txn_lost2', 108),
 (7, 'oldpay', CURDATE() - INTERVAL 1 DAY, 'Payment', 10, 0, 'N1', 5001), (7, 'secondpay', CURDATE() - INTERVAL 1 DAY, 'Payment', 10, 0, 'N2', 5002);
UPDATE tblinvoices SET updated_at = CURDATE() - INTERVAL 1 DAY WHERE status = 'Payment Pending';
