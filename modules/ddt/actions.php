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
use Modules\Anagrafiche\Anagrafica;
use Modules\Articoli\Articolo as ArticoloOriginale;
use Modules\Articoli\Barcode;
use Modules\DDT\Components\Articolo;
use Modules\DDT\Components\Descrizione;
use Modules\DDT\Components\Riga;
use Modules\DDT\Components\Sconto;
use Modules\DDT\DDT;
use Modules\DDT\Stato;
use Modules\DDT\Tipo;
use Modules\Iva\Aliquota;

$module = Module::find($id_module);

if ($module->name == 'Ddt in uscita') {
    $dir = 'entrata';
} else {
    $dir = 'uscita';
}

switch (filter('op')) {
    case 'add':
        $id_anagrafica = post('id_anagrafica');
        $data = post('data');
        $id_tipo = post('id_tipo_ddt');
        $id_segment = post('id_segment');

        $anagrafica = Anagrafica::find($id_anagrafica);
        $tipo = Tipo::find($id_tipo);

        $ddt = DDT::build($anagrafica, $tipo, $data, $id_segment);
        $id_record = $ddt->id;

        $ddt->id_causale_t = post('id_causale_t');
        $ddt->save();

        flash()->info(tr('Aggiunto ddt in _TYPE_!', [
            '_TYPE_' => ($dir == 'entrata' ? 'uscita' : 'entrata'),
        ]));

        break;

    case 'update':
        if (!empty($id_record)) {
            $id_stato = post('id_stato');
            $id_pagamento = post('id_pagamento');
            $numero_esterno = post('numero_esterno');
            $id_anagrafica = post('id_anagrafica');

            if ($dir == 'uscita') {
                $id_rivalsa_inps = post('id_rivalsa_inps');
                $id_ritenuta_acconto = post('id_ritenuta_acconto');
                $bollo = post('bollo');

                $numero = post('numero');
                if (!empty($numero)) {
                    $ddt->numero = $numero;
                }
            } else {
                $id_rivalsa_inps = 0;
                $id_ritenuta_acconto = 0;
                $bollo = 0;
            }

            $ddt->data = post('data');
            $ddt->numero_esterno = $numero_esterno;
            $ddt->note = post('note');
            $ddt->note_aggiuntive = post('note_aggiuntive');

            $ddt->id_stato = $id_stato;
            $ddt->id_pagamento = $id_pagamento;
            $ddt->id_conto = post('id_conto');
            $ddt->id_anagrafica = $id_anagrafica;
            $ddt->id_referente = post('id_referente');
            $ddt->id_agente = post('id_agente');
            $ddt->id_spedizione = post('id_spedizione') ?: null;
            $ddt->id_causale_t = post('id_causale_t') ?: null;
            $ddt->id_sede_partenza = post('id_sede_partenza');
            $ddt->id_sede_destinazione = post('id_sede_destinazione');
            $ddt->id_vettore = post('id_vettore') ?: null;
            $ddt->data_ora_trasporto = post('data_ora_trasporto') ?: null;
            $ddt->id_porto = post('id_porto') ?: null;
            $ddt->id_aspetto_beni = post('id_aspetto_beni') ?: null;
            $ddt->id_rivalsa_inps = $id_rivalsa_inps ?: null;
            $ddt->id_ritenuta_acconto = $id_ritenuta_acconto ?: null;

            $ddt->n_colli = post('n_colli');
            $ddt->peso = post('peso');
            $ddt->volume = post('volume');
            $ddt->peso_manuale = post('peso_manuale');
            $ddt->volume_manuale = post('volume_manuale');
            $ddt->bollo = 0;
            $ddt->rivalsa_inps = 0;
            $ddt->ritenuta_acconto = 0;

            $ddt->id_documento_fe = post('id_documento_fe');
            $ddt->codice_cup = post('codice_cup');
            $ddt->codice_cig = post('codice_cig');
            $ddt->num_item = post('num_item');

            $ddt->setScontoFinale(post('sconto_finale'), post('tipo_sconto_finale'));

            // Assegna il numero progressivo se il DDT viene evaso
            $stato = Stato::find($id_stato);

            if ($stato->name == 'Evaso' && $dir == 'entrata' && empty($ddt->numero_esterno)) {
                $ddt->numero_esterno = DDT::getNextNumeroSecondario($ddt->data, $dir, $ddt->id_segment);
            }
            $ddt->save();

            // Ricalcolo inps, ritenuta e bollo (se il ddt non è stato evaso)
            if ($dir == 'entrata') {
                if ($stato->name != 'Pagato') {
                    ricalcola_costiagg_ddt($id_record);
                }
            } else {
                if ($stato->name != 'Pagato') {
                    ricalcola_costiagg_ddt($id_record, $id_rivalsa_inps, $id_ritenuta_acconto, $bollo);
                }
            }

            // Controllo sulla presenza di DDT con lo stesso numero secondario
            $direzione = $ddt->direzione;
            if ($direzione == 'uscita' and !empty($numero_esterno)) {
                $count = DDT::where('numero_esterno', $numero_esterno)
                    ->where('id', '!=', $id_record)
                    ->where('id_anagrafica', '=', $id_anagrafica)
                    ->whereRaw('DATE_FORMAT(data, "%Y")='.date('Y'))
                    ->whereHas('tipo', function ($query) use ($direzione) {
                        $query->where('dir', '=', $direzione);
                    })->count();
                if (!empty($count)) {
                    flash()->warning(tr('Esiste già un DDT con lo stesso numero secondario e la stessa anagrafica collegata!'));
                }
            }

            flash()->info(tr('Ddt modificato correttamente!'));
        }

        break;

    case 'manage_articolo':
        if (post('idriga') != null) {
            $articolo = Articolo::find(post('idriga'));
        } else {
            $originale = ArticoloOriginale::find(post('id_articolo'));
            $articolo = Articolo::build($ddt, $originale);
            $articolo->id_dettaglio_fornitore = post('id_dettaglio_fornitore') ?: null;
        }

        $articolo->descrizione = post('descrizione');
        $articolo->note = post('note');
        $articolo->um = post('um') ?: null;
        $articolo->data_inizio_competenza = post('data_inizio_competenza') ?: null;
        $articolo->data_fine_competenza = post('data_fine_competenza') ?: null;

        $articolo->costo_unitario = post('costo_unitario') ?: 0;
        $articolo->setPrezzoUnitario(post('prezzo_unitario'), post('id_iva'));
        $articolo->setSconto(post('sconto'), post('tipo_sconto'), post('sconto_percentuale_combinato'));
        $articolo->id_conto = post('id_conto') ?: null;
        $articolo->id_sede = post('id_sede');
        if ($dir == 'entrata') {
            $articolo->setProvvigione(post('provvigione'), post('tipo_provvigione'));
        }

        try {
            $articolo->qta = post('qta');
        } catch (UnexpectedValueException) {
            flash()->error(tr('Alcuni serial number sono già stati utilizzati!'));
        }

        $articolo->save();

        if (post('idriga') != null) {
            flash()->info(tr('Articolo modificato!'));
        } else {
            flash()->info(tr('Articolo aggiunto!'));
        }

        // Ricalcolo inps, ritenuta e bollo
        ricalcola_costiagg_ddt($id_record);

        break;

    case 'manage_sconto':
        if (post('idriga') != null) {
            $sconto = Sconto::find(post('idriga'));
        } else {
            $sconto = Sconto::build($ddt);
        }

        $sconto->descrizione = post('descrizione');
        $sconto->note = post('note');
        $sconto->setScontoUnitario(post('sconto_unitario'), post('id_iva'));

        $sconto->save();

        if (post('idriga') != null) {
            flash()->info(tr('Sconto/maggiorazione modificato!'));
        } else {
            flash()->info(tr('Sconto/maggiorazione aggiunto!'));
        }

        // Ricalcolo inps, ritenuta e bollo
        ricalcola_costiagg_ddt($id_record);

        break;

    case 'manage_riga':
        if (post('idriga') != null) {
            $riga = Riga::find(post('idriga'));
        } else {
            $riga = Riga::build($ddt);
        }

        $riga->descrizione = post('descrizione');
        $riga->note = post('note');
        $riga->um = post('um') ?: null;
        $riga->data_inizio_competenza = post('data_inizio_competenza') ?: null;
        $riga->data_fine_competenza = post('data_fine_competenza') ?: null;

        $riga->costo_unitario = post('costo_unitario') ?: 0;
        $riga->setPrezzoUnitario(post('prezzo_unitario'), post('id_iva'));
        $riga->setSconto(post('sconto'), post('tipo_sconto'), post('sconto_percentuale_combinato'));
        if ($dir == 'entrata') {
            $riga->setProvvigione(post('provvigione'), post('tipo_provvigione'));
        }

        $riga->qta = post('qta');

        $riga->save();

        if (post('idriga') != null) {
            flash()->info(tr('Riga modificata!'));
        } else {
            flash()->info(tr('Riga aggiunta!'));
        }

        // Ricalcolo inps, ritenuta e bollo
        ricalcola_costiagg_ddt($id_record);

        break;

    case 'manage_descrizione':
        if (post('idriga') != null) {
            $riga = Descrizione::find(post('idriga'));
        } else {
            $riga = Descrizione::build($ddt);
        }

        $riga->descrizione = post('descrizione');
        $riga->note = post('note');
        $riga->save();

        if (post('idriga') != null) {
            flash()->info(tr('Riga descrittiva modificata!'));
        } else {
            flash()->info(tr('Riga descrittiva aggiunta!'));
        }

        break;

        // Aggiunta di un documento in ddt
    case 'add_ordine':
    case 'add_documento':
        $class = post('class');
        $id_documento = post('id_documento');

        // Individuazione del documento originale
        if (!is_subclass_of($class, Common\Document::class)) {
            return;
        }
        $documento = $class::find($id_documento);

        // Individuazione sede
        $id_sede_partenza = ($documento->direzione == 'entrata') ? $documento->id_sede_partenza : $documento->id_sede_destinazione;
        $id_sede_partenza = $id_sede_partenza ?: 0;
        $id_sede_destinazione = ($documento->direzione == 'entrata') ? $documento->id_sede_destinazione : $documento->id_sede_partenza;
        $id_sede_destinazione = $id_sede_destinazione ?: 0;

        // Creazione del ddt al volo
        if (post('create_document') == 'on') {
            $tipo = Tipo::where('dir', $documento->direzione)->first();

            $ddt = DDT::build($documento->anagrafica, $tipo, post('data'), post('id_segment'));
            $ddt->id_pagamento = $documento->id_pagamento ?: setting('Tipo di pagamento predefinito');

            $ddt->id_documento_fe = $documento->id_documento_fe;
            $ddt->codice_cup = $documento->codice_cup;
            $ddt->codice_cig = $documento->codice_cig;
            $ddt->num_item = $documento->num_item;
            $ddt->id_sede_partenza = $id_sede_partenza;
            $ddt->id_sede_destinazione = $id_sede_destinazione;

            $ddt->id_causale_t = post('id_causale_trasporto');
            $ddt->id_referente = $documento->id_referente;
            $ddt->id_agente = $documento->id_agente;

            if (filter('op') == 'add_ordine') {
                $ddt->id_spedizione = $documento->id_spedizione;
                $ddt->id_porto = $documento->id_porto;
                $ddt->id_vettore = $documento->id_vettore;
            }

            $ddt->save();

            $id_record = $ddt->id;
        }

        if (!empty($documento->sconto_finale)) {
            $ddt->sconto_finale = $documento->sconto_finale;
        } elseif (!empty($documento->sconto_finale_percentuale)) {
            $ddt->sconto_finale_percentuale = $documento->sconto_finale_percentuale;
        }

        $ddt->save();

        $evadi_qta_parent = true;
        $tipo = $documento->tipo ? $documento->tipo->getTranslation('title') : null;
        if ($tipo == 'Ddt in uscita' || $tipo == 'Ddt in entrata') {
            $evadi_qta_parent = false;
        }

        $righe = $documento->getRighe();
        foreach ($righe as $riga) {
            if (post('evadere')[$riga->id] == 'on' and !empty(post('qta_da_evadere')[$riga->id])) {
                $qta = post('qta_da_evadere')[$riga->id];

                $copia = $riga->copiaIn($ddt, $qta, $evadi_qta_parent);

                // Aggiornamento seriali dalla riga dell'ordine
                if ($copia->isArticolo()) {
                    // Sincronizzazione del flag dei seriali con lo stato attuale dell'articolo originale
                    $originale = ArticoloOriginale::find($riga->id_articolo);
                    $copia->abilita_serial = $originale ? $originale->abilita_serial : $copia->abilita_serial;

                    if ($tipo == 'Ddt in uscita' || $tipo == 'Ddt in entrata') {
                        $prezzo = ($tipo == 'Ddt in entrata' ? $originale->prezzo_vendita : $originale->prezzo_acquisto);

                        // Estrazione del prezzo dal listino dell'anagrafica se presente
                        $id_listino = $ddt->anagrafica->id_listino;
                        if ($id_listino) {
                            $prezzi_listino = database()->table('mg_listini_articoli')
                                ->select(['prezzo_unitario', 'minimo', 'massimo'])
                                ->join('mg_listini', 'mg_listini_articoli.id_listino', '=', 'mg_listini.id')
                                ->where('mg_listini_articoli.id_listino', $id_listino)
                                ->where('mg_listini_articoli.id_articolo', $riga->id_articolo)
                                ->where('mg_listini_articoli.dir', $dir)
                                ->where('mg_listini.attivo', 1)
                                ->where('mg_listini.data_attivazione', '<=', database()->raw('NOW()'))
                                ->where(function ($query) {
                                    $query->whereNull('mg_listini_articoli.data_scadenza')
                                          ->orWhere('mg_listini_articoli.data_scadenza', '>=', database()->raw('NOW()'));
                                })
                                ->where(function ($query) {
                                    $query->whereNull('mg_listini.data_scadenza_predefinita')
                                          ->orWhere('mg_listini.data_scadenza_predefinita', '>=', database()->raw('NOW()'));
                                })
                                ->where(function ($query) use ($qta) {
                                    $query->whereNull('mg_listini_articoli.minimo')
                                          ->orWhere('mg_listini_articoli.minimo', '<=', $qta);
                                })
                                ->where(function ($query) use ($qta) {
                                    $query->whereNull('mg_listini_articoli.massimo')
                                          ->orWhere('mg_listini_articoli.massimo', '>=', $qta);
                                })
                                ->get()
                                ->toArray();

                            $prezzo_listino_selezionato = null;
                            $prezzo_listino_predefinito = null;

                            foreach ($prezzi_listino as $prezzo_listino) {
                                if ($prezzo_listino['minimo'] == null && $prezzo_listino['massimo'] == null) {
                                    $prezzo_listino_predefinito = $prezzo_listino;
                                } else {
                                    $prezzo_listino_selezionato = $prezzo_listino;
                                }
                            }

                            $prezzo_listino_finale = $prezzo_listino_selezionato ?: $prezzo_listino_predefinito;

                            if ($prezzo_listino_finale) {
                                $prezzo = $prezzo_listino_finale['prezzo_unitario'];
                            }
                        }

                        if ($dir == 'entrata') {
                            $id_iva = ($ddt->anagrafica->id_iva_vendite ?: setting('Iva predefinita'));
                        } else {
                            $id_iva = ($ddt->anagrafica->id_iva_acquisti ?: setting('Iva predefinita'));
                        }

                        $copia->setPrezzoUnitario($prezzo, $id_iva);
                    }
                    $serials = is_array(post('serial')[$riga->id]) ? post('serial')[$riga->id] : [];

                    $copia->serials = $serials;
                }

                $copia->save();
            }
        }

        // Modifica finale dello stato
        if (post('create_document') == 'on') {
            $ddt->id_stato = post('id_stato');
            $ddt->save();
        }

        ricalcola_costiagg_ddt($id_record);

        // Messaggio informativo
        $message = tr('_DOC_ aggiunto!', [
            '_DOC_' => $documento->getReference(),
        ]);
        flash()->info($message);

        break;

        // Eliminazione riga
    case 'delete_riga':
        $id_righe = (array) post('righe');

        foreach ($id_righe as $id_riga) {
            $riga = Articolo::find($id_riga) ?: Riga::find($id_riga);
            $riga = $riga ?: Descrizione::find($id_riga);
            $riga = $riga ?: Sconto::find($id_riga);
            try {
                $riga->delete();
            } catch (InvalidArgumentException) {
                flash()->error(tr('Alcuni serial number sono già stati utilizzati!'));
            }

            $riga = null;
        }

        ricalcola_costiagg_ddt($id_record);

        if (count($id_righe) == 1) {
            flash()->info(tr('Riga eliminata!'));
        } else {
            flash()->info(tr('Righe eliminate!'));
        }

        break;

        // Duplicazione riga
    case 'copy_riga':
        $id_righe = (array) post('righe');

        foreach ($id_righe as $id_riga) {
            $riga = Articolo::find($id_riga) ?: Riga::find($id_riga);
            $riga = $riga ?: Descrizione::find($id_riga);
            $riga = $riga ?: Sconto::find($id_riga);

            $new_riga = $riga->replicate();
            $new_riga->setDocument($ddt);
            $new_riga->qta_evasa = 0;

            if ($new_riga->isArticolo()) {
                $new_riga->movimenta($new_riga->qta);
            }

            $new_riga->save();

            $riga = null;
        }

        flash()->info(tr('Righe duplicate!'));

        break;

    case 'get_righe_data':
        $id_righe = (array) post('righe');
        $righe_data = [];
        foreach ($id_righe as $id_riga) {
            $riga = Articolo::find($id_riga) ?: Riga::find($id_riga);
            $riga = $riga ?: Descrizione::find($id_riga);
            $riga = $riga ?: Sconto::find($id_riga);
            if ($riga) {
                $riga_array = [
                    'type' => $riga::class, 'descrizione' => $riga->descrizione, 'qta' => $riga->qta, 'um' => $riga->um,
                    'prezzo_unitario' => $riga->prezzo_unitario, 'sconto_unitario' => $riga->sconto_unitario,
                    'sconto_percentuale' => $riga->sconto_percentuale, 'tipo_sconto' => $riga->tipo_sconto,
                    'id_iva' => $riga->id_iva, 'id_conto' => $riga->id_conto, 'note' => $riga->note,
                ];
                if ($riga->isArticolo()) {
                    $riga_array['id_articolo'] = $riga->id_articolo;
                    $riga_array['codice'] = $riga->codice;
                    $riga_array['costo_unitario'] = $riga->costo_unitario;
                }
                $righe_data[] = $riga_array;
            }
        }
        echo json_encode(['data' => $righe_data]);
        break;

    case 'paste_righe':
        $righe_data = json_decode(post('righe_data'), true);
        if (is_array($righe_data)) {
            foreach ($righe_data as $riga_data) {
                $type = $riga_data['type'];
                $class_name = substr((string) $type, strrpos((string) $type, '\\') + 1);
                if ($class_name == 'Articolo' && !empty($riga_data['id_articolo'])) {
                    $articolo_originale = ArticoloOriginale::find($riga_data['id_articolo']);
                    if ($articolo_originale) {
                        $riga = Articolo::build($ddt, $articolo_originale);
                        $riga->costo_unitario = $riga_data['costo_unitario'];
                    } else {
                        $riga = Riga::build($ddt);
                    }
                } elseif ($class_name == 'Descrizione') {
                    $riga = Descrizione::build($ddt);
                } elseif ($class_name == 'Sconto') {
                    $riga = Sconto::build($ddt);
                } else {
                    $riga = Riga::build($ddt);
                }
                $riga->descrizione = $riga_data['descrizione'];
                $riga->qta = $riga_data['qta'];
                $riga->um = $riga_data['um'];
                if (!$riga->isDescrizione()) {
                    $riga->id_iva = $riga_data['id_iva'];
                    $riga->prezzo_unitario = $riga_data['prezzo_unitario'];
                    $riga->sconto_unitario = $riga_data['sconto_unitario'];
                    $riga->sconto_percentuale = $riga_data['sconto_percentuale'];
                    $riga->tipo_sconto = $riga_data['tipo_sconto'];
                    $riga->id_conto = $riga_data['id_conto'];
                }
                $riga->note = $riga_data['note'];
                $riga->save();
            }
            flash()->info(tr('Righe incollate correttamente!'));
            echo json_encode(['status' => 'success']);
        } else {
            flash()->error(tr('Errore durante l\'incollaggio delle righe'));
            echo json_encode(['status' => 'error']);
        }
        break;

        // eliminazione ddt
    case 'delete':
        try {
            // Se il ddt è collegato ad un ddt di trasporto interno, devo annullare il movimento del magazzino
            if ($ddt->id_ddt_trasporto_interno !== null) {
                $ddt_trasporto = DDT::find($ddt->id_ddt_trasporto_interno);
                // prendo le righe del ddt di trasporto
                $righe_trasporto = $ddt_trasporto->getRighe();

                // per ogni riga del ddt di trasporto movimento il magazzino con la quantità negativa
                foreach ($righe_trasporto as $riga_trasporto) {
                    $riga_trasporto->qta = 0;
                }
            }

            $ddt->delete();

            flash()->info(tr('Ddt eliminato!'));
        } catch (InvalidArgumentException) {
            flash()->error(tr('Sono stati utilizzati alcuni serial number nel documento: impossibile procedere!'));
        }

        break;

    case 'add_serial':
        $articolo = Articolo::find(post('idriga'));

        $serials = (array) post('serial');
        $articolo->serials = $serials;

        break;

    case 'update_position':
        $order = explode(',', post('order', true));

        foreach ($order as $i => $id_riga) {
            database()->table('dt_righe_ddt')->where('id', $id_riga)->update(['order' => $i + 1]);
        }

        break;

        /*
         * Gestione della generazione di DDT in direzione opposta a quella corrente, per completare il riferimento di trasporto interno tra sedi distinte dell'anagrafica Azienda.
         */
    case 'completa_trasporto':
        $tipo = Tipo::where('dir', '!=', $ddt->direzione)->first();
        $stato = Stato::where('name', 'Evaso')->first()->id;

        // Duplicazione DDT
        $id_segment = post('id_segment');
        if (get('id_segment')) {
            $id_segment = get('id_segment');
        }

        $copia = DDT::build($ddt->anagrafica, $tipo, $ddt->data, $id_segment);
        $copia->stato()->associate($stato);
        $copia->id_ddt_trasporto_interno = $ddt->id;
        $copia->id_aspetto_beni = $ddt->id_aspetto_beni;
        $copia->id_causale_t = $ddt->id_causale_t;
        $copia->id_spedizione = $ddt->id_spedizione;
        $copia->n_colli = $ddt->n_colli;
        $copia->id_pagamento = $ddt->id_pagamento ?: setting('Tipo di pagamento predefinito');
        $copia->id_porto = $ddt->id_porto;
        $copia->id_vettore = $ddt->id_vettore;
        $copia->data_ora_trasporto = $ddt->data_ora_trasporto;
        $copia->id_sede_partenza = $ddt->id_sede_partenza;
        $copia->id_sede_destinazione = $ddt->id_sede_destinazione;

        // Assegna il numero progressivo poiché il DDT viene creato già evaso
        $copia->numero_esterno = DDT::getNextNumeroSecondario($copia->data, $dir, $copia->id_segment);

        $copia->save();

        // Copia righe
        $righe = $ddt->getRighe();
        foreach ($righe as $riga) {
            $copia_riga = $riga->replicate();
            $copia_riga->setDocument($copia);

            // Aggiornamento riferimenti
            $copia_riga->id_ddt = $copia->id;
            $copia_riga->original_id = null;
            $copia_riga->original_type = null;

            // Movimentazione forzata in direzione del documento
            if ($copia_riga->isArticolo()) {
                $copia_riga->movimenta($copia_riga->qta);
            }

            $copia_riga->save();
        }

        // Salvataggio riferimento
        $ddt->id_ddt_trasporto_interno = $copia->id;
        $ddt->save();

        $id_record = $copia->id;
        $id_module = $ddt->direzione == 'entrata' ? Module::where('name', 'Ddt in entrata')->first()->id : Module::where('name', 'Ddt in uscita')->first()->id;

        break;

        // Duplica ddt
    case 'copy':
        $new = $ddt->replicate();

        // Il numero progressivo viene assegnato solo al momento dell'evasione
        $new->numero = '';
        $new->numero_esterno = '';

        $stato = Stato::where('name', 'Bozza')->first()->id;
        $new->stato()->associate($stato);
        $new->save();

        $id_record = $new->id;

        $righe = $ddt->getRighe();
        foreach ($righe as $riga) {
            $new_riga = $riga->replicate();
            $new_riga->setDocument($new);

            $new_riga->qta_evasa = 0;
            $new_riga->id_ordine = 0;

            if ($new_riga->isArticolo()) {
                $new_riga->movimenta($new_riga->qta);
            }

            $new_riga->save();
        }

        flash()->info(tr('DDT duplicato correttamente!'));

        break;

    case 'print_barcode_righe':
        $id_righe = (array) post('righe');

        // Array per memorizzare gli articoli con le loro quantità
        $articoli_barcode = [];
        foreach ($id_righe as $id_riga) {
            $riga = Articolo::find($id_riga);

            // Verifica che sia una riga articolo e che abbia una quantità > 0
            if ($riga && $riga->isArticolo() && $riga->qta > 0) {
                $articolo_originale = ArticoloOriginale::find($riga->id_articolo);

                if ($articolo_originale) {
                    // Cerca i barcode dell'articolo
                    $barcodes = $dbo->table('mg_articoli_barcode')
                        ->where('id_articolo', $riga->id_articolo)
                        ->get();

                    // Aggiungi ogni barcode per il numero di volte pari alla quantità
                    foreach ($barcodes as $barcode_record) {
                        for ($i = 0; $i < $riga->qta; ++$i) {
                            $articoli_barcode[] = $barcode_record;
                        }
                    }
                }
            }
        }

        if (empty($articoli_barcode)) {
            echo json_encode(['error' => tr('Nessun articolo con barcode trovato nelle righe selezionate')]);
            break;
        }

        // Salva gli articoli in sessione per la stampa
        $_SESSION['superselect']['barcode_ddt_righe'] = $articoli_barcode;

        // Restituisce l'URL per la stampa
        $print = PrintTemplate::where('name', 'Barcode')->first();
        $id_print = $print ? $print->id : Prints::getPrints()['Barcode bulk'];
        $url = base_path_osm().'/pdfgen.php?id_print='.$id_print.'&id_record='.ArticoloOriginale::where('codice', '!=', '')->first()->id.'&from_ddt=1';

        echo $url;
        break;

    case 'add_articolo':
        $id_articolo = post('id_articolo');
        $barcode = post('barcode');
        $save_inline_barcode = true;

        if (!empty($barcode)) {
            $barcode_articolo = Barcode::where('barcode', $barcode)->first();
            $id_articolo = $barcode_articolo ? $barcode_articolo->id_articolo : null;

            if (empty($id_articolo)) {
                $id_articolo = ArticoloOriginale::where('deleted_at', null)
                    ->where('attivo', 1)
                    ->where('barcode', '')
                    ->where('codice', $barcode)
                    ->value('id');
                $save_inline_barcode = false;
            }
        }

        if (!empty($id_articolo)) {
            $permetti_movimenti_sotto_zero = setting('Permetti selezione articoli con quantità minore o uguale a zero in Documenti di Vendita');
            $originale = ArticoloOriginale::find($id_articolo);
            $qta_articolo = $originale ? $originale->qta : 0;

            if ($qta_articolo <= 0 && !$permetti_movimenti_sotto_zero && !$originale->servizio && $dir == 'entrata') {
                $response['error'] = tr('Quantità a magazzino non sufficiente');
                echo json_encode($response);
            } else {
                if (setting('Raggruppa gli articoli con stesso barcode nei DDT')) {
                    $articolo = Articolo::where('id_ddt', $ddt->id)
                        ->where('barcode', $barcode)
                        ->where('id_articolo', $originale->id)
                        ->first();
                }

                if (empty($articolo)) {
                    $articolo = Articolo::build($ddt, $originale);
                }

                $articolo->um = $originale->um;

                if ($save_inline_barcode) {
                    $articolo->barcode = $barcode;
                }

                ++$articolo->qta;
                $articolo->costo_unitario = $originale->prezzo_acquisto;

                // L'aliquota dell'articolo ha precedenza solo se ha aliquota a 0, altrimenti anagrafica -> articolo -> impostazione
                if ($dir == 'entrata') {
                    if ($originale->id_iva_vendita) {
                        $aliquota_articolo = floatval(Aliquota::find($originale->id_iva_vendita)->percentuale);
                    }
                    $id_iva = ($ddt->anagrafica->id_iva_vendite && (!$originale->id_iva_vendita || $aliquota_articolo != 0) ? $ddt->anagrafica->id_iva_vendite : $originale->id_iva_vendita) ?: setting('Iva predefinita');
                } else {
                    $id_iva = ($ddt->anagrafica->id_iva_acquisti ?: ($originale->id_iva_vendita ?: setting('Iva predefinita')));
                }
                $id_anagrafica = $ddt->id_anagrafica;
                $prezzi_ivati = setting('Utilizza prezzi di vendita comprensivi di IVA');

                // CALCOLO PREZZO UNITARIO
                $prezzo_consigliato = getPrezzoConsigliato($id_anagrafica, $dir, $id_articolo, $articolo, $ddt->id_sede_destinazione);
                if (!$prezzo_consigliato['prezzo_unitario']) {
                    $prezzo_consigliato = getPrezzoConsigliato(setting('Azienda predefinita'), $dir, $id_articolo, $articolo);
                }
                $prezzo_unitario = $prezzo_consigliato['prezzo_unitario'];
                $sconto = $prezzo_consigliato['sconto'];

                if ($dir == 'entrata') {
                    $prezzo_unitario = $prezzo_unitario ?: ($prezzi_ivati ? $originale->prezzo_vendita_ivato : $originale->prezzo_vendita);
                } else {
                    $prezzo_unitario = $prezzo_unitario ?: $originale->prezzo_acquisto;
                }

                // Aggiunta sconto combinato se è presente un piano di sconto nell'anagrafica
                $join = ($dir == 'entrata' ? 'id_piano_sconto_vendite' : 'id_piano_sconto_acquisti');
                $anagrafica_model = Anagrafica::find($id_anagrafica);
                $piano_sconto = $anagrafica_model ? database()->table('mg_piani_sconto')
                    ->select('prc_guadagno')
                    ->where('id', $anagrafica_model->$join)
                    ->first() : null;
                if (!empty($piano_sconto)) {
                    $sconto = parseScontoCombinato($piano_sconto->prc_guadagno.'+'.$sconto);
                }

                $articolo->setPrezzoUnitario($prezzo_unitario, $id_iva);
                $articolo->setSconto($sconto, 'PRC');
                $articolo->save();

                flash()->info(tr('Nuovo articolo aggiunto!'));
            }
        } else {
            $response['error'] = tr('Nessun articolo corrispondente a magazzino');
            echo json_encode($response);
        }

        break;

    case 'update_inline':
        $id_riga = post('riga_id');
        $riga = Riga::find($id_riga);
        $riga = $riga ?: Articolo::find($id_riga);
        $riga = $riga ?: Sconto::find($id_riga);

        if (!empty($riga)) {
            if ($riga->isSconto()) {
                $riga->setScontoUnitario(post('sconto'), $riga->id_iva);
            } else {
                $riga->qta = post('qta');
                $riga->setPrezzoUnitario(post('prezzo'), $riga->id_iva);
                $riga->setSconto(post('sconto'), post('tipo_sconto'));
                $riga->costo_unitario = post('costo') ?: 0;
            }
            $riga->save();

            flash()->info(tr('Riga aggiornata!'));
        }

        break;

    case 'edit-price':
        $righe = (array) post('righe');
        $numero_totale = 0;

        foreach ($righe as $riga) {
            if ($riga['id'] != null) {
                $articolo = Articolo::find($riga['id']);
            }

            if ($articolo->prezzo_unitario != $riga['price']) {
                $articolo->setPrezzoUnitario($riga['price'], $articolo->id_iva);
                $articolo->save();
                ++$numero_totale;
            }
        }

        if ($numero_totale > 1) {
            flash()->info(tr('_NUM_ prezzi modificati!', [
                '_NUM_' => $numero_totale,
            ]));
        } elseif ($numero_totale == 1) {
            flash()->info(tr('_NUM_ prezzo modificato!', [
                '_NUM_' => $numero_totale,
            ]));
        } else {
            flash()->warning(tr('Nessun prezzo modificato!'));
        }

        break;

    case 'update-price':
        $id_anagrafica = $ddt->id_anagrafica;
        $prezzi_ivati = setting('Utilizza prezzi di vendita comprensivi di IVA');
        $numero_totale = 0;
        $id_righe = (array) post('righe');
        $update_prezzo_acquisto = post('update_prezzo_acquisto');
        $update_prezzo_vendita = post('update_prezzo_vendita');
        $update_descrizione = post('update_descrizione');

        foreach ($id_righe as $id_riga) {
            $riga = Articolo::find($id_riga) ?: Riga::find($id_riga);

            // CALCOLO PREZZO UNITARIO
            $prezzo_unitario = 0;
            $sconto = 0;
            if ($riga->isArticolo()) {
                $id_articolo = $riga->id_articolo;
                $prezzo_consigliato = getPrezzoConsigliato($id_anagrafica, $dir, $id_articolo, $riga, $ddt->id_sede_destinazione);
                if (!$prezzo_consigliato['prezzo_unitario']) {
                    $prezzo_consigliato = getPrezzoConsigliato(setting('Azienda predefinita'), $dir, $id_articolo, $riga);
                }
                $prezzo_unitario = $prezzo_consigliato['prezzo_unitario'];
                $sconto = $prezzo_consigliato['sconto'];

                if ($dir == 'entrata') {
                    $prezzo_unitario = $prezzo_unitario ?: ($prezzi_ivati ? $riga->articolo->prezzo_vendita_ivato : $riga->articolo->prezzo_vendita);

                    if ($update_prezzo_acquisto) {
                        $riga->costo_unitario = $riga->articolo->prezzo_acquisto;
                    }
                } else {
                    $prezzo_unitario = $prezzo_unitario ?: $riga->articolo->prezzo_acquisto;
                }

                if ($update_prezzo_vendita) {
                    $riga->setPrezzoUnitario($prezzo_unitario, $riga->id_iva);
                }

                if ($update_descrizione) {
                    $riga->descrizione = $riga->articolo->getTranslation('title');
                }
            }

            // Aggiunta sconto combinato se è presente un piano di sconto nell'anagrafica
            $join = ($dir == 'entrata' ? 'id_piano_sconto_vendite' : 'id_piano_sconto_acquisti');
            $anagrafica_model = Anagrafica::find($id_anagrafica);
            $piano_sconto = $anagrafica_model ? database()->table('mg_piani_sconto')
                ->select('prc_guadagno')
                ->where('id', $anagrafica_model->$join)
                ->first() : null;
            if (!empty($piano_sconto)) {
                $sconto = parseScontoCombinato($piano_sconto->prc_guadagno.'+'.$sconto);
            }

            $riga->setSconto($sconto, 'PRC');
            $riga->save();
            ++$numero_totale;
        }

        if ($numero_totale > 1) {
            flash()->info(tr('_NUM_ prezzi modificati!', [
                '_NUM_' => $numero_totale,
            ]));
        } elseif ($numero_totale == 1) {
            flash()->info(tr('_NUM_ prezzo modificato!', [
                '_NUM_' => $numero_totale,
            ]));
        } else {
            flash()->warning(tr('Nessun prezzo modificato!'));
        }

        break;

    case 'update_iva':
        $id_riga = post('riga_id');
        $id_iva = post('iva_id');

        $riga = Riga::find($id_riga);
        $riga = $riga ?: Articolo::find($id_riga);
        $riga = $riga ?: Sconto::find($id_riga);

        if (!empty($riga)) {
            if ($riga->isSconto()) {
                // Per gli sconti, aggiorna l'IVA mantenendo lo stesso valore di sconto
                $sconto_unitario = $riga->sconto_unitario;
                $riga->setScontoUnitario($sconto_unitario, $id_iva);
            } else {
                // Per articoli e righe, aggiorna l'IVA mantenendo lo stesso prezzo unitario
                $prezzo_unitario = $riga->prezzo_unitario;
                $riga->setPrezzoUnitario($prezzo_unitario, $id_iva);
            }
            $riga->save();

            flash()->info(tr('IVA aggiornata!'));
        }

        break;

    case 'update_iva_multiple':
        $id_righe = (array) post('righe');
        $id_iva = post('iva_id');
        $numero_totale = 0;

        foreach ($id_righe as $id_riga) {
            $riga = Articolo::find($id_riga) ?: Riga::find($id_riga);
            $riga = $riga ?: Sconto::find($id_riga);

            if (!empty($riga)) {
                if ($riga->isSconto()) {
                    // Per gli sconti, aggiorna l'IVA mantenendo lo stesso valore di sconto
                    $sconto_unitario = $riga->sconto_unitario;
                    $riga->setScontoUnitario($sconto_unitario, $id_iva);
                } else {
                    // Per articoli e righe, aggiorna l'IVA mantenendo lo stesso prezzo unitario
                    $prezzo_unitario = $riga->prezzo_unitario;
                    $riga->setPrezzoUnitario($prezzo_unitario, $id_iva);
                }
                $riga->save();
                ++$numero_totale;
            }
        }

        if ($numero_totale > 1) {
            flash()->info(tr('_NUM_ aliquote IVA modificate!', [
                '_NUM_' => $numero_totale,
            ]));
        } elseif ($numero_totale == 1) {
            flash()->info(tr('_NUM_ aliquota IVA modificata!', [
                '_NUM_' => $numero_totale,
            ]));
        } else {
            flash()->warning(tr('Nessuna aliquota IVA modificata!'));
        }

        break;
}
