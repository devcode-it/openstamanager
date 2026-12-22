-- Indici per gestire Viste fatture vendita con tanti record
ALTER TABLE `co_movimenti` ADD INDEX(`prima_nota`);
ALTER TABLE `co_movimenti` ADD INDEX(`is_insoluto`);
ALTER TABLE `co_movimenti` ADD INDEX(`id_documento`);

-- Correzione delle coordinate fuori dai limiti geografici (latitudine [-90, 90], longitudine [-180, 180])
UPDATE `an_anagrafiche` SET `lat` = NULL WHERE `lat` IS NOT NULL AND (`lat` < -90 OR `lat` > 90);
UPDATE `an_anagrafiche` SET `lng` = NULL WHERE `lng` IS NOT NULL AND (`lng` < -180 OR `lng` > 180);
UPDATE `an_sedi` SET `lat` = NULL WHERE `lat` IS NOT NULL AND (`lat` < -90 OR `lat` > 90);
UPDATE `an_sedi` SET `lng` = NULL WHERE `lng` IS NOT NULL AND (`lng` < -180 OR `lng` > 180);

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

-- Creazione dei nuovi codici IVA sostitutivi
INSERT INTO `co_iva` (`name`, `percentuale`, `indetraibile`, `esente`, `dicitura`, `codice_natura_fe`, `codice`, `esigibilita`, `default`, `enabled`)
SELECT
    REPLACE(`c`.`name`, `t`.`vecchio` COLLATE utf8mb4_general_ci, `t`.`nuovo` COLLATE utf8mb4_general_ci),
    `c`.`percentuale`,
    `c`.`indetraibile`,
    `c`.`esente`,
    `c`.`dicitura`,
    `c`.`codice_natura_fe`,
    1000000 + `c`.`id`,
    `c`.`esigibilita`,
    `c`.`default`,
    `c`.`enabled`
