-- The same misspelled providers where the client's profile does not show them: contacts, who may be the ones meant to get the invoices,
-- and the login user, whose password reset never arrives. profile_email is the address on the client's
-- Profile tab. gets_invoices is 1 for a contact with Invoice Emails on, NULL for a login.
-- Needs WHMCS 8 or newer (tblusers). Read only. Run on a copy of the database.
SELECT x.found_in, x.record_id, x.client_id, x.email, c.email AS profile_email, x.gets_invoices
FROM (
  SELECT 'contact' AS found_in, id AS record_id, userid AS client_id, email, invoiceemails AS gets_invoices
  FROM tblcontacts
  UNION ALL
  SELECT 'login', u.id, uc.client_id, u.email, NULL
  FROM tblusers u
  LEFT JOIN tblusers_clients uc ON uc.auth_user_id = u.id
) x
LEFT JOIN tblclients c ON c.id = x.client_id
WHERE SUBSTRING_INDEX(LOWER(TRIM(x.email)), '@', -1) IN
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
ORDER BY x.found_in, x.record_id, x.client_id;
