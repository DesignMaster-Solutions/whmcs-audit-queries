-- Clients whose address ends in a misspelled Gmail, Hotmail, Outlook, Yahoo, iCloud or Brazilian provider: no invoice, overdue notice or
-- suspension warning reaches them. Active services and unpaid invoices first. gmail.com.br is listed because Gmail has no .com.br address.
-- Read only. Run on a copy of the database.
SELECT c.id, c.email, c.status,
       (SELECT COUNT(*) FROM tblhosting h WHERE h.userid = c.id AND h.domainstatus = 'Active') AS active_services,
       (SELECT COUNT(*) FROM tblinvoices i WHERE i.userid = c.id AND i.status = 'Unpaid') AS unpaid_invoices
FROM tblclients c
WHERE SUBSTRING_INDEX(LOWER(TRIM(c.email)), '@', -1) IN
  ('gmial.com', 'gmai.com', 'gmal.com', 'gmail.co', 'gmail.con', 'gmaill.com', 'gnail.com', 'gamil.com',
   'hotmial.com', 'hotmal.com', 'hotmail.con', 'hotmai.com', 'outlook.con', 'outlok.com', 'yaho.com',
   'yahoo.con', 'gmail.com.br', 'gmail.cm', 'gmail.comm', 'gmeil.com', 'hotnail.com', 'hotmail.cm',
   'outlook.comm', 'yahoo.cm', 'icloud.con', 'iclould.com', 'gmail.vom', 'gmail.xom', 'gmail.com.com',
   'gmaik.com', 'hotmaill.com', 'hotmil.com', 'hotmeil.com', 'hotmail.com.com', 'yahho.com',
   'outlook.com.com', 'hotmial.com.br', 'hotmal.com.br', 'hotmail.com.rb', 'yaho.com.br', 'yahoo.com.rb',
   'outlok.com.br', 'uol.com.rb', 'bol.com.rb', 'terra.com.rb', 'ig.com.rb', 'live.cm', 'icloud.cm',
   'gmail.com.rb', 'outlook.com.rb', 'hotmail.com.bt', 'yahoo.com.bt', 'uol.com.bt', 'terra.com.bt',
   'gmail.com.b', 'hotmail.com.b', 'yahoo.com.b', 'outlook.com.b', 'uol.com.b', 'bol.com.b', 'terra.com.b',
   'ig.com.b', 'gmail.com.bt', 'outlook.com.bt', 'bol.com.bt', 'ig.com.bt', 'hotmail.co', 'outlook.co',
   'yahoo.co', 'icloud.co', 'gmail.om', 'hotmail.om', 'outlook.om', 'yahoo.om', 'gmail.ocm', 'hotmail.ocm',
   'outlook.ocm', 'yahoo.ocm', 'htmail.com', 'gmsil.com')
ORDER BY active_services DESC, unpaid_invoices DESC, c.id;
