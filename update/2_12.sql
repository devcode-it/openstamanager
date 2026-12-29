-- Impostazione per selezionare i gruppi abilitati alla modifica CC e CCN in fase di invio mail
INSERT INTO `zz_settings` (`nome`, `valore`, `tipo`, `editable`, `sezione`, `order`, `is_user_setting`) VALUES
('Gruppi abilitati alla modifica CC e CCN', (SELECT GROUP_CONCAT(`id` SEPARATOR ',') FROM `zz_groups`), 'query=SELECT `zz_groups`.`id`, `zz_groups_lang`.`title` AS descrizione FROM `zz_groups` LEFT JOIN `zz_groups_lang` ON (`zz_groups_lang`.`id_record` = `zz_groups`.`id` AND `zz_groups_lang`.`id_lang` = (SELECT `valore` FROM `zz_settings` WHERE `nome` = "Lingua")) ORDER BY `zz_groups`.`id`', 1, 'Mail', 10, 0);

INSERT INTO `zz_settings_lang` (`id_lang`, `id_record`, `title`, `help`) VALUES
(1, (SELECT MAX(`id`) FROM `zz_settings`), 'Gruppi abilitati alla modifica CC e CCN', 'Seleziona i gruppi di utenti che possono modificare i campi CC e CCN durante l''invio di email.'),
(2, (SELECT MAX(`id`) FROM `zz_settings`), 'Groups enabled to edit CC and BCC', 'Select the user groups that can edit CC and BCC fields when sending emails.');

-- Rimozione impostazione "Logo stampe"
DELETE FROM `zz_settings` WHERE `nome` = 'Logo stampe';

-- Spostamento impostazioni in sezione "Personalizzazioni grafiche"
UPDATE `zz_settings` SET `sezione` = 'Personalizzazioni grafiche' WHERE `nome` = 'Filigrana stampe';
UPDATE `zz_settings` SET `sezione` = 'Personalizzazioni grafiche' WHERE `nome` = 'CSS Personalizzato';

-- Impostazione "Filigrana stampe" trasformata in campo di caricamento file (tipo media, editabile)
UPDATE `zz_settings` SET `tipo` = 'media', `editable` = 1 WHERE `nome` = 'Filigrana stampe';

-- Aggiornamento traduzioni dell'impostazione "Filigrana stampe"
UPDATE `zz_settings_lang` SET `help` = 'Carica un\'immagine da utilizzare come filigrana per le stampe dell\'azienda.' WHERE `id_record` = (SELECT `id` FROM `zz_settings` WHERE `nome` = 'Filigrana stampe') AND `id_lang` = 1;
UPDATE `zz_settings_lang` SET `help` = 'Upload an image to use as a watermark for company prints.' WHERE `id_record` = (SELECT `id` FROM `zz_settings` WHERE `nome` = 'Filigrana stampe') AND `id_lang` = 2;

-- Impostazione "Login" per caricare il logo personalizzato nella schermata di login
INSERT INTO `zz_settings` (`nome`, `valore`, `tipo`, `editable`, `sezione`, `order`, `is_user_setting`) VALUES
('Login logo', '', 'media', 1, 'Personalizzazioni grafiche', 5, 0);

INSERT INTO `zz_settings_lang` (`id_lang`, `id_record`, `title`, `help`) VALUES
(1, (SELECT `id` FROM `zz_settings` WHERE `nome` = 'Login logo'), 'Login', 'Carica un\'immagine da visualizzare nella schermata di login. Dimensioni consigliate: 489x91 px. Se non viene caricato nessun file, viene utilizzato il logo predefinito.'),
(2, (SELECT `id` FROM `zz_settings` WHERE `nome` = 'Login logo'), 'Login', 'Upload an image to display on the login screen. Recommended dimensions: 489x91 px. If no file is uploaded, the default logo is used.');

-- Impostazioni per i loghi del menu laterale
INSERT INTO `zz_settings` (`nome`, `valore`, `tipo`, `editable`, `sezione`, `order`, `is_user_setting`) VALUES
('Logo menu', '', 'media', 1, 'Personalizzazioni grafiche', 6, 0),
('Logo menu quadrato / favicon', '', 'media', 1, 'Personalizzazioni grafiche', 7, 0);

