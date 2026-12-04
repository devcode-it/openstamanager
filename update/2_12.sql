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

-- Adeguamento Testo Unico IVA (D.Lgs. 19 gennaio 2026, n. 10), efficace dal 1/1/2027
-- Aggiornamento dei riferimenti normativi nelle descrizioni di supporto (etichette):
-- i codici XML (Natura, RegimeFiscale, TipoDocumento) e le aliquote restano invariati.
-- I codici IVA con riferimenti precedenti vengono adeguati nel blocco successivo.

-- Descrizioni dei codici Natura (art. 15 -> art. 29, artt. 7-bis..7-septies -> artt. 15-22, N7 -> artt. 23 e 150)
UPDATE `fe_natura` SET `name` = 'Escluse ex art. 29 D.Lgs. 10/2026' WHERE `codice` = 'N1' AND `name` = 'Escluse ex art. 15';
UPDATE `fe_natura_lang` SET `title` = 'Escluse ex art. 29 D.Lgs. 10/2026' WHERE `id_record` = 'N1' AND `title` = 'Escluse ex art. 15';
UPDATE `fe_natura` SET `name` = 'non soggette ad IVA ai sensi degli artt. 15-22 del D.Lgs. 10/2026' WHERE `codice` = 'N2.1' AND `name` = 'non soggette ad IVA ai sensi degli artt. Da 7 a 7-septies del DPR 633/72';
UPDATE `fe_natura_lang` SET `title` = 'non soggette ad IVA ai sensi degli artt. 15-22 del D.Lgs. 10/2026' WHERE `id_record` = 'N2.1' AND `title` = 'non soggette ad IVA ai sensi degli artt. Da 7 a 7-septies del DPR 633/72';
UPDATE `fe_natura` SET `name` = 'IVA assolta in altro Stato UE (artt. 23 e 150, D.Lgs. 10/2026)' WHERE `codice` = 'N7' AND `name` LIKE 'IVA assolta in altro stato UE%';
UPDATE `fe_natura_lang` SET `title` = 'IVA assolta in altro Stato UE (artt. 23 e 150, D.Lgs. 10/2026)' WHERE `id_record` = 'N7' AND `title` LIKE 'IVA assolta in altro stato UE%';