FROM `co_iva` `c`
    INNER JOIN (
        SELECT 'Art.1 c.54-89 L. 190/2014 e succ. modifiche (regime forfettario)' AS `vecchio`, 'Art. 157 D.Lgs. 10/2026 (regime forfettario)' AS `nuovo`
        UNION ALL SELECT 'Regime OSS, D.Lgs. 83/2021', 'Regime OSS (artt. 149-153 D.Lgs. 10/2026)'
        UNION ALL SELECT 'Non soggetta ad IVA ai sensi degli artt. Da 7 a 7-septies del DPR 633/72', 'Non soggetta ad IVA ai sensi dell''art. 15 del D.Lgs. 10/2026'
        UNION ALL SELECT 'Art.7 sexies, septies DPR 633/1972', 'Artt. 20 e 22 D.Lgs. 10/2026'
        UNION ALL SELECT 'Art.7 bis DPR 633/1972', 'Art. 15 D.Lgs. 10/2026'
        UNION ALL SELECT 'Art.7 ter  DPR 633/1972', 'Art. 17 D.Lgs. 10/2026'
        UNION ALL SELECT 'Art.7 quater DPR 633/1972', 'Art. 18 D.Lgs. 10/2026'
        UNION ALL SELECT 'Art.7 quinquies DPR 633/1972', 'Art. 19 D.Lgs. 10/2026'
        UNION ALL SELECT 'Fuori campo Iva art. 2 DPR 633/1972', 'Fuori campo Iva art. 5 D.Lgs. 10/2026'
        UNION ALL SELECT 'Fuori campo Iva art. 3 DPR 633/1972', 'Fuori campo Iva art. 10 D.Lgs. 10/2026'
        UNION ALL SELECT 'Art.8 c.1 lett.a DPR 633/1972', 'Art. 45 c.1 lett. a) D.Lgs. 10/2026'
        UNION ALL SELECT 'Art.8 c.1 lett.b DPR 633/1972', 'Art. 45 c.1 lett. b) D.Lgs. 10/2026'
        UNION ALL SELECT 'Non imp. art. 8 c.1 lett. b-bis  DPR 633/1972', 'Non imp. art. 45 c.1 lett. c) D.Lgs. 10/2026'
        UNION ALL SELECT 'Non imp. art.9 c.2 DPR 633/1972', 'Non imp. art. 49 c.2 D.Lgs. 10/2026'
        UNION ALL SELECT 'Non imp. art.41 DL 331/93', 'Non imp. art. 39 D.Lgs. 10/2026'
        UNION ALL SELECT 'Art. 8 bis DPR 633/1972', 'Art. 48 D.Lgs. 10/2026'
        UNION ALL SELECT 'Non imp. art. 8 bis c.2 DPR 633/1972', 'Non imp. art. 48 c.2 D.Lgs. 10/2026'
        UNION ALL SELECT 'Non imp. art. 8 c.1 lett. c DPR 633/1972', 'Non imp. art. 45 c.1 lett. d) D.Lgs. 10/2026'
        UNION ALL SELECT 'Art.9 c.1 DPR 633/1972', 'Art. 49 c.1 D.Lgs. 10/2026'
        UNION ALL SELECT 'Art. 71 DPR 633/1972', 'Art. 50 D.Lgs. 10/2026'
        UNION ALL SELECT 'Es. art.10 n.11', 'Es. art. 37 n. 11 D.Lgs. 10/2026'
        UNION ALL SELECT 'Es. art.10 n.18', 'Es. art. 37 n. 18 D.Lgs. 10/2026'
        UNION ALL SELECT 'Es.art.10 n.27q', 'Es. art. 37 n. 27q D.Lgs. 10/2026'
        UNION ALL SELECT 'Es.art.10 n.1/9', 'Es. art. 37 n. 1/9 D.Lgs. 10/2026'
        UNION ALL SELECT 'Esente art. 10', 'Esente art. 37 D.Lgs. 10/2026'
        UNION ALL SELECT 'Escluso art. 15', 'Escluso art. 29 D.Lgs. 10/2026'
        UNION ALL SELECT 'N.I. art.74 ter', 'N.I. art. 141 D.Lgs. 10/2026'
        UNION ALL SELECT 'Escluso Art.74 ter D.P.R. 633/72', 'Escluso art. 141 D.Lgs. 10/2026'
        UNION ALL SELECT 'DL41/95 art.36', 'Regime del margine artt. 143-148 D.Lgs. 10/2026'
        UNION ALL SELECT 'Art. 74 co. 8 del DPR 633/72', 'Art. 139 co. 8 del D.Lgs. 10/2026'
        UNION ALL SELECT 'Art. 17 co. 5 del DPR 633/72', 'Art. 64 co. 5 del D.Lgs. 10/2026'
        UNION ALL SELECT 'Art. 17 co. 6 lett. a) del DPR 633/72', 'Art. 64 co. 6 lett. a) del D.Lgs. 10/2026'
        UNION ALL SELECT 'Art. 17 co. 6 lett. a-bis) del DPR 633/72', 'Art. 64 co. 6 lett. b) del D.Lgs. 10/2026'
        UNION ALL SELECT 'Art. 17 co. 6 lett. a-ter) del DPR 633/72', 'Art. 64 co. 6 lett. c) del D.Lgs. 10/2026'
        UNION ALL SELECT 'Art. 17 co. 6 lett. b) del DPR 633/72', 'Art. 64 co. 6 del D.Lgs. 10/2026'
        UNION ALL SELECT 'Art. 17 co. 6 lett. c) del DPR 633/72', 'Art. 64 co. 6 del D.Lgs. 10/2026'
        UNION ALL SELECT 'Art. 17 co. 6 lett. d-bis) del DPR 633/72', 'Art. 64 co. 6 del D.Lgs. 10/2026'
        UNION ALL SELECT 'Art. 17 co. 6 lett. d-ter) del DPR 633/72', 'Art. 64 co. 6 del D.Lgs. 10/2026'
    ) `t` ON `c`.`name` LIKE CONCAT('%', `t`.`vecchio` COLLATE utf8mb4_general_ci, '%')
WHERE `c`.`deleted_at` IS NULL;