INSERT INTO `zz_settings_lang` (`id_lang`, `id_record`, `title`, `help`) VALUES
(1, (SELECT `id` FROM `zz_settings` WHERE `nome` = 'Logo menu'), 'Logo menu', 'Carica un\'immagine da visualizzare nel menu laterale quando è esteso. Dimensioni consigliate: 489x91 px. Se non viene caricato nessun file, viene utilizzato il logo predefinito.'),
(2, (SELECT `id` FROM `zz_settings` WHERE `nome` = 'Logo menu'), 'Extended menu logo', 'Upload an image to display in the sidebar when expanded. Recommended dimensions: 489x91 px. If no file is uploaded, the default logo is used.'),
(1, (SELECT `id` FROM `zz_settings` WHERE `nome` = 'Logo menu quadrato / favicon'), 'Logo menu quadrato / favicon', 'Carica un\'immagine da visualizzare nel menu laterale quando è compresso (favicon/quadrato). Dimensioni consigliate: 1041x1024 px. Se non viene caricato nessun file, viene utilizzato il logo predefinito.'),
(2, (SELECT `id` FROM `zz_settings` WHERE `nome` = 'Logo menu quadrato / favicon'), 'Collapsed menu logo', 'Upload an image to display in the sidebar when collapsed (favicon/square). Recommended dimensions: 1041x1024 px. If no file is uploaded, the default logo is used.');

-- Impostazione per personalizzare il nome dell'applicazione (white label)
INSERT INTO `zz_settings` (`nome`, `valore`, `tipo`, `editable`, `sezione`, `order`, `is_user_setting`) VALUES
('Nome applicazione', '', 'string', 1, 'Personalizzazioni grafiche', 8, 0);

INSERT INTO `zz_settings_lang` (`id_lang`, `id_record`, `title`, `help`) VALUES
(1, (SELECT `id` FROM `zz_settings` WHERE `nome` = 'Nome applicazione'), 'Nome applicazione', 'Nome visualizzato al posto di OpenSTAManager nel footer, nel titolo della pagina, nei documenti generati e nelle notifiche. Se vuoto viene utilizzato OpenSTAManager.'),
(2, (SELECT `id` FROM `zz_settings` WHERE `nome` = 'Nome applicazione'), 'Application name', 'Name displayed instead of OpenSTAManager in the footer, page title, generated documents and notifications. If empty, OpenSTAManager is used.');

-- Impostazione per personalizzare il link nel footer
INSERT INTO `zz_settings` (`nome`, `valore`, `tipo`, `editable`, `sezione`, `order`, `is_user_setting`) VALUES
('Link footer', '', 'string', 1, 'Personalizzazioni grafiche', 9, 0);

INSERT INTO `zz_settings_lang` (`id_lang`, `id_record`, `title`, `help`) VALUES
(1, (SELECT `id` FROM `zz_settings` WHERE `nome` = 'Link footer'), 'Link footer', 'Link visualizzato nel footer al posto di www.openstamanager.com. Se vuoto viene utilizzato www.openstamanager.com.'),
(2, (SELECT `id` FROM `zz_settings` WHERE `nome` = 'Link footer'), 'Footer link', 'Link displayed in the footer instead of www.openstamanager.com. If empty, www.openstamanager.com is used.');

