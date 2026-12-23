-- Same install after every subscription was sorted out: every query must return nothing.
UPDATE tblhosting SET subscriptionid = '' WHERE domainstatus IN ('Cancelled', 'Terminated', 'Fraud') OR id IN (4, 12);
UPDATE tblhostingaddons SET subscriptionid = '' WHERE status <> 'Active' OR id IN (2, 5);
UPDATE tbldomains SET subscriptionid = '' WHERE id <> 3;
UPDATE tblaccounts SET invoiceid = 902 WHERE invoiceid = 0;
UPDATE tblinvoices SET status = 'Paid' WHERE id IN (101, 102, 114, 116);