-- Riproduzione delle traduzioni per i nuovi codici
INSERT INTO `co_iva_lang` (`id_lang`, `id_record`, `title`)
SELECT `cl`.`id_lang`, `n`.`id`, `n`.`name`
FROM `co_iva_lang` `cl`
    INNER JOIN `co_iva` `o` ON `o`.`id` = `cl`.`id_record` AND `o`.`deleted_at` IS NULL
    INNER JOIN `co_iva` `n` ON `n`.`codice` = 1000000 + `o`.`id` AND `n`.`deleted_at` IS NULL
WHERE NOT EXISTS (SELECT 1 FROM `co_iva_lang` `x` WHERE `x`.`id_lang` = `cl`.`id_lang` AND `x`.`id_record` = `n`.`id`);

-- Storicizzazione dei codici sostituiti
UPDATE `co_iva` `o`
    INNER JOIN `co_iva` `n` ON `n`.`codice` = 1000000 + `o`.`id` AND `n`.`deleted_at` IS NULL
SET `o`.`deleted_at` = NOW()
WHERE `o`.`deleted_at` IS NULL;

-- Ricollegamento delle impostazioni IVA ai nuovi codici
UPDATE `zz_settings` `s`
    INNER JOIN `co_iva` `o` ON `o`.`id` = CAST(`s`.`valore` AS UNSIGNED) AND `o`.`deleted_at` IS NOT NULL
    INNER JOIN `co_iva` `n` ON `n`.`codice` = 1000000 + `o`.`id` AND `n`.`deleted_at` IS NULL
SET `s`.`valore` = `n`.`id`
WHERE `s`.`nome` IN ('Iva predefinita', 'Iva da applicare su marca da bollo', 'Iva per lettere d''intento');

-- Ricollegamento dei default IVA di anagrafiche e articoli ai nuovi codici
UPDATE `an_anagrafiche` `a`
    INNER JOIN `co_iva` `o` ON `o`.`id` = `a`.`id_iva_vendite` AND `o`.`deleted_at` IS NOT NULL
    INNER JOIN `co_iva` `n` ON `n`.`codice` = 1000000 + `o`.`id` AND `n`.`deleted_at` IS NULL
SET `a`.`id_iva_vendite` = `n`.`id`;

UPDATE `an_anagrafiche` `a`
    INNER JOIN `co_iva` `o` ON `o`.`id` = `a`.`id_iva_acquisti` AND `o`.`deleted_at` IS NOT NULL
    INNER JOIN `co_iva` `n` ON `n`.`codice` = 1000000 + `o`.`id` AND `n`.`deleted_at` IS NULL
SET `a`.`id_iva_acquisti` = `n`.`id`;

UPDATE `mg_articoli` `a`
    INNER JOIN `co_iva` `o` ON `o`.`id` = `a`.`id_iva_vendita` AND `o`.`deleted_at` IS NOT NULL
    INNER JOIN `co_iva` `n` ON `n`.`codice` = 1000000 + `o`.`id` AND `n`.`deleted_at` IS NULL
SET `a`.`id_iva_vendita` = `n`.`id`;

-- Indici per i join su reference e data
ALTER TABLE `mg_movimenti` ADD INDEX `idx_reference` (`reference_type`, `reference_id`);
ALTER TABLE `mg_movimenti` ADD INDEX `idx_data_created` (`data`, `created_at`);

-- Query della vista Movimenti
UPDATE `zz_modules` SET `options` = "
SELECT
    |select|
