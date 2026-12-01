-- Indici per gestire Viste fatture vendita con tanti record
ALTER TABLE `co_movimenti` ADD INDEX(`prima_nota`);
ALTER TABLE `co_movimenti` ADD INDEX(`is_insoluto`);
ALTER TABLE `co_movimenti` ADD INDEX(`id_documento`); 