-- Descrizioni dei regimi fiscali (artt. 34/34-bis -> 133/134, art. 74 -> artt. 140/142, art. 74-ter -> 141,
-- regime del margine DL 41/95 -> artt. 143-148, IVA per cassa -> art. 132, regime forfettario -> art. 157)
UPDATE `fe_regime_fiscale` SET `name` = 'Agricoltura e attività connesse e pesca (artt. 133 e 134, D.Lgs. 10/2026)' WHERE `codice` = 'RF04' AND `name` LIKE 'Agricoltura e attività connesse e pesca%';
UPDATE `fe_regime_fiscale_lang` SET `title` = 'Agricoltura e attività connesse e pesca (artt. 133 e 134, D.Lgs. 10/2026)' WHERE `id_record` = 'RF04' AND `title` LIKE 'Agricoltura e attività connesse e pesca%';
UPDATE `fe_regime_fiscale` SET `name` = 'Vendita sali e tabacchi (art. 140, c. 1, D.Lgs. 10/2026)' WHERE `codice` = 'RF05' AND `name` LIKE 'Vendita sali e tabacchi%';
UPDATE `fe_regime_fiscale_lang` SET `title` = 'Vendita sali e tabacchi (art. 140, c. 1, D.Lgs. 10/2026)' WHERE `id_record` = 'RF05' AND `title` LIKE 'Vendita sali e tabacchi%';
UPDATE `fe_regime_fiscale` SET `name` = 'Commercio fiammiferi (art. 140, c. 1, D.Lgs. 10/2026)' WHERE `codice` = 'RF06' AND `name` LIKE 'Commercio fiammiferi%';
UPDATE `fe_regime_fiscale_lang` SET `title` = 'Commercio fiammiferi (art. 140, c. 1, D.Lgs. 10/2026)' WHERE `id_record` = 'RF06' AND `title` LIKE 'Commercio fiammiferi%';
UPDATE `fe_regime_fiscale` SET `name` = 'Editoria (art. 140, c. 1, D.Lgs. 10/2026)' WHERE `codice` = 'RF07' AND `name` LIKE 'Editoria%';
UPDATE `fe_regime_fiscale_lang` SET `title` = 'Editoria (art. 140, c. 1, D.Lgs. 10/2026)' WHERE `id_record` = 'RF07' AND `title` LIKE 'Editoria%';
UPDATE `fe_regime_fiscale` SET `name` = 'Gestione servizi telefonia pubblica (art. 140, c. 1, D.Lgs. 10/2026)' WHERE `codice` = 'RF08' AND `name` LIKE 'Gestione servizi telefonia pubblica%';
UPDATE `fe_regime_fiscale_lang` SET `title` = 'Gestione servizi telefonia pubblica (art. 140, c. 1, D.Lgs. 10/2026)' WHERE `id_record` = 'RF08' AND `title` LIKE 'Gestione servizi telefonia pubblica%';
UPDATE `fe_regime_fiscale` SET `name` = 'Rivendita documenti di trasporto pubblico e di sosta (art. 140, c. 1, D.Lgs. 10/2026)' WHERE `codice` = 'RF09' AND `name` LIKE 'Rivendita documenti di trasporto pubblico e di sosta%';
UPDATE `fe_regime_fiscale_lang` SET `title` = 'Rivendita documenti di trasporto pubblico e di sosta (art. 140, c. 1, D.Lgs. 10/2026)' WHERE `id_record` = 'RF09' AND `title` LIKE 'Rivendita documenti di trasporto pubblico e di sosta%';
UPDATE `fe_regime_fiscale` SET `name` = 'Intrattenimenti, giochi e altre attività di cui alla tariffa allegata al DPR 640/72 (art. 142, D.Lgs. 10/2026)' WHERE `codice` = 'RF10' AND `name` LIKE 'Intrattenimenti, giochi e altre attività%';
UPDATE `fe_regime_fiscale_lang` SET `title` = 'Intrattenimenti, giochi e altre attività di cui alla tariffa allegata al DPR 640/72 (art. 142, D.Lgs. 10/2026)' WHERE `id_record` = 'RF10' AND `title` LIKE 'Intrattenimenti, giochi e altre attività%';
UPDATE `fe_regime_fiscale` SET `name` = 'Agenzie viaggi e turismo (art. 141, D.Lgs. 10/2026)' WHERE `codice` = 'RF11' AND `name` LIKE 'Agenzie viaggi e turismo%';
UPDATE `fe_regime_fiscale_lang` SET `title` = 'Agenzie viaggi e turismo (art. 141, D.Lgs. 10/2026)' WHERE `id_record` = 'RF11' AND `title` LIKE 'Agenzie viaggi e turismo%';
UPDATE `fe_regime_fiscale` SET `name` = 'Rivendita beni usati, oggetti d’arte, d’antiquariato o da collezione (artt. 143-148, D.Lgs. 10/2026)' WHERE `codice` = 'RF14' AND `name` LIKE 'Rivendita beni usati%';
UPDATE `fe_regime_fiscale_lang` SET `title` = 'Rivendita beni usati, oggetti d’arte, d’antiquariato o da collezione (artt. 143-148, D.Lgs. 10/2026)' WHERE `id_record` = 'RF14' AND `title` LIKE 'Rivendita beni usati%';
UPDATE `fe_regime_fiscale` SET `name` = 'Agenzie di vendite all’asta di oggetti d’arte, antiquariato o da collezione (artt. 143-148, D.Lgs. 10/2026)' WHERE `codice` = 'RF15' AND `name` LIKE 'Agenzie di vendite all%asta%';
UPDATE `fe_regime_fiscale_lang` SET `title` = 'Agenzie di vendite all’asta di oggetti d’arte, antiquariato o da collezione (artt. 143-148, D.Lgs. 10/2026)' WHERE `id_record` = 'RF15' AND `title` LIKE 'Agenzie di vendite all%asta%';
UPDATE `fe_regime_fiscale` SET `name` = 'IVA per cassa P.A. (art. 132, D.Lgs. 10/2026)' WHERE `codice` = 'RF16' AND `name` LIKE 'IVA per cassa P.A.%';
UPDATE `fe_regime_fiscale_lang` SET `title` = 'IVA per cassa P.A. (art. 132, D.Lgs. 10/2026)' WHERE `id_record` = 'RF16' AND `title` LIKE 'IVA per cassa P.A.%';
UPDATE `fe_regime_fiscale` SET `name` = 'IVA per cassa (art. 132, D.Lgs. 10/2026)' WHERE `codice` = 'RF17' AND `name` LIKE 'IVA per cassa%';
UPDATE `fe_regime_fiscale_lang` SET `title` = 'IVA per cassa (art. 132, D.Lgs. 10/2026)' WHERE `id_record` = 'RF17' AND `title` LIKE 'IVA per cassa%';
UPDATE `fe_regime_fiscale` SET `name` = 'Regime forfettario (art. 157, D.Lgs. 10/2026)' WHERE `codice` = 'RF19' AND `name` LIKE 'Regime forfettario%';
UPDATE `fe_regime_fiscale_lang` SET `title` = 'Regime forfettario (art. 157, D.Lgs. 10/2026)' WHERE `id_record` = 'RF19' AND `title` LIKE 'Regime forfettario%';