FROM
    `mg_movimenti`
    INNER JOIN `mg_articoli` ON `mg_articoli`.`id` = `mg_movimenti`.`id_articolo`
    LEFT JOIN `mg_articoli_lang` ON (`mg_articoli`.`id` = `mg_articoli_lang`.`id_record` AND `mg_articoli_lang`.|lang|)
    LEFT JOIN `an_sedi` ON `mg_movimenti`.`id_sede` = `an_sedi`.`id`
    LEFT JOIN `zz_modules` ON `zz_modules`.`name` = 'Articoli'
    LEFT JOIN `zz_modules_lang` ON (`zz_modules`.`id` = `zz_modules_lang`.`id_record` AND `zz_modules_lang`.|lang|)
    LEFT JOIN `co_documenti` AS `fattura` ON `fattura`.`id` = `mg_movimenti`.`reference_id` AND `mg_movimenti`.`reference_type` = 'Modules\\\\Fatture\\\\Fattura'
    LEFT JOIN `an_anagrafiche` AS `fattura_an` ON `fattura_an`.`id` = `fattura`.`id_anagrafica`
    LEFT JOIN `dt_ddt` AS `ddt` ON `ddt`.`id` = `mg_movimenti`.`reference_id` AND `mg_movimenti`.`reference_type` = 'Modules\\\\DDT\\\\DDT'
    LEFT JOIN `an_anagrafiche` AS `ddt_an` ON `ddt_an`.`id` = `ddt`.`id_anagrafica`
    LEFT JOIN `in_interventi` AS `intervento` ON `intervento`.`id` = `mg_movimenti`.`reference_id` AND `mg_movimenti`.`reference_type` = 'Modules\\\\Interventi\\\\Intervento'
    LEFT JOIN `an_anagrafiche` AS `intervento_an` ON `intervento_an`.`id` = `intervento`.`id_anagrafica`
    LEFT JOIN (SELECT CONCAT('tab_', `zz_plugins`.`id`) AS link FROM `zz_plugins` INNER JOIN `zz_modules` ON `zz_plugins`.`id_module_to` = `zz_modules`.`id` WHERE `zz_modules`.`name` = 'Articoli' AND `zz_plugins`.`name` = 'Movimenti') AS page ON 1=1
WHERE
    1=1 AND `mg_articoli`.`deleted_at` IS NULL
HAVING
    2=2
ORDER BY
    `mg_movimenti`.`data` DESC,
    `mg_movimenti`.`created_at` DESC" WHERE `name` = 'Movimenti';

-- Ripristino codice iva precedente
UPDATE `co_iva` SET `codice` = `codice` - 1000000 WHERE `codice` > 1000000;

-- Colonna Anagrafica su vista Movimenti
UPDATE `zz_views` SET `query` = "IF(`mg_movimenti`.`reference_type` = 'Modules\\\\Fatture\\\\Fattura', `fattura_an`.`ragione_sociale`, IF(`mg_movimenti`.`reference_type` = 'Modules\\\\DDT\\\\DDT', `ddt_an`.`ragione_sociale`, IF(`mg_movimenti`.`reference_type` = 'Modules\\\\Interventi\\\\Intervento', `intervento_an`.`ragione_sociale`, '')))" WHERE `id_module` = (SELECT `id` FROM `zz_modules` WHERE `name` = 'Movimenti') AND `name` = 'Anagrafica';

-- Query vista articoli per colorazione soglia minima
UPDATE `zz_modules` SET `options` = "SELECT
    |select|
