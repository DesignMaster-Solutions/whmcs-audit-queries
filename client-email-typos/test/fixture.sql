-- Synthetic data only: the few WHMCS columns these queries read. Names and mailboxes are made up.
CREATE TABLE tblclients (id INT PRIMARY KEY, lastname VARCHAR(50), email VARCHAR(100), status VARCHAR(10));
CREATE TABLE tblhosting (id INT PRIMARY KEY, userid INT, domainstatus VARCHAR(20));
CREATE TABLE tblinvoices (id INT PRIMARY KEY, userid INT, status VARCHAR(20));
CREATE TABLE tblcontacts (id INT PRIMARY KEY, userid INT, email VARCHAR(100), invoiceemails INT);
CREATE TABLE tblusers (id INT PRIMARY KEY, email VARCHAR(100));
CREATE TABLE tblusers_clients (id INT PRIMARY KEY, auth_user_id INT, client_id INT);

INSERT INTO tblclients VALUES
 (1,  'Shaw',  'amy.shaw@gmial.com',     'Inactive'), -- query 1: nothing at stake, listed last
 (2,  'Ruiz',  'BEN@Hotmail.Con ',       'Active'),   -- query 1: capitals and a trailing space, unpaid invoice (the space puts it in query 2 too)
 (3,  'Diaz',  'carl@gmail.com.br',      'Active'),   -- query 1: active service, listed first
 (4,  'Ross',  'dina@hotmail.com.br',    'Active'),   -- a real .com.br provider, never listed
 (5,  'Hunt',  'eli@example',            'Active'),   -- query 2: no dot after the @
 (6,  'Ito',   'fern@example.com,x@example.com', 'Active'), -- query 2: two addresses in one field
 (7,  'Ames',  'gil@example..com',       'Active'),   -- query 2: double dot
 (8,  'Moe',   'hana@.example.com',      'Active'),   -- query 2: dot right after the @
 (9,  'Lund',  '',                       'Active'),   -- query 2: empty
 (10, 'Park',  'jay@example.xn--p1ai',   'Active'),   -- an international domain is valid, never listed
 (11, 'Noor',  'kai@tallpinecabinets.example',  'Active'),   -- query 3: one letter short in the company domain
 (12, 'noor ', 'Kai@talpinecabinets.example',   'Active'),
 (13, 'Vega',  'info@one.example',       'Active'),   -- same mailbox name, other last name: two companies
 (14, 'Bell',  'info@two.example',       'Active'),
 (15, '',      'sales@one.example',      'Active'),   -- no last name: nothing says these are one person
 (16, '',      'sales@two.example',      'Active'),
 (17, 'Kim',   'oto@example.com',        'Active'),   -- same address twice: one domain, left to ../duplicate-clients
 (18, 'Kim',   'oto@example.com',        'Closed'),
 (19, 'Lowe',  'pia@gmail.com',          'Active');   -- the profile was corrected, the login was not (query 4)

INSERT INTO tblhosting VALUES (1, 3, 'Active'), (2, 2, 'Terminated');
INSERT INTO tblinvoices VALUES (1, 2, 'Unpaid'), (2, 1, 'Paid');
INSERT INTO tblcontacts VALUES
 (1, 4, 'books@outlok.com', 1),                       -- query 4: the contact meant to get the invoices
 (2, 4, 'tech@yahoo.con',   0),                       -- query 4: a contact without Invoice Emails
 (3, 4, 'ok@outlook.com',   1);
INSERT INTO tblusers VALUES (1, 'pia@gmail.con'), (2, 'dina@hotmail.com.br'), (3, 'old@icloud.con');
INSERT INTO tblusers_clients VALUES (1, 1, 19), (2, 2, 4); -- user 3 belongs to no client any more
