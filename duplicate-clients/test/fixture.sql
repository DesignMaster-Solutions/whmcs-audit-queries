-- Synthetic data only: the few WHMCS columns these queries read. Mailboxes are example domains or made-up Gmail names.
CREATE TABLE tblclients (id INT PRIMARY KEY, firstname VARCHAR(50), lastname VARCHAR(50), email VARCHAR(100),
                         tax_id VARCHAR(30), phonenumber VARCHAR(30), status VARCHAR(10));

INSERT INTO tblclients VALUES
 (1,  'Amy',  'Shaw',  'amy@example.com',          '',             '',                 'Active'),   -- query 1: same address, capital letter and a space
 (2,  'Amy',  'Shaw',  ' Amy@Example.com',         '',             '',                 'Closed'),
 (3,  'Ben',  'Ruiz',  'ben@example.com',          '',             '',                 'Active'),   -- +tag outside Gmail: query 1 compares as typed, no match
 (4,  'Ben',  'Ruiz',  'ben+shop@example.com',     '',             '',                 'Active'),
 (5,  'Carl', 'Diaz',  'c.diaz@gmail.com',         '',             '',                 'Active'),   -- query 2: one person, dots and a +tag
 (6,  'Carl', 'Diaz',  'cdiaz+host@gmail.com',     '',             '',                 'Active'),
 (7,  'Dina', 'Ross',  'wa.ve+1@gmail.com',        '',             '',                 'Inactive'), -- bot wave, a new name each time: left to ../fake-signups
 (8,  'Eli',  'Hunt',  'wave+2@gmail.com',         '',             '',                 'Inactive'),
 (9,  'Fern', 'Ito',   'w.ave+3@gmail.com',        '',             '',                 'Inactive'),
 (21, 'Pat',  'Cruz',  'bo.t+1@gmail.com',         '',             '',                 'Inactive'), -- bot that reused a last name: still a new first name, not listed
 (22, 'Rui',  'Cruz',  'bot+2@gmail.com',          '',             '',                 'Inactive'),
 (10, 'Gil',  'Ames',  'gil@example.com',          '12.345.678/0001-90', '',           'Active'),   -- query 3: one tax ID with and without punctuation
 (11, 'Gil',  'Ames',  'gil@example.org',          '12345678000190', '',               'Active'),
 (12, 'Hana', 'Moe',   'hana@example.com',         '',             '',                 'Active'),   -- empty tax IDs never group
 (13, 'Ivo',  'Lund',  'ivo@example.com',          '',             '+1.5085550101',    'Active'),   -- query 4: country code on one, mask on the other
 (14, 'Ivy',  'Lund',  'ivy@example.net',          '',             '(508) 555-0101',   'Active'),
 (15, 'Jay',  'Park',  'jay@example.com',          '',             '508-555-0101',     'Active'),   -- same phone, other last name: an office, not listed
 (16, 'Kai',  'Noor',  'kai@example.com',          '',             '1234',             'Active'),   -- short numbers are left out
 (17, 'Lia',  'Noor',  'lia@example.com',          '',             '1234',             'Active'),
 (18, 'Max',  'Vega',  'max.vega@gmial.com',       '',             '',                 'Active'),   -- query 5
 (19, 'Nia',  'Bell',  'NIA@Hotmail.Con',          '',             '',                 'Active'),   -- query 5, capitals
 (20, 'Oto',  'Kim',   'oto@gmail.com',            '',             '',                 'Active');   -- healthy