FROM
    `mg_articoli`
    LEFT JOIN `mg_articoli_lang` ON (`mg_articoli_lang`.`id_record` = `mg_articoli`.`id` AND `mg_articoli_lang`.|lang|)
    LEFT JOIN `an_anagrafiche` ON `mg_articoli`.`id_fornitore` = `an_anagrafiche`.`id`
    LEFT JOIN `co_iva` ON `mg_articoli`.`id_iva_vendita` = `co_iva`.`id`
    LEFT JOIN (SELECT SUM(`or_righe_ordini`.`qta` - `or_righe_ordini`.`qta_evasa`) AS `qta_impegnata`, `or_righe_ordini`.`id_articolo` FROM `or_righe_ordini` INNER JOIN `or_ordini` ON `or_righe_ordini`.`id_ordine` = `or_ordini`.`id` INNER JOIN `or_tipi_ordine` ON `or_ordini`.`id_tipo_ordine` = `or_tipi_ordine`.`id` INNER JOIN `or_stati_ordine` ON `or_ordini`.`id_stato` = `or_stati_ordine`.`id` WHERE `or_tipi_ordine`.`dir` = 'entrata' AND `or_righe_ordini`.`confermato` = 1 AND `or_stati_ordine`.`impegnato` = 1 GROUP BY `id_articolo`) a ON `a`.`id_articolo` = `mg_articoli`.`id`
    LEFT JOIN (SELECT SUM(`or_righe_ordini`.`qta` - `or_righe_ordini`.`qta_evasa`) AS `qta_ordinata`, `or_righe_ordini`.`id_articolo` FROM `or_righe_ordini` INNER JOIN `or_ordini` ON `or_righe_ordini`.`id_ordine` = `or_ordini`.`id` INNER JOIN `or_tipi_ordine` ON `or_ordini`.`id_tipo_ordine` = `or_tipi_ordine`.`id` INNER JOIN `or_stati_ordine` ON `or_ordini`.`id_stato` = `or_stati_ordine`.`id` WHERE `or_tipi_ordine`.`dir` = 'uscita' AND `or_righe_ordini`.`confermato` = 1 AND `or_stati_ordine`.`impegnato` = 1 GROUP BY `id_articolo`) `ordini_fornitore` ON `ordini_fornitore`.`id_articolo` = `mg_articoli`.`id`
    LEFT JOIN `zz_categorie` ON `mg_articoli`.`id_categoria` = `zz_categorie`.`id`
    LEFT JOIN `zz_categorie_lang` ON (`zz_categorie`.`id` = `zz_categorie_lang`.`id_record` AND `zz_categorie_lang`.|lang|)
    LEFT JOIN `zz_categorie` AS `sottocategorie` ON `mg_articoli`.`id_sottocategoria` = `sottocategorie`.`id`
    LEFT JOIN `zz_categorie_lang` AS `sottocategorie_lang` ON (`sottocategorie`.`id` = `sottocategorie_lang`.`id_record` AND `sottocategorie_lang`.|lang|)
    LEFT JOIN (SELECT `co_iva`.`percentuale` AS `perc`, `co_iva`.`id`, `zz_settings`.`nome` FROM `co_iva` INNER JOIN `zz_settings` ON `co_iva`.`id` = `zz_settings`.`valore`) AS iva ON `iva`.`nome` = 'Iva predefinita'
    LEFT JOIN `mg_scorte_sedi` ON `mg_scorte_sedi`.`id_articolo` = `mg_articoli`.`id`
    LEFT JOIN (SELECT CASE WHEN MAX(`threshold_qta`) > 0 AND MIN(`differenza`) < 0 THEN -1 WHEN MAX(`threshold_qta`) > 0 THEN 1 ELSE 0 END AS `stato_giacenza`, `id_articolo` FROM (SELECT SUM(`mg_movimenti`.`qta`) - COALESCE(`mg_scorte_sedi`.`threshold_qta`, 0) AS `differenza`, COALESCE(`mg_scorte_sedi`.`threshold_qta`, 0) AS `threshold_qta`, `mg_movimenti`.`id_articolo` FROM `mg_movimenti` LEFT JOIN `mg_scorte_sedi` ON (`mg_scorte_sedi`.`id_sede` = `mg_movimenti`.`id_sede` AND `mg_scorte_sedi`.`id_articolo` = `mg_movimenti`.`id_articolo`) GROUP BY `mg_movimenti`.`id_articolo`, `mg_movimenti`.`id_sede`) AS `subquery` GROUP BY `id_articolo`) AS `giacenze` ON `giacenze`.`id_articolo` = `mg_articoli`.`id`
    LEFT JOIN (SELECT mg_articoli.id AS id_articolo, GROUP_CONCAT( mg_articoli_barcode.barcode ORDER BY mg_articoli_barcode.barcode SEPARATOR '<br />' ) AS lista FROM mg_articoli LEFT JOIN mg_articoli_barcode ON mg_articoli_barcode.id_articolo = mg_articoli.id GROUP BY mg_articoli.id) AS barcode ON barcode.id_articolo = mg_articoli.id
    LEFT JOIN `zz_marche` as marca ON `marca`.`id` = `mg_articoli`.`id_marca`
    LEFT JOIN `zz_marche` as modello ON `modello`.`id` = `mg_articoli`.`id_modello`
WHERE
    1=1 AND `mg_articoli`.`deleted_at` IS NULL
GROUP BY
    `mg_articoli`.`id`
HAVING
    2=2
ORDER BY
    `mg_articoli_lang`.`title`" WHERE `name` = "Articoli";