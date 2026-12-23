-- Same install after the clean-up: leftovers cancelled, originals of paid mass invoices closed, double payments refunded, credit applied. Every query must return nothing.
UPDATE tblinvoices SET status = 'Cancelled' WHERE id BETWEEN 901 AND 923;
UPDATE tblinvoices SET status = 'Paid' WHERE id BETWEEN 301 AND 304;
UPDATE tblinvoices SET status = 'Unpaid' WHERE id = 910;
UPDATE tblinvoices SET status = 'Refunded' WHERE id = 951;
INSERT INTO tblaccounts (invoiceid, gateway, description, amountin, amountout) VALUES
 (401, 'stripe', 'Refund of Transaction ID 4', 0, 20), (408, 'stripe', 'Refund of Transaction ID 5', 0, 25), (411, '', 'Refund of Transaction ID 6', 0, 14);
INSERT INTO tblcredit (clientid, description, amount) VALUES
 (5, 'Credit Applied to Invoice #501', -50), (6, 'Credit Applied to Invoice #502', -15), (10, 'Credit Applied to Invoice #506', -25);
UPDATE tblinvoices SET status = 'Cancelled' WHERE id IN (925, 926);
UPDATE tblinvoices SET status = 'Paid' WHERE id = 307;
UPDATE tblinvoices SET status = 'Refunded' WHERE id = 955;
INSERT INTO tblcredit (clientid, description, amount) VALUES (14, 'Credit Applied to Invoice #509', -20), (15, 'Credit Applied to Invoice #510', -0.50);