-- Descrizioni dei tipi documento (TD19: art. 17 -> art. 64; TD26: rimozione del riferimento abrogato)
UPDATE `fe_tipi_documento` SET `name` = 'Integrazione/autofattura per acquisto di beni (art. 64, D.Lgs. 10/2026)' WHERE `codice` = 'TD19' AND `name` = 'Integrazione/autofattura per acquisto di beni ex art.17 c.2 DPR 633/72';
UPDATE `fe_tipi_documento_lang` SET `title` = 'Integrazione/autofattura per acquisto di beni (art. 64, D.Lgs. 10/2026)' WHERE `id_record` = 'TD19' AND `title` = 'Integrazione/autofattura per acquisto di beni ex art.17 c.2 DPR 633/72';
UPDATE `co_tipi_documento` SET `name` = 'Integrazione/autofattura per acquisto di beni (art. 64, D.Lgs. 10/2026)' WHERE `codice_tipo_documento_fe` = 'TD19' AND `name` = 'Integrazione/autofattura per acquisto di beni ex art.17 c.2 DPR 633/72';
UPDATE `co_tipi_documento_lang` SET `title` = 'Integrazione/autofattura per acquisto di beni (art. 64, D.Lgs. 10/2026)' WHERE `id_record` IN (SELECT `id` FROM `co_tipi_documento` WHERE `codice_tipo_documento_fe` = 'TD19') AND `title` = 'Integrazione/autofattura per acquisto di beni ex art.17 c.2 DPR 633/72';
UPDATE `fe_tipi_documento` SET `name` = 'Cessione di beni ammortizzabili e per passaggi interni' WHERE `codice` = 'TD26' AND `name` = 'Cessione di beni ammortizzabili e per passaggi interni (ex art.36 DPR 633/72)';
UPDATE `fe_tipi_documento_lang` SET `title` = 'Cessione di beni ammortizzabili e per passaggi interni' WHERE `id_record` = 'TD26' AND `title` = 'Cessione di beni ammortizzabili e per passaggi interni (ex art.36 DPR 633/72)';
UPDATE `co_tipi_documento` SET `name` = 'Cessione di beni ammortizzabili e per passaggi interni' WHERE `codice_tipo_documento_fe` = 'TD26' AND `name` = 'Cessione di beni ammortizzabili e per passaggi interni (ex art.36 DPR 633/72)';
UPDATE `co_tipi_documento_lang` SET `title` = 'Cessione di beni ammortizzabili e per passaggi interni' WHERE `id_record` IN (SELECT `id` FROM `co_tipi_documento` WHERE `codice_tipo_documento_fe` = 'TD26') AND `title` = 'Cessione di beni ammortizzabili e per passaggi interni (ex art.36 DPR 633/72)';

