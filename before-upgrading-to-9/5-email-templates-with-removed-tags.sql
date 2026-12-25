-- E-mail templates that use a Smarty tag WHMCS 9.0 removed. Disabled templates are left out.
-- WHMCS 8.7 and newer scan the theme files for these tags (Configuration > System Health). This one reads the e-mails saved in the database.
-- Read only. Run on a copy of the database.
SELECT t.id AS template_id, t.type, t.name, t.language,
       CONCAT_WS(' ', CASE WHEN t.body REGEXP '[{]/?php[ }]' THEN '{php}' END,
                      CASE WHEN t.body REGEXP '[{]include_php[ }]' THEN '{include_php}' END,
                      CASE WHEN t.body REGEXP '[{]insert[ }]' THEN '{insert}' END,
                      CASE WHEN t.body REGEXP '[{]fetch[ }]' THEN '{fetch}' END,
                      CASE WHEN t.body REGEXP 'smarty[._]template[._]object' THEN '{smarty_template.object}' END) AS removed_tags
FROM (SELECT id, type, name, language, disabled, CONCAT_WS(' ', subject, message) AS body FROM tblemailtemplates) t
WHERE t.disabled = 0 AND t.body REGEXP '[{]/?php[ }]|[{](include_php|insert|fetch)[ }]|smarty[._]template[._]object'
ORDER BY t.type, t.name, t.language, t.id;