-- Gestione traduzione nome gruppo nella vista del modulo Utenti e permessi
UPDATE `zz_modules` SET `options` = 'SELECT\r\n |select|\r\nFROM\r\n `zz_groups`\r\n LEFT JOIN `zz_groups_lang` ON (`zz_groups`.`id` = `zz_groups_lang`.`id_record` AND `zz_groups_lang`.|lang|)\r\n LEFT JOIN (SELECT `zz_users`.`id_gruppo`, COUNT(`zz_users`.`id`) AS num FROM `zz_users` GROUP BY `id_gruppo`) AS utenti ON `zz_groups`.`id` = `utenti`.`id_gruppo`\r\n LEFT JOIN (SELECT `zz_users`.`id_gruppo`, COUNT(`zz_users`.`id`) AS num FROM `zz_users` WHERE `zz_users`.`enabled` = 1 GROUP BY `id_gruppo`) AS utenti_abilitati ON `zz_groups`.`id` = `utenti_abilitati`.`id_gruppo`\r\n LEFT JOIN (SELECT `zz_users`.`id_gruppo`, COUNT(`zz_tokens`.`id`) AS num FROM `zz_users` INNER JOIN `zz_tokens` ON `zz_users`.`id` = `zz_tokens`.`id_utente` WHERE `zz_tokens`.`enabled` = 1 GROUP BY `id_gruppo`) AS api_abilitate ON `zz_groups`.`id` = `api_abilitate`.`id_gruppo`\r\n LEFT JOIN (SELECT `zz_modules_lang`.`title`, `zz_modules`.`id` FROM `zz_modules` LEFT JOIN `zz_modules_lang` ON (`zz_modules_lang`.`id_record` = `zz_modules`.`id` AND `zz_modules_lang`.|lang|)) AS `module` ON `module`.`id` = `zz_groups`.`id_module_start`\r\nWHERE\r\n 1=1\r\nHAVING\r\n 2=2\r\nORDER BY\r\n `id`, `nome` ASC' WHERE `zz_modules`.`name` = 'Utenti e permessi';

UPDATE `zz_views` SET `query` = '`zz_groups_lang`.`title`' WHERE `zz_views`.`id_module` = (SELECT `id` FROM `zz_modules` WHERE `name`='Utenti e permessi') AND `zz_views`.`name`='Gruppo';

-- Aggiunto colore su Tags 
ALTER TABLE `in_tags` ADD `colore` VARCHAR(7) NOT NULL DEFAULT '#FFFFFF' AFTER `name`;

INSERT INTO `zz_views` (`id_module`, `name`, `query`, `order`, `search`, `slow`, `format`, `html_format`, `search_inside`, `order_by`, `visible`, `summable`, `avg`, `default`) VALUES ((SELECT `id` FROM `zz_modules` WHERE `name` = 'Tags'), 'color_Colore', 'colore', '2', '0', '0', '0', '0', '', '', '1', '0', '0', '1');

INSERT INTO `zz_views_lang` (`id_lang`, `id_record`, `title`) VALUES ('1', (SELECT `id` FROM `zz_views` WHERE `id_module` = (SELECT `id` FROM `zz_modules` WHERE `name` = 'Tags') AND `name` = 'color_Colore'), 'color_Colore'),('2', (SELECT `id` FROM `zz_views` WHERE `id_module` = (SELECT `id` FROM `zz_modules` WHERE `name` = 'Tags') AND `name` = 'color_Colore'), 'color_Color');

-- Aggiunte colonne Ore, Stato, Tecnico e Descrizione nel plugin Anagrafiche -> Storico Attività
UPDATE `zz_plugins` SET `options` = '{ \"main_query\": [ {  \"type\": \"table\", \"fields\": \"Numero, Data inizio, Data fine, Tipo, Ore, Stato, Tecnico, Descrizione\", \"query\": \"SELECT in_interventi.id, in_interventi.codice AS Numero, DATE_FORMAT(MAX(orario_inizio), \'%d/%m/%Y\') AS \'Data inizio\', DATE_FORMAT(MAX(orario_fine), \'%d/%m/%Y\') AS \'Data fine\', `in_tipi_intervento_lang`.`title`AS \'Tipo\', (SELECT `id` FROM `zz_modules` WHERE `name` = \'Interventi\' LIMIT 1) AS _link_module_, in_interventi.id AS _link_record_, FORMAT(`in_interventi_tecnici`.`ore`, 2) AS Ore, `in_stati_intervento`.`name` AS Stato, `an_anagrafiche`.`ragione_sociale` AS Tecnico, `in_interventi`.`descrizione` AS Descrizione FROM in_interventi LEFT JOIN `in_interventi_tecnici` ON `in_interventi_tecnici`.`id_intervento` = `in_interventi`.`id` INNER JOIN `in_stati_intervento` ON `in_interventi`.`id_stato`=`in_stati_intervento`.`id` INNER JOIN `in_tipi_intervento` ON (`in_interventi`.`id_tipo_intervento` = `in_tipi_intervento`.`id`) LEFT JOIN `in_tipi_intervento_lang` ON (`in_tipi_intervento_lang`.`id_record` = `in_tipi_intervento`.`id` AND `in_tipi_intervento_lang`.`id_lang` = (SELECT `valore` FROM `zz_settings` WHERE `nome` = \'Lingua\')) LEFT JOIN `an_anagrafiche` ON `in_interventi_tecnici`.`id_tecnico` = `an_anagrafiche`.`id` WHERE 1=1 AND in_interventi.deleted_at IS NULL AND id_anagrafica = |id_parent| GROUP BY `in_interventi`.`id` HAVING 2=2 ORDER BY in_interventi.id DESC\"}]}' WHERE `zz_plugins`.`name`= 'Storico attività';