-- Adeguamento Testo Unico IVA: sostituzione dei codici IVA con riferimenti normativi precedenti
-- (DPR 633/72, DL 331/93, DL 41/95, L. 190/2014, D.Lgs. 83/2021) secondo la tavola di concordanza
-- con il D.Lgs. 19 gennaio 2026, n. 10, efficace dal 1/1/2027.
-- Per ogni codice attivo interessato viene creato un nuovo codice con la citazione aggiornata e il
-- precedente viene storicizzato (deleted_at), preservando descrizioni e diciture di fatture ed
-- esportazioni XML precedenti; le fattispecie prive di corrispondenza certa non vengono modificate
-- (i riferimenti agli articoli abrogati continuano a valere ai sensi dell'art. 170 del D.Lgs. 10/2026).
-- Aliquote, esigibilita e codici Natura XML restano invariati.
-- Il blocco e idempotente (eseguito di nuovo durante l'aggiornamento alla 2.12 non ha effetti) e puo
-- essere eseguito manualmente, in anticipo, anche su installazioni non ancora aggiornate alla 2.12.
DROP TEMPORARY TABLE IF EXISTS `tmp_iva_2027`;

CREATE TEMPORARY TABLE `tmp_iva_2027` (
    `vecchio` VARCHAR(255) NOT NULL,
    `nuovo` VARCHAR(255) NOT NULL,
    PRIMARY KEY (`vecchio`)
);

INSERT INTO `tmp_iva_2027` (`vecchio`, `nuovo`) VALUES
('Art.1 c.54-89 L. 190/2014 e succ. modifiche (regime forfettario)', 'Art. 157 D.Lgs. 10/2026 (regime forfettario)'),
('Regime OSS, D.Lgs. 83/2021', 'Regime OSS (artt. 149-153 D.Lgs. 10/2026)'),
('Non soggetta ad IVA ai sensi degli artt. Da 7 a 7-septies del DPR 633/72', 'Non soggetta ad IVA ai sensi dell''art. 15 del D.Lgs. 10/2026'),
('Art.7 sexies, septies DPR 633/1972', 'Artt. 20 e 22 D.Lgs. 10/2026'),
('Art.7 bis DPR 633/1972', 'Art. 15 D.Lgs. 10/2026'),
('Art.7 ter  DPR 633/1972', 'Art. 17 D.Lgs. 10/2026'),
('Art.7 quater DPR 633/1972', 'Art. 18 D.Lgs. 10/2026'),
('Art.7 quinquies DPR 633/1972', 'Art. 19 D.Lgs. 10/2026'),
('Fuori campo Iva art. 2 DPR 633/1972', 'Fuori campo Iva art. 5 D.Lgs. 10/2026'),
('Fuori campo Iva art. 3 DPR 633/1972', 'Fuori campo Iva art. 10 D.Lgs. 10/2026'),
('Art.8 c.1 lett.a DPR 633/1972', 'Art. 45 c.1 lett. a) D.Lgs. 10/2026'),
('Art.8 c.1 lett.b DPR 633/1972', 'Art. 45 c.1 lett. b) D.Lgs. 10/2026'),
('Non imp. art. 8 c.1 lett. b-bis  DPR 633/1972', 'Non imp. art. 45 c.1 lett. c) D.Lgs. 10/2026'),
('Non imp. art.9 c.2 DPR 633/1972', 'Non imp. art. 49 c.2 D.Lgs. 10/2026'),
('Non imp. art.41 DL 331/93', 'Non imp. art. 39 D.Lgs. 10/2026'),
('Art. 8 bis DPR 633/1972', 'Art. 48 D.Lgs. 10/2026'),
('Non imp. art. 8 bis c.2 DPR 633/1972', 'Non imp. art. 48 c.2 D.Lgs. 10/2026'),
('Non imp. art. 8 c.1 lett. c DPR 633/1972', 'Non imp. art. 45 c.1 lett. d) D.Lgs. 10/2026'),
('Art.9 c.1 DPR 633/1972', 'Art. 49 c.1 D.Lgs. 10/2026'),
('Art. 71 DPR 633/1972', 'Art. 50 D.Lgs. 10/2026'),
('Es. art.10 n.11', 'Es. art. 37 n. 11 D.Lgs. 10/2026'),
('Es. art.10 n.18', 'Es. art. 37 n. 18 D.Lgs. 10/2026'),
('Es.art.10 n.27q', 'Es. art. 37 n. 27q D.Lgs. 10/2026'),
('Es.art.10 n.1/9', 'Es. art. 37 n. 1/9 D.Lgs. 10/2026'),
('Esente art. 10', 'Esente art. 37 D.Lgs. 10/2026'),
('Escluso art. 15', 'Escluso art. 29 D.Lgs. 10/2026'),
('N.I. art.74 ter', 'N.I. art. 141 D.Lgs. 10/2026'),
('Escluso Art.74 ter D.P.R. 633/72', 'Escluso art. 141 D.Lgs. 10/2026'),
('DL41/95 art.36', 'Regime del margine artt. 143-148 D.Lgs. 10/2026'),
('Art. 74 co. 8 del DPR 633/72', 'Art. 139 co. 8 del D.Lgs. 10/2026'),
('Art. 17 co. 5 del DPR 633/72', 'Art. 64 co. 5 del D.Lgs. 10/2026'),
('Art. 17 co. 6 lett. a) del DPR 633/72', 'Art. 64 co. 6 lett. a) del D.Lgs. 10/2026'),
('Art. 17 co. 6 lett. a-bis) del DPR 633/72', 'Art. 64 co. 6 lett. b) del D.Lgs. 10/2026'),
('Art. 17 co. 6 lett. a-ter) del DPR 633/72', 'Art. 64 co. 6 lett. c) del D.Lgs. 10/2026'),
('Art. 17 co. 6 lett. b) del DPR 633/72', 'Art. 64 co. 6 del D.Lgs. 10/2026'),
('Art. 17 co. 6 lett. c) del DPR 633/72', 'Art. 64 co. 6 del D.Lgs. 10/2026'),
('Art. 17 co. 6 lett. d-bis) del DPR 633/72', 'Art. 64 co. 6 del D.Lgs. 10/2026'),
('Art. 17 co. 6 lett. d-ter) del DPR 633/72', 'Art. 64 co. 6 del D.Lgs. 10/2026');

SET @iva2027_codice = (SELECT COALESCE(MAX(CAST(`codice` AS UNSIGNED)), 0) FROM `co_iva` WHERE `deleted_at` IS NULL);

-- Creazione dei nuovi codici IVA sostitutivi
INSERT INTO `co_iva` (`name`, `percentuale`, `indetraibile`, `esente`, `dicitura`, `codice_natura_fe`, `codice`, `esigibilita`, `default`, `enabled`)
SELECT
    REPLACE(`c`.`name`, `t`.`vecchio`, `t`.`nuovo`),
    `c`.`percentuale`,
    `c`.`indetraibile`,
    `c`.`esente`,
    `c`.`dicitura`,
    `c`.`codice_natura_fe`,
    COALESCE(`c`.`codice`, 0) + @iva2027_codice,
    `c`.`esigibilita`,
    `c`.`default`,
    `c`.`enabled`
FROM `co_iva` `c`
    INNER JOIN `tmp_iva_2027` `t` ON `c`.`name` LIKE CONCAT('%', `t`.`vecchio`, '%')
WHERE `c`.`deleted_at` IS NULL;

-- Riproduzione delle traduzioni per i nuovi codici
INSERT INTO `co_iva_lang` (`id_lang`, `id_record`, `title`)
SELECT `cl`.`id_lang`, `n`.`id`, `n`.`name`
FROM `co_iva_lang` `cl`
    INNER JOIN `co_iva` `o` ON `o`.`id` = `cl`.`id_record` AND `o`.`deleted_at` IS NULL
    INNER JOIN `tmp_iva_2027` `t` ON `o`.`name` LIKE CONCAT('%', `t`.`vecchio`, '%')
    INNER JOIN `co_iva` `n` ON `n`.`codice` = COALESCE(`o`.`codice`, 0) + @iva2027_codice AND `n`.`deleted_at` IS NULL
WHERE NOT EXISTS (SELECT 1 FROM `co_iva_lang` `x` WHERE `x`.`id_lang` = `cl`.`id_lang` AND `x`.`id_record` = `n`.`id`);

-- Storicizzazione dei codici sostituiti
UPDATE `co_iva` `c`
    INNER JOIN `tmp_iva_2027` `t` ON `c`.`name` LIKE CONCAT('%', `t`.`vecchio`, '%')
SET `c`.`deleted_at` = NOW()
WHERE `c`.`deleted_at` IS NULL;

-- Ricollegamento delle impostazioni IVA ai nuovi codici
UPDATE `zz_settings` `s`
    INNER JOIN `co_iva` `o` ON `o`.`id` = CAST(`s`.`valore` AS UNSIGNED) AND `o`.`deleted_at` IS NOT NULL
    INNER JOIN `tmp_iva_2027` `t` ON `o`.`name` LIKE CONCAT('%', `t`.`vecchio`, '%')
    INNER JOIN `co_iva` `n` ON `n`.`codice` = COALESCE(`o`.`codice`, 0) + @iva2027_codice AND `n`.`deleted_at` IS NULL
SET `s`.`valore` = `n`.`id`
WHERE `s`.`nome` IN ('Iva predefinita', 'Iva da applicare su marca da bollo', 'Iva per lettere d''intento');

-- Ricollegamento dei default IVA di anagrafiche e articoli ai nuovi codici
UPDATE `an_anagrafiche` `a`
    INNER JOIN `co_iva` `o` ON `o`.`id` = `a`.`id_iva_vendite` AND `o`.`deleted_at` IS NOT NULL
    INNER JOIN `tmp_iva_2027` `t` ON `o`.`name` LIKE CONCAT('%', `t`.`vecchio`, '%')
    INNER JOIN `co_iva` `n` ON `n`.`codice` = COALESCE(`o`.`codice`, 0) + @iva2027_codice AND `n`.`deleted_at` IS NULL
SET `a`.`id_iva_vendite` = `n`.`id`;

UPDATE `an_anagrafiche` `a`
    INNER JOIN `co_iva` `o` ON `o`.`id` = `a`.`id_iva_acquisti` AND `o`.`deleted_at` IS NOT NULL
    INNER JOIN `tmp_iva_2027` `t` ON `o`.`name` LIKE CONCAT('%', `t`.`vecchio`, '%')
    INNER JOIN `co_iva` `n` ON `n`.`codice` = COALESCE(`o`.`codice`, 0) + @iva2027_codice AND `n`.`deleted_at` IS NULL
SET `a`.`id_iva_acquisti` = `n`.`id`;

UPDATE `mg_articoli` `a`
    INNER JOIN `co_iva` `o` ON `o`.`id` = `a`.`id_iva_vendita` AND `o`.`deleted_at` IS NOT NULL
    INNER JOIN `tmp_iva_2027` `t` ON `o`.`name` LIKE CONCAT('%', `t`.`vecchio`, '%')
    INNER JOIN `co_iva` `n` ON `n`.`codice` = COALESCE(`o`.`codice`, 0) + @iva2027_codice AND `n`.`deleted_at` IS NULL
SET `a`.`id_iva_vendita` = `n`.`id`;

DROP TEMPORARY TABLE IF EXISTS `tmp_iva_2027`;
