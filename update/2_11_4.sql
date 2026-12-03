-- Indici per gestire Viste fatture vendita con tanti record
ALTER TABLE `co_movimenti` ADD INDEX(`prima_nota`);
ALTER TABLE `co_movimenti` ADD INDEX(`is_insoluto`);
ALTER TABLE `co_movimenti` ADD INDEX(`id_documento`);

-- Correzione delle coordinate fuori dai limiti geografici (latitudine [-90, 90], longitudine [-180, 180])
UPDATE `an_anagrafiche` SET `lat` = NULL WHERE `lat` IS NOT NULL AND (`lat` < -90 OR `lat` > 90);
UPDATE `an_anagrafiche` SET `lng` = NULL WHERE `lng` IS NOT NULL AND (`lng` < -180 OR `lng` > 180);
UPDATE `an_sedi` SET `lat` = NULL WHERE `lat` IS NOT NULL AND (`lat` < -90 OR `lat` > 90);
UPDATE `an_sedi` SET `lng` = NULL WHERE `lng` IS NOT NULL AND (`lng` < -180 OR `lng` > 180);