-- Soglia oltre la quale i sottoconti di un mastro del Piano dei conti vengono mostrati come tabella con ricerca e impaginazione
INSERT INTO `zz_settings` (`nome`, `valore`, `tipo`, `editable`, `sezione`, `order`, `is_user_setting`) VALUES
('Soglia datatable sottoconti', '500', 'integer', 1, 'Piano dei conti', 10, 0);

INSERT INTO `zz_settings_lang` (`id_lang`, `id_record`, `title`, `help`) VALUES
(1, (SELECT `id` FROM `zz_settings` WHERE `nome` = 'Soglia datatable sottoconti'), 'Soglia datatable sottoconti', 'Numero di sottoconti oltre il quale, espandendo un mastro nel Piano dei conti, i sottoconti vengono mostrati in una tabella con ricerca e impaginazione invece dell\'elenco semplice. Default 500.'),
(2, (SELECT `id` FROM `zz_settings` WHERE `nome` = 'Soglia datatable sottoconti'), 'Subaccount datatable threshold', 'Number of subaccounts above which, when expanding an account in the Chart of accounts, subaccounts are shown in a searchable, paginated table instead of the plain list. Default 500.');

-- Indice per la selezione paginata dei sottoconti per mastro
ALTER TABLE `co_piano_dei_conti3` ADD INDEX `idx_id_piano_dei_conti2_numero` (`id_piano_dei_conti2`, `numero`);

-- Indici per il join anagrafica del dettaglio sottoconti
ALTER TABLE `an_anagrafiche` ADD INDEX `idx_id_conto_cliente` (`id_conto_cliente`);
ALTER TABLE `an_anagrafiche` ADD INDEX `idx_id_conto_fornitore` (`id_conto_fornitore`);



UPDATE `zz_views`
LEFT JOIN `zz_modules` ON `zz_modules`.`id` = `zz_views`.`id_module`
SET `zz_views`.`query` = 'IFNULL((SELECT SUM(`mg_movimenti`.`qta`) FROM `mg_movimenti` WHERE `mg_movimenti`.`id_articolo` = `mg_articoli`.`id`), 0)-IFNULL((SELECT IFNULL(SUM(`mg_movimenti`.`qta`), 0) FROM `mg_movimenti` WHERE `mg_movimenti`.`id_articolo` = `mg_articoli`.`id` AND `mg_movimenti`.`id_sede` = (SELECT NULLIF(`valore`, '''') FROM `zz_settings` WHERE `nome` = ''Magazzino cespiti'')), 0)'
WHERE `zz_views`.`name` = 'Q.tà' AND `zz_modules`.`name` = 'Articoli';

UPDATE `zz_views`
LEFT JOIN `zz_modules` ON `zz_modules`.`id` = `zz_views`.`id_module`
SET `zz_views`.`query` = 'IFNULL((SELECT SUM(`mg_movimenti`.`qta`) FROM `mg_movimenti` WHERE `mg_movimenti`.`id_articolo` = `mg_articoli`.`id`), 0)-IFNULL(a.qta_impegnata, 0)-IFNULL((SELECT IFNULL(SUM(`mg_movimenti`.`qta`), 0) FROM `mg_movimenti` WHERE `mg_movimenti`.`id_articolo` = `mg_articoli`.`id` AND `mg_movimenti`.`id_sede` = (SELECT NULLIF(`valore`, '''') FROM `zz_settings` WHERE `nome` = ''Magazzino cespiti'')), 0)'
WHERE `zz_views`.`name` = 'Q.tà disponibile' AND `zz_modules`.`name` = 'Articoli';

