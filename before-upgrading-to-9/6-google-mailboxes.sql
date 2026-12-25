-- Support departments that import mail from Google. WHMCS 9.0 removed the Password option for Google, so they have to use OAuth2.
-- auth_settings: none = nothing but the password is saved. saved = open the department and see if Authentication says Oauth2, because WHMCS encrypts it.
-- Read only. Run on a copy of the database.
SELECT d.id AS department_id, d.name, d.host, CASE WHEN COALESCE(d.mail_auth_config, '') = '' THEN 'none' ELSE 'saved' END AS auth_settings
FROM tblticketdepartments d
WHERE d.host LIKE '%gmail.com%' OR d.host LIKE '%googlemail.com%' OR d.host LIKE '%google.com%'
ORDER BY auth_settings, d.id;
