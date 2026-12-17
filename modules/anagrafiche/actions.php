<?php

/*
 * OpenSTAManager: il software gestionale open source per l'assistenza tecnica e la fatturazione
 * Copyright (C) DevCode s.r.l.
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program. If not, see <https://www.gnu.org/licenses/>.
 */

include_once __DIR__.'/../../core.php';

use Models\Module;
use Models\PrintTemplate;
use Models\Upload;
use Modules\Anagrafiche\Anagrafica;
//mod maulapi
use Modules\Anagrafiche\Referente;
//fine mod maulapi

switch (post('op')) {
    case 'restore':
        $anagrafica->restore();
        flash()->info(tr('Anagrafica _NAME_ ripristinata correttamente!', [
            '_NAME_' => post('ragione_sociale'),
        ]));

        // no break
    case 'update':
        // Informazioni sulla sede
        $sede = $anagrafica->sedeLegale;
        $sede->indirizzo = post('indirizzo');
        $sede->citta = post('citta');
        $sede->cap = post('cap');
        $sede->provincia = post('provincia');
        $sede->km = post('km');
        $sede->id_nazione = post('id_nazione') ?: null;
        $sede->telefono = post('telefono');
        $sede->cellulare = post('cellulare');
        $sede->fax = post('fax');
        $sede->id_zona = post('id_zona');
        $sede->email = post('email');
        $sede->enable_newsletter = post('enable_newsletter');

        // Informazioni sull'anagrafica
        $anagrafica->codice = post('codice');
        $anagrafica->tipo = post('tipo');
        $anagrafica->codice_destinatario = strtoupper(post('codice_destinatario'));
        $anagrafica->ragione_sociale = post('ragione_sociale');
        $anagrafica->nome = post('nome');
        $anagrafica->cognome = post('cognome');
        $anagrafica->tipo = post('tipo');
        $anagrafica->data_nascita = post('data_nascita') ?: null;
        $anagrafica->luogo_nascita = post('luogo_nascita');
        $anagrafica->sesso = post('sesso');
        $anagrafica->capitale_sociale = post('capitale_sociale') ?: null;
        $anagrafica->pec = post('pec');
        $anagrafica->id_sede_fatturazione = post('id_sede_fatturazione');
        $anagrafica->note = post('note');
        $anagrafica->codice_r_i = post('codice_r_i');
        $anagrafica->codice_rea = strtoupper(post('codice_rea')) ?: null;
        $anagrafica->appoggio_bancario = post('appoggio_bancario');
        $anagrafica->filiale = post('filiale');
        $anagrafica->codice_iban = post('codice_iban');
        $anagrafica->bic = post('bic');
        $anagrafica->dicitura_fissa_fattura = post('dicitura_fissa_fattura');
        $anagrafica->id_pagamento_acquisti = post('id_pagamento_acquisti') ?: null;
        $anagrafica->id_pagamento_vendite = post('id_pagamento_vendite') ?: null;
        $anagrafica->id_piano_sconto_acquisti = post('id_piano_sconto_acquisti') ?: null;
        $anagrafica->id_piano_sconto_vendite = post('id_piano_sconto_vendite') ?: null;
        $anagrafica->id_iva_acquisti = post('id_iva_acquisti') ?: null;
        $anagrafica->id_iva_vendite = post('id_iva_vendite') ?: null;
        $anagrafica->id_banca_acquisti = post('id_banca_acquisti') ?: null;
        $anagrafica->id_banca_vendite = post('id_banca_vendite') ?: null;
        $anagrafica->id_settore = post('id_settore');
        $anagrafica->marche = post('marche');
        $anagrafica->dipendenti = post('dipendenti');
        $anagrafica->macchine = post('macchine');
        $anagrafica->id_agente = post('id_agente');
        $anagrafica->id_provenienza = post('id_provenienza') ?: null;
        $anagrafica->id_relazione = post('id_relazione');
        $anagrafica->sito_web = post('sito_web');
        $anagrafica->iscrizione_tribunale = post('iscrizione_tribunale');
        $anagrafica->n_alboartigiani = post('n_alboartigiani') ?: null;
        $anagrafica->foro_competenza = post('foro_competenza');
        $anagrafica->riferimento_amministrazione = post('riferimento_amministrazione') ?: null;
        $anagrafica->colore = post('colore');
        $anagrafica->id_tipo_intervento_default = post('id_tipo_intervento_default') ?: null;
        $anagrafica->id_dichiarazione_intento_default = post('id_dichiarazione_intento_default') ?: null;
        $anagrafica->id_cliente_finale = post('id_cliente_finale') ?: null;
        $anagrafica->provvigione_default = post('provvigione_default');
        $anagrafica->id_ritenuta_acconto_acquisti = post('id_ritenuta_acconto_acquisti') ?: null;
        $anagrafica->id_ritenuta_acconto_vendite = post('id_ritenuta_acconto_vendite') ?: null;
        $anagrafica->split_payment = post('split_payment');
        $anagrafica->id_listino = post('id_listino') ?: null;
        $anagrafica->tipologie = (array) post('id_tipo_anagrafica');

        $anagrafica->codice_fiscale = strtoupper(post('codice_fiscale'));
        $anagrafica->partita_iva = strtoupper(post('p_iva'));

        $anagrafica->save();

        $dbo->query('DELETE FROM an_anagrafiche_tipi_intervento WHERE id_anagrafica='.prepare($id_record));
        foreach ($idtipiintervento as $id_tipo_intervento) {
            if (!empty($id_tipo_intervento) && $id_tipo_intervento != '-1') {
                $dbo->query('INSERT INTO an_anagrafiche_tipi_intervento(id_tipo_intervento, id_anagrafica) VALUES('.prepare($id_tipo_intervento).', '.prepare($id_record).')');
            }
        }

        if (!empty($_FILES) && !empty($_FILES['logo']['name'])) {
            $upload = Uploads::upload($_FILES['logo'], [
                'name' => 'Logo stampe',
                'category' => 'Immagini',
                'id_module' => $id_module,
                'id_record' => $id_record,
                'key' => 'print_logo',
            ], [
                'thumbnails' => true,
            ]);

            if (empty($upload)) {
                flash()->warning(tr("Errore durante il caricamento del logo!"));
            }
        }

        if (!empty(post('delete_logo'))) {
            $logo = $anagrafica->immagine_upload;
            if (!empty($logo)) {
                $logo->delete();
            }
        }

        // Aggiorno gli agenti collegati
        $idagenti = array_filter((array) post('idagenti'), fn ($value) => $value !== '' && $value !== null);
        $dbo->sync('an_anagrafiche_agenti', ['id_anagrafica' => $id_record], ['id_agente' => $idagenti]);

        flash()->info(tr('Informazioni per l\'anagrafica \"_NAME_\" salvate correttamente.', [
            '_NAME_' => $anagrafica->ragione_sociale,
        ]));

        // Aggiorno il codice anagrafica se non è già presente, altrimenti lo ignoro
        $codice = $anagrafica->codice;
        if (!empty($codice)) {
            $anagrafiche_codice = Anagrafica::where('codice', $codice)
                ->where('id', '!=', $anagrafica->id)
                ->get();
            if (!$anagrafiche_codice->isEmpty()) {
                flash()->warning(tr('Il codice anagrafica _COD_ risulta essere già stato censito.', [
                    '_COD_' => $codice,
                ]));
            }
        }

        // Controllo che il Codice Fiscale non sia già presente
        $codice_fiscale = $anagrafica->codice_fiscale;
        if (!empty($codice_fiscale)) {
            $anagrafiche_codice_fiscale = Anagrafica::where('codice_fiscale', $codice_fiscale)
                ->where('id', '!=', $anagrafica->id)
                ->get();
            if (!$anagrafiche_codice_fiscale->isEmpty()) {
                $message = tr('Il codice fiscale _COD_ risulta essere già stato censito.', [
                    '_COD_' => $codice_fiscale,
                ]);

                // Ottimizzazione: usa pluck() per ottenere i dati necessari
                $links = $anagrafiche_codice_fiscale->map(fn ($anagrafica_singola) => '<li>'.Modules::link('Anagrafiche', $anagrafica_singola->id, $anagrafica_singola->ragione_sociale).'</li>')->toArray();

                flash()->warning($message.'<ul>'.implode('', $links).'</ul>');
            }
        }

        // Controllo che la Partita IVA non sia già presente
        $partita_iva = $anagrafica->partita_iva;
        if (!empty($partita_iva)) {
            $anagrafiche_partita_iva = Anagrafica::where('p_iva', $partita_iva)
                ->where('id', '!=', $anagrafica->id)
                ->get();
            if (!$anagrafiche_partita_iva->isEmpty()) {
                $message = tr('La partita IVA _IVA_ risulta essere già stato censita.', [
                    '_IVA_' => $partita_iva,
                ]);

                // Ottimizzazione: usa pluck() per ottenere i dati necessari
                $links = $anagrafiche_partita_iva->map(fn ($anagrafica_singola) => '<li>'.Modules::link('Anagrafiche', $anagrafica_singola->id, $anagrafica_singola->ragione_sociale).'</li>')->toArray();

                flash()->warning($message.'<ul>'.implode('', $links).'</ul>');
            }

            $vat_number = is_numeric($partita_iva) ? $anagrafica->nazione->iso2.$partita_iva : $partita_iva;
            $check_vat_number = Validate::isValidVatNumber($vat_number);
            if (empty($check_vat_number['valid-format'])) {
                flash()->warning(tr('La partita IVA _IVA_ potrebbe non essere valida.', [
                    '_IVA_' => $partita_iva,
                ]));
            }
        }

        // Validazione del Codice Fiscale, solo per anagrafiche Private e Aziende, ignoro controllo se codice fiscale e settato uguale alla p.iva
        if ($anagrafica->tipo != 'Ente pubblico' && !empty($anagrafica->codice_fiscale) && $anagrafica->codice_fiscale != $anagrafica->partita_iva) {
            $check_codice_fiscale = Validate::isValidTaxCode($codice_fiscale);
            if (empty($check_codice_fiscale)) {
                flash()->warning(tr('Il codice fiscale _COD_ potrebbe non essere valido.', [
                    '_COD_' => $codice_fiscale,
                ]));
            }
        }

        break;

    case 'add':
        $id_tipo_anagrafica = (array) post('id_tipo_anagrafica');
        $ragione_sociale = post('ragione_sociale');

        $anagrafica = Anagrafica::build($ragione_sociale, post('nome'), post('cognome'), $id_tipo_anagrafica);
        $id_record = $anagrafica->id;

        // Se ad aggiungere un cliente è un agente, lo imposto come agente di quel cliente
        // Lettura tipologia dell'utente loggato
        $agente_is_logged = false;
        if (!empty($user['id_anagrafica'])) {
            $rs = $dbo->fetchArray('SELECT `title` AS descrizione FROM `an_tipi_anagrafiche` LEFT JOIN `an_tipi_anagrafiche_lang` ON (`an_tipi_anagrafiche`.`id` = `an_tipi_anagrafiche_lang`.`id_record` AND `an_tipi_anagrafiche_lang`.`id_lang` = '.prepare(Models\Locale::getDefault()->id).') INNER JOIN `an_tipi_anagrafiche_anagrafiche` ON `an_tipi_anagrafiche`.`id` = `an_tipi_anagrafiche_anagrafiche`.`id_tipo_anagrafica` WHERE `id_anagrafica` = '.prepare($user['id_anagrafica']));

            for ($i = 0; $i < count($rs); ++$i) {
                if ($rs[$i]['descrizione'] == 'Agente') {
                    $agente_is_logged = true;
                    $i = count($rs);
                }
            }
        }

        $id_agente = ($agente_is_logged && in_array($id_cliente, $id_tipo_anagrafica)) ? $user['id_anagrafica'] : 0;

        $anagrafica->indirizzo = post('indirizzo');
        $anagrafica->citta = post('citta');
        $anagrafica->cap = post('cap');
        $anagrafica->provincia = post('provincia');
        $anagrafica->telefono = post('telefono');
        $anagrafica->cellulare = post('cellulare');
        $anagrafica->email = post('email');
        $anagrafica->id_agente = $id_agente ?: null;
        $anagrafica->pec = post('pec');
        $anagrafica->tipo = post('tipo');
        $anagrafica->id_nazione = post('id_nazione') ?: null;
        $anagrafica->codice_destinatario = strtoupper(post('codice_destinatario')) ?: null;

        $anagrafica->codice_fiscale = strtoupper(post('codice_fiscale'));
        $anagrafica->partita_iva = strtoupper(post('p_iva'));

        $anagrafica->save();

        //mod maulapi
        // Se sono stati forniti dati per il referente, li salvo nella tabella an_referenti
        if (!empty(post('referente_nome')) || !empty(post('referente_cellulare')) || !empty(post('referente_email')) || !empty(post('referente_mansione'))) {
            try {
                // Normalizzo l'id mansione (se presente)
                $id_mansione = (!empty(post('referente_mansione')) && post('referente_mansione') != '-1') ? post('referente_mansione') : null;

                // Creo il referente (build salva già il record)
                //$referente = Referente::build($anagrafica->id, post('referente_nome') ?: null,
                //$id_mansione);
                $referente = Referente::build($anagrafica->id, post('referente_nome') ?: null, $id_mansione, 0);

                // Aggiungo i campi opzionali e salvo (build() esegue già save, ma risalvo per sicurezza dopo aver settato gli altri campi)
                if (!empty(post('referente_cellulare'))) {
                    $referente->telefono = post('referente_cellulare');
                }
                if (!empty(post('referente_email'))) {
                    $referente->email = post('referente_email');
                }
                $referente->save();
            } catch (\Throwable $e) {
                // Non bloccare la creazione dell'anagrafica: loggare l'errore e mostrare warning
                \error_log('Errore salvataggio referente: '.$e->getMessage());
                flash()->warning(tr('Impossibile salvare il referente:').' '.$e->getMessage());
            }
        }
        //fine mod maulapi

        if ($anagrafica->isAzienda()) {
            flash()->info(tr('Anagrafica Azienda impostata come predefinita').'. '.tr('Per ulteriori informazioni, visitare "Strumenti -> Impostazioni -> Generali"'));
        }

        // Lettura tipologia della nuova anagrafica
        if (isAjaxRequest()) {
            echo json_encode(['id' => $id_record, 'text' => $anagrafica->ragione_sociale]);
        }

        $descrizioni_tipi = $anagrafica->tipi()->get();
        foreach ($descrizioni_tipi as $tipo) {
            $tipi[] = $tipo->getTranslation('title');
        }

        flash()->info(tr('Aggiunta nuova anagrafica di tipo _TYPE_', [
            '_TYPE_' => '"'.implode(', ', $tipi).'"',
        ]));

        // Controllo che il Codice Fiscale non sia già presente
        $codice_fiscale = $anagrafica->codice_fiscale;
        if (!empty($codice_fiscale)) {
            $anagrafiche_codice_fiscale = Anagrafica::where('codice_fiscale', $codice_fiscale)
                ->where('id', '!=', $anagrafica->id)
                ->get();
            if (!$anagrafiche_codice_fiscale->isEmpty()) {
                $message = tr('Attenzione: il codice fiscale _COD_ è già stato censito', [
                    '_COD_' => $codice_fiscale,
                ]);

                // Ottimizzazione: usa pluck() per ottenere i dati necessari
                $links = $anagrafiche_codice_fiscale->map(fn ($anagrafica_singola) => '<li>'.Modules::link('Anagrafiche', $anagrafica_singola->id, $anagrafica_singola->ragione_sociale).'</li>')->toArray();

                flash()->warning($message.'<ul>'.implode('', $links).'</ul>');
            }
        }

        // Controllo che la Partita IVA non sia già presente
        $partita_iva = $anagrafica->partita_iva;
        if (!empty($partita_iva)) {
            $anagrafiche_partita_iva = Anagrafica::where('p_iva', $partita_iva)
                ->where('id', '!=', $anagrafica->id)
                ->get();
            if (!$anagrafiche_partita_iva->isEmpty()) {
                $message = tr('La partita IVA _IVA_ è già stata censita', [
                    '_IVA_' => $partita_iva,
                ]);

                // Ottimizzazione: usa pluck() per ottenere i dati necessari
                $links = $anagrafiche_partita_iva->map(fn ($anagrafica_singola) => '<li>'.Modules::link('Anagrafiche', $anagrafica_singola->id, $anagrafica_singola->ragione_sociale).'</li>')->toArray();

                flash()->warning($message.'<ul>'.implode('', $links).'</ul>');
            }

            $vat_number = is_numeric($partita_iva) ? $anagrafica->nazione->iso2.$partita_iva : $partita_iva;
            $check_vat_number = Validate::isValidVatNumber($vat_number);
            if (empty($check_vat_number['valid-format'])) {
                flash()->warning(tr('La partita IVA _IVA_ potrebbe non essere valida', [
                    '_IVA_' => $partita_iva,
                ]));
            }
        }

        // Validazione del Codice Fiscale, solo per anagrafiche Private e Aziende, ignoro controllo se codice fiscale e settato uguale alla p.iva
        if ($anagrafica->tipo != 'Ente pubblico' && !empty($anagrafica->codice_fiscale) && !empty($anagrafica->partita_iva) && $anagrafica->codice_fiscale != $anagrafica->partita_iva) {
            $check_codice_fiscale = Validate::isValidTaxCode($codice_fiscale);
            if (empty($check_codice_fiscale)) {
                flash()->warning(tr('Il codice fiscale _COD_ potrebbe non essere valido.', [
                    '_COD_' => $codice_fiscale,
                ]));
            }
        }

        break;

        // Informazioni sulla posizione della sede
    case 'posizione':
        $lat = str_replace(',', '.', trim((string) post('lat')));
        $lng = str_replace(',', '.', trim((string) post('lng')));

        // Controllo dei limiti geografici: latitudine [-90, 90], longitudine [-180, 180]
        if (!empty($lat) || !empty($lng)) {
            $lat_valida = is_numeric($lat) && $lat >= -90 && $lat <= 90;
            $lng_valida = is_numeric($lng) && $lng >= -180 && $lng <= 180;

            if (!$lat_valida || !$lng_valida) {
                flash()->error(tr('Coordinate non valide: la latitudine deve essere compresa tra -90 e 90, la longitudine tra -180 e 180.'));

                break;
            }
        }

        $sede = $anagrafica->sedeLegale;
        $sede->gaddress = post('gaddress');
        $sede->lat = $lat;
        $sede->lng = $lng;

        $sede->save();
        break;

    case 'delete':
        // Se l'anagrafica non è l'azienda principale, la disattivo
        if (!$anagrafica->isAzienda()) {
            // $anagrafica->delete();
            $dbo->query('UPDATE an_anagrafiche SET deleted_at = NOW() WHERE id = '.prepare($id_record));

            // Se l'anagrafica è collegata ad un utente lo disabilito
            $dbo->query('UPDATE zz_users SET enabled = 0 WHERE id_anagrafica = '.prepare($id_record));
            // Disabilito anche il token
            $dbo->query('UPDATE zz_tokens SET enabled = 0 WHERE id_utente = '.prepare($id_utente));

            flash()->info(tr('Anagrafica eliminata!'));
        }

        break;

    case 'risolvi_conto':
        $anagrafica = Anagrafica::find($id_record);
        $tipo = post('tipo');

        if ($tipo == 'cliente') {
            $anagrafica->fixCliente($anagrafica);
        } else {
            $anagrafica->fixfornitore($anagrafica);
        }

        break;

    case 'elimina_firma_gdpr':
        // Eliminazione della firma GDPR e del file firmato
        $uploads_firma = Upload::where('id_record', $id_record)
            ->where('id_module', $id_module)
            ->where('key', 'signature_gdpr')
            ->get();

        foreach ($uploads_firma as $upload) {
            $upload->delete();
        }

        $uploads_pdf = Upload::where('id_record', $id_record)
            ->where('id_module', $id_module)
            ->where('name', 'GDPR_firmato')
            ->get();

        foreach ($uploads_pdf as $upload) {
            $upload->delete();
        }

        flash()->info(tr('Firma GDPR eliminata correttamente.'));
        break;

    case 'firma_gdpr':
        $anagrafica = Anagrafica::find($id_record);
        if (is_writable(Uploads::getDirectory($id_module))) {
            if (post('firma_base64') != '') {
                // Salvataggio firma
                $data = explode(',', post('firma_base64'));
                $img = getImageManager()->decode(base64_decode($data[1]));
                $img->scaleDown(680, 202);

                if (setting('Sistema di firma') == 'Tavoletta Wacom') {
                    $img->brightness((float) setting('Luminosità firma Wacom'));
                    $img->contrast((float) setting('Contrasto firma Wacom'));
                }
                $encoded_image = $img->encodeUsingMediaType('image/jpeg');
                $file_content = $encoded_image->toString();

                // Upload del file della firma in zz_files con categoria "GDPR"
                $upload = Uploads::upload($file_content, [
                    'name' => 'firma_gdpr.jpg',
                    'category' => 'GDPR',
                    'id_module' => $id_module,
                    'id_record' => $id_record,
                    'key' => 'signature_gdpr',
                ]);

                if (empty($upload)) {
                    flash()->error(tr('Errore durante il caricamento della firma GDPR!'));
                } else {
                    // Salvataggio del percorso della firma in una variabile globale per il template
                    $GLOBALS['firma_gdpr_file'] = Uploads::getDirectory($id_module).$upload->filename;

                    // Salvataggio delle scelte GDPR in variabili globali per il template
                    $GLOBALS['gdpr_marketing_generico'] = post('marketing_generico') ?? '1';
                    $GLOBALS['gdpr_profilazione'] = post('profilazione') ?? '1';

                    // Generazione del PDF della stampa GDPR con la firma
                    $id_print = PrintTemplate::where('name', 'GDPR')->where('id_module', Module::where('name', 'Anagrafiche')->first()->id)->first()->id;

                    if (!empty($id_print)) {
                        $directory = base_dir().'/files/anagrafiche/';
                        $info = Prints::render($id_print, $id_record, $directory, true);

                        // Salvataggio del PDF come allegato
                        $pdf_upload = Uploads::upload($info['pdf'], [
                            'name' => 'GDPR_firmato.pdf',
                            'category' => 'GDPR',
                            'id_module' => $id_module,
                            'id_record' => $id_record,
                        ]);

                        if (!empty($pdf_upload)) {
                            flash()->info(tr('Firma GDPR salvata correttamente.'));
                        } else {
                            flash()->warning(tr('Firma salvata ma errore nel salvataggio del PDF GDPR firmato.'));
                        }
                    } else {
                        flash()->warning(tr('Firma salvata ma stampa GDPR non trovata.'));
                    }
                }
            } else {
                flash()->error(tr('Errore durante il salvataggio della firma GDPR.').'<br>'.tr('La firma risulta vuota.'));
            }
        } else {
            flash()->error(tr("Non è stato possibile creare la cartella _DIRECTORY_ per salvare l'immagine della firma GDPR.", [
                '_DIRECTORY_' => '<b>'.Uploads::getDirectory($id_module).'</b>',
            ]));
        }

        break;
}