-- Rimossa condizione per poter visualizzare anche le Stampe non attive
UPDATE `zz_modules` SET `options` = 'SELECT\r\n    |select| \r\nFROM \r\n    `zz_prints`\r\n    LEFT JOIN `zz_prints_lang` ON (`zz_prints_lang`.`id_record` = `zz_prints`.`id` AND `zz_prints_lang`.|lang|)\r\n    LEFT JOIN `zz_modules` ON `zz_modules`.`id` = `zz_prints`.`id_module`\r\n    LEFT JOIN `zz_modules_lang` ON (`zz_modules_lang`.`id_record` = `zz_modules`.`id` AND `zz_modules_lang`.|lang|)\r\nWHERE \r\n    1=1 \r\nHAVING \r\n    2=2' WHERE `zz_modules`.`name` = 'Stampe';

-- Rimozione dei plugin sostituiti dalla consultazione centralizzata nel plugin "Statistiche"
DELETE FROM `zz_plugins` WHERE `name` = "Ddt del cliente";
DELETE FROM `zz_plugins` WHERE `name` = "Storico attività";
DELETE FROM `zz_plugins` WHERE `name` = "Contratti del cliente";
DELETE FROM `zz_plugins` WHERE `name` = "Impianti del cliente";

-- Aggiunte stampe intervento con note sessione tecnici
INSERT INTO `zz_prints` ( `id_module`, `is_record`, `name`, `directory`, `previous`, `options`, `icon`, `version`, `compatibility`, `order`, `predefined`, `enabled`, `available_options`) VALUES ( (SELECT `id` FROM `zz_modules` WHERE name = 'Interventi'), '1', 'Intervento (con note per sessione)', 'interventi', 'idintervento', '{\"pricing\":true, \"note-sessione\":true}', 'fa fa-print', '', '', '0', '0', '1', NULL), ((SELECT `id` FROM `zz_modules` WHERE name = 'Interventi'), '1', 'Intervento (senza orari)', 'interventi', 'idintervento', '{\"nascondi-orario\":true}', 'fa fa-print', '', '', '0', '0', '1', NULL),((SELECT `id` FROM `zz_modules` WHERE name = 'Interventi'), '1', 'Intervento (senza ore e km)', 'interventi', 'idintervento', '{\"nascondi-ore-km\":true}', 'fa fa-print', '', '', '0', '0', '1', NULL);

INSERT INTO `zz_prints_lang` (`id_lang`, `id_record`, `title`, `filename`) VALUES ('1', (SELECT `id` FROM `zz_prints` WHERE `id_module` = (SELECT `id` FROM `zz_modules` WHERE `name` = 'Interventi') AND `name` = 'Intervento (con note per sessione)'), 'Intervento (con note per sessione)', 'Intervento num. {numero} del {data}'), ('1', (SELECT `id` FROM `zz_prints` WHERE `id_module` = (SELECT `id` FROM `zz_modules` WHERE `name` = 'Interventi') AND `name` = 'Intervento (senza orari)'), 'Intervento (senza orari)', 'Intervento num. {numero} del {data}'), ('1', (SELECT `id` FROM `zz_prints` WHERE `id_module` = (SELECT `id` FROM `zz_modules` WHERE `name` = 'Interventi') AND `name` = 'Intervento (senza ore e km)'), 'Intervento (senza ore e km)', 'Intervento num. {numero} del {data}');

