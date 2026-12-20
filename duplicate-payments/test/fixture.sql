-- Synthetic data only: the few WHMCS columns these queries read, one broken and one healthy case each.
CREATE TABLE tblinvoices (id INT PRIMARY KEY, userid INT, status VARCHAR(20), total DECIMAL(10,2));
CREATE TABLE tblaccounts (id INT AUTO_INCREMENT PRIMARY KEY, gateway VARCHAR(30), date DATETIME, description VARCHAR(255),
  amountin DECIMAL(10,2) DEFAULT 0, amountout DECIMAL(10,2) DEFAULT 0, transid VARCHAR(100), invoiceid INT);
CREATE TABLE tblinvoiceitems (id INT AUTO_INCREMENT PRIMARY KEY, invoiceid INT, type VARCHAR(30), relid INT, duedate DATE);

INSERT INTO tblinvoices VALUES
 (101, 1, 'Paid', 20.00),   -- paid twice by the same Stripe charge
 (102, 2, 'Paid', 20.00),   -- healthy
 (104, 3, 'Paid', 50.00),   -- 60 received, but 10 was a late item added to the invoice: not an overpayment
 (201, 4, 'Paid', 10.00), (202, 4, 'Unpaid', 10.00),  -- same hosting period on two invoices
 (203, 5, 'Paid', 10.00), (204, 5, 'Paid', 10.00),    -- both paid: query 2 territory, not query 3
 (205, 6, 'Unpaid', 12.00);                           -- single domain invoice, healthy

INSERT INTO tblaccounts (gateway, date, description, amountin, amountout, transid, invoiceid) VALUES
 ('stripe', '2026-11-02 10:00:00', 'Invoice Payment', 20, 0, 'ch_A1', 101),
 ('stripe', '2026-11-02 10:00:05', 'Invoice Payment', 20, 0, 'ch_A1', 101),
 ('stripe', '2026-11-03 09:00:00', 'Invoice Payment', 20, 0, 'ch_B2', 102),
 ('paypal', '2026-11-04 09:00:00', 'Invoice Payment', 60, 0, 'PP-C3', 104),
 ('',       '2026-11-04 09:00:00', 'Late fee item', 0, 10, '', 104),
 ('stripe', '2026-11-05 09:00:00', 'Invoice Payment', 10, 0, '', 201),
 ('stripe', '2026-11-05 09:00:00', 'Invoice Payment', 10, 0, '', 203),
 ('stripe', '2026-11-05 09:00:00', 'Invoice Payment', 10, 0, '', 204);

INSERT INTO tblinvoiceitems (invoiceid, type, relid, duedate) VALUES
 (201, 'Hosting', 5, '2026-11-01'), (202, 'Hosting', 5, '2026-11-01'),
 (203, 'Hosting', 6, '2026-11-01'), (204, 'Hosting', 6, '2026-11-01'),
 (205, 'DomainRenew', 7, '2026-11-01');
