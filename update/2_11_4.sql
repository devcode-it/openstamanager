-- Indici per gestire Viste fatture vendita con tanti record
ALTER TABLE `co_movimenti` ADD INDEX(`prima_nota`);
ALTER TABLE `co_movimenti` ADD INDEX(`is_insoluto`);
ALTER TABLE `co_movimenti` ADD INDEX(`id_documento`);

-- Correzione delle coordinate fuori dai limiti geografici (latitudine [-90, 90], longitudine [-180, 180])
UPDATE `an_anagrafiche` SET `lat` = NULL WHERE `lat` IS NOT NULL AND (`lat` < -90 OR `lat` > 90);
UPDATE `an_anagrafiche` SET `lng` = NULL WHERE `lng` IS NOT NULL AND (`lng` < -180 OR `lng` > 180);
UPDATE `an_sedi` SET `lat` = NULL WHERE `lat` IS NOT NULL AND (`lat` < -90 OR `lat` > 90);
UPDATE `an_sedi` SET `lng` = NULL WHERE `lng` IS NOT NULL AND (`lng` < -180 OR `lng` > 180);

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