-- Impostazione per la tipologia anagrafica predefinita in fase di inserimento di una nuova anagrafica
INSERT INTO `zz_settings` (`nome`, `valore`, `tipo`, `editable`, `sezione`, `order`, `is_user_setting`) VALUES
('Tipologia anagrafica predefinita', '', 'list[Azienda,Ente pubblico,Privato]', 1, 'Anagrafiche', 10, 0);

INSERT INTO `zz_settings_lang` (`id_lang`, `id_record`, `title`, `help`) VALUES
(1, (SELECT `id` FROM `zz_settings` WHERE `nome` = 'Tipologia anagrafica predefinita'), 'Tipologia anagrafica predefinita', 'Tipologia (Azienda, Ente pubblico o Privato) preselezionata automaticamente nella finestra di aggiunta di una nuova anagrafica. Se non impostata, nessuna tipologia viene preselezionata.'),
(2, (SELECT `id` FROM `zz_settings` WHERE `nome` = 'Tipologia anagrafica predefinita'), 'Default entity classification', 'Classification (Company, Public entity or Private) automatically preselected in the new entity creation window. If not set, no classification is preselected.');

-- Corretta vista da Anagrafica delle sedi rimosse
UPDATE `zz_modules` 
SET `options` = 'SELECT\r\n    |select|\r\nFROM\r\n    `an_anagrafiche`\r\n    LEFT JOIN `an_relazioni` ON `an_anagrafiche`.`id_relazione` = `an_relazioni`.`id`\r\n    LEFT JOIN `an_relazioni_lang` ON (`an_relazioni_lang`.`id_record` = `an_relazioni`.`id` AND `an_relazioni_lang`.|lang|)\r\n    LEFT JOIN `an_tipi_anagrafiche_anagrafiche` ON `an_tipi_anagrafiche_anagrafiche`.`id_anagrafica` = `an_anagrafiche`.`id`\r\n    LEFT JOIN `an_tipi_anagrafiche` ON `an_tipi_anagrafiche`.`id` = `an_tipi_anagrafiche_anagrafiche`.`id_tipo_anagrafica`\r\n    LEFT JOIN `an_tipi_anagrafiche_lang` ON (`an_tipi_anagrafiche_lang`.`id_record` = `an_tipi_anagrafiche`.`id` AND `an_tipi_anagrafiche_lang`.|lang|)\r\n    LEFT JOIN (SELECT `id_anagrafica`, GROUP_CONCAT(`nome_sede` SEPARATOR \', \') AS nomi FROM `an_sedi` WHERE `an_sedi`.`deleted_at` IS NULL GROUP BY `id_anagrafica`) AS sedi ON `an_anagrafiche`.`id` = `sedi`.`id_anagrafica`\r\n    LEFT JOIN (SELECT `id_anagrafica`, GROUP_CONCAT(`nome` SEPARATOR \', \') AS nomi FROM `an_referenti` GROUP BY `id_anagrafica`) AS referenti ON `an_anagrafiche`.`id` = `referenti`.`id_anagrafica`\r\n    LEFT JOIN (\r\n        SELECT `co_pagamenti`.`id`, `co_pagamenti_lang`.`title` AS `nome`\r\n        FROM `co_pagamenti`\r\n        LEFT JOIN `co_pagamenti_lang` ON (`co_pagamenti_lang`.`id_record` = `co_pagamenti`.`id` AND `co_pagamenti_lang`.|lang|)\r\n    ) AS pagvendita ON `an_anagrafiche`.`id_pagamento_vendite` = `pagvendita`.`id`\r\n    LEFT JOIN (\r\n        SELECT `co_pagamenti`.`id`, `co_pagamenti_lang`.`title` AS `nome`\r\n        FROM `co_pagamenti`\r\n        LEFT JOIN `co_pagamenti_lang` ON (`co_pagamenti_lang`.`id_record` = `co_pagamenti`.`id` AND `co_pagamenti_lang`.|lang|)\r\n    ) AS pagacquisto ON `an_anagrafiche`.`id_pagamento_acquisti` = `pagacquisto`.`id`\r\n    LEFT JOIN `an_zone` ON `an_anagrafiche`.`id_zona` = `an_zone`.`id`\r\nWHERE\r\n    1=1\r\n    AND `an_anagrafiche`.`deleted_at` IS NULL\r\nGROUP BY\r\n    `an_anagrafiche`.`id`, `pagvendita`.`nome`, `pagacquisto`.`nome`\r\nHAVING\r\n    2=2\r\nORDER BY\r\n    `ragione_sociale`' WHERE `zz_modules`.`name` = 'Anagrafiche';

-- Aggiunta campo data_fine alla tabella eventi per gestire intervalli di date
ALTER TABLE `zz_events` ADD `data_fine` DATE NULL AFTER `data`;

-- Aggiunta vista "Data fine" per il modulo Eventi
INSERT INTO `zz_views` (`id`, `id_module`, `name`, `query`, `order`, `visible`, `format`, `default`) VALUES
(NULL, (SELECT `id` FROM `zz_modules` WHERE `name` = 'Eventi'), 'Data fine', 'zz_events.data_fine', 5, 1, 1, 0);

INSERT INTO `zz_views_lang` (`id_lang`, `id_record`, `title`) VALUES
(1, (SELECT `id` FROM `zz_views` WHERE `id_module` = (SELECT `id` FROM `zz_modules` WHERE `name` = 'Eventi') AND `name` = 'Data fine'), 'Data fine'),
(2, (SELECT `id` FROM `zz_views` WHERE `id_module` = (SELECT `id` FROM `zz_modules` WHERE `name` = 'Eventi') AND `name` = 'Data fine'), 'End date');

ALTER TABLE `in_stati_intervento`
ADD COLUMN `sort_order` INT UNSIGNED NOT NULL DEFAULT 0 AFTER `id`;

UPDATE `zz_modules` SET `options` = 'SELECT\r\n |select|\r\nFROM \r\n `in_stati_intervento`\r\n LEFT JOIN `in_stati_intervento_lang` ON (`in_stati_intervento_lang`.`id_record` = `in_stati_intervento`.`id` AND `in_stati_intervento_lang`.|lang|)\r\nWHERE \r\n 1=1 AND `deleted_at` IS NULL \r\nHAVING \r\n 2=2\r\nORDER BY `sort_order`, `title`' WHERE `zz_modules`.`id` = 10;
-- Aggiunta campo id_sede alle righe dei documenti che movimentano il magazzino
ALTER TABLE `co_righe_documenti` ADD `id_sede` INT NOT NULL;
ALTER TABLE `dt_righe_ddt` ADD `id_sede` INT NOT NULL;
ALTER TABLE `in_righe_interventi` ADD `id_sede` INT NOT NULL;

-- Aggiunta segmento in anagrafiche per visualizzazione eliminate
INSERT INTO `zz_segments` (`id`, `id_module`, `name`, `clause`, `position`, `pattern`, `note`, `dicitura_fissa`, `predefined`, `predefined_accredito`, `predefined_addebito`, `autofatture`, `for_fe`, `is_sezionale`, `is_fiscale`) VALUES 
(NULL, (SELECT id FROM zz_modules WHERE `name` = 'Anagrafiche'), 'Attive', '1=1 AND an_anagrafiche.deleted_at IS NULL', 'WHR', '####', '', '', '1', '0', '0', '0', '0', '0', '0'),
(NULL, (SELECT id FROM zz_modules WHERE `name` = 'Anagrafiche'), 'Eliminate', '1=1 AND an_anagrafiche.deleted_at IS NOT NULL', 'WHR', '####', '', '', '0', '0', '0', '0', '0', '0', '0'),
(NULL, (SELECT id FROM zz_modules WHERE `name` = 'Anagrafiche'), 'Tutte', '1=1', 'WHR', '####', '', '', '0', '0', '0', '0', '0', '0', '0');

INSERT INTO `zz_segments_lang` (`id`, `id_lang`, `id_record`, `title`) VALUES
(NULL, '1', (SELECT `id` FROM `zz_segments` WHERE `id_module` = (SELECT id FROM zz_modules WHERE `name` = 'Anagrafiche') AND `name` = 'Attive'), 'Attive'),
(NULL, '2', (SELECT `id` FROM `zz_segments` WHERE `id_module` = (SELECT id FROM zz_modules WHERE `name` = 'Anagrafiche') AND `name` = 'Attive'), 'Active'),
(NULL, '1', (SELECT `id` FROM `zz_segments` WHERE `id_module` = (SELECT id FROM zz_modules WHERE `name` = 'Anagrafiche') AND `name` = 'Tutte'), 'Tutte'),
(NULL, '2', (SELECT `id` FROM `zz_segments` WHERE `id_module` = (SELECT id FROM zz_modules WHERE `name` = 'Anagrafiche') AND `name` = 'Tutte'), 'All'),
(NULL, '1', (SELECT `id` FROM `zz_segments` WHERE `id_module` = (SELECT id FROM zz_modules WHERE `name` = 'Anagrafiche') AND `name` = 'Eliminate'), 'Eliminate'),
(NULL, '2', (SELECT `id` FROM `zz_segments` WHERE `id_module` = (SELECT id FROM zz_modules WHERE `name` = 'Anagrafiche') AND `name` = 'Eliminate'), 'Deleted');

-- Ampliamento a 4 decimali nella % delle rate dei pagamenti
ALTER TABLE `co_pagamenti` CHANGE `prc` `prc` DECIMAL(7,4) NOT NULL;

-- Registrazione risorse API per preventivi, contratti e relative righe
INSERT INTO `zz_api_resources` (`version`, `type`, `resource`, `class`, `enabled`) VALUES
('v1', 'retrieve', 'preventivi', 'Modules\\Preventivi\\API\\v1\\Preventivi', 1),
('v1', 'create', 'preventivi', 'Modules\\Preventivi\\API\\v1\\Preventivi', 1),
('v1', 'update', 'preventivi', 'Modules\\Preventivi\\API\\v1\\Preventivi', 1),
('v1', 'delete', 'preventivi', 'Modules\\Preventivi\\API\\v1\\Preventivi', 1),
('v1', 'retrieve', 'righe_preventivo', 'Modules\\Preventivi\\API\\v1\\Righe', 1),
('v1', 'create', 'righe_preventivo', 'Modules\\Preventivi\\API\\v1\\Righe', 1),
('v1', 'update', 'righe_preventivo', 'Modules\\Preventivi\\API\\v1\\Righe', 1),
('v1', 'delete', 'righe_preventivo', 'Modules\\Preventivi\\API\\v1\\Righe', 1),
('v1', 'retrieve', 'contratti', 'Modules\\Contratti\\API\\v1\\Contratti', 1),
('v1', 'create', 'contratti', 'Modules\\Contratti\\API\\v1\\Contratti', 1),
('v1', 'update', 'contratti', 'Modules\\Contratti\\API\\v1\\Contratti', 1),
('v1', 'delete', 'contratti', 'Modules\\Contratti\\API\\v1\\Contratti', 1),
('v1', 'retrieve', 'righe_contratto', 'Modules\\Contratti\\API\\v1\\Righe', 1),
('v1', 'create', 'righe_contratto', 'Modules\\Contratti\\API\\v1\\Righe', 1),
('v1', 'update', 'righe_contratto', 'Modules\\Contratti\\API\\v1\\Righe', 1),
('v1', 'delete', 'righe_contratto', 'Modules\\Contratti\\API\\v1\\Righe', 1);

-- Aggiunta traduzione task "Pagamento automatico"
INSERT INTO `zz_tasks_lang` (`id_lang`, `id_record`, `title`) VALUES
(1, (SELECT `id` FROM `zz_tasks` WHERE `name`='Pagamento automatico'), 'Pagamento automatico'),
(2, (SELECT `id` FROM `zz_tasks` WHERE `name`='Pagamento automatico'), 'Automatic payment');

-- Widget "Debiti verso fornitori": apertura pop-up con elenco delle rate che compongono l'importo
UPDATE `zz_widgets` SET `more_link` = './modules/fatture/widgets/debiti.php', `more_link_type` = 'popup' WHERE `zz_widgets`.`name` = 'Debiti verso fornitori';
