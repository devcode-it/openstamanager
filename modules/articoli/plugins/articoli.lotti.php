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

include_once __DIR__.'/../../../core.php';

// Valore reale del flag prima della forzatura per articoli con seriali esistenti
$abilita_serial_reale = !empty($record['abilita_serial']);
$record['abilita_serial'] = ($record['serial'] > 0) ? 1 : $record['abilita_serial'];
if (empty($record['abilita_serial'])) {
    echo '
<script>$("li.btn-default.nav-item:has(#link-tab_'.$plugin['id'].')").addClass("disabled");</script>';
}

// Visualizzo, in base alle impostazioni scelte, se il magazzino verrà movimentato
$message = setting("Movimenta il magazzino durante l'inserimento o eliminazione dei lotti/serial number") ? tr("L'inserimento e la rimozione dei seriali modificherà la quantità dell'articolo!") : tr("L'inserimento e la rimozione dei seriali non movimenterà la quantità dell'articolo!");
echo '
<div class="alert alert-info">
    '.$message.'
</div>';

// Inserimento seriali
echo '
<div class="nav-tabs-custom">
    <ul class="nav nav-tabs" style="width: 100%; display: table; table-layout: fixed;">
        <li class="active" style="display: table-cell; width: 50%;"><a class="nav-link" href="#generazione" data-toggle="tab" style="display: block; text-align: center;">'.tr('Generazione multipla').'</a></li>
        <li style="display: table-cell; width: 50%;"><a class="nav-link" href="#inserimento" data-toggle="tab" style="display: block; text-align: center;">'.tr('Inserimento singolo').'</a></li>
    </ul>
    <br>
    <div class="tab-content">
        <form action="" method="post" role="form" class="tab-pane active" id="generazione">
            <input type="hidden" name="backto" value="record-edit">
            <input type="hidden" name="op" value="generate_serials">
            <input type="hidden" name="id_module" value="'.$id_module.'">
            <input type="hidden" name="id_record" value="'.$id_record.'">

            <div class="row">
                <div class="col-md-12">
                    <h4><i class="fa fa-magic"></i> '.tr('Generazione automatica seriali').'</h4>
                    <hr>
                </div>
            </div>

            <div class="row">
                <div class="col-md-5">
                    {[ "type": "text", "label": "'.tr('Seriale iniziale').'", "name": "serial_start", "extra": "onkeyup=\"$(\'#serial_end\').val( $(this).val()); ricalcola_generazione();\"", "placeholder": "'.tr('Es: ABC001').'" ]}
                </div>

                <div class="col-md-2 text-center" style="padding-top: 20px;">
                    <i class="fa fa-arrow-circle-right fa-2x"></i>
                </div>

                <div class="col-md-5">
                    {[ "type": "text", "label": "'.tr('Seriale finale').'", "name": "serial_end", "extra": "onkeyup=\"ricalcola_generazione();\"", "placeholder": "'.tr('Es: ABC010').'" ]}
                </div>
            </div>

            <div class="row">
                <div class="col-md-12">
                    <small class="help-block">'.tr('Inserisci il range di seriali da generare automaticamente. Il sistema creerà tutti i seriali compresi tra quello iniziale e finale.').'</small>
                </div>
            </div>

            <div class="row">
                <div class="col-md-6">
                    <div class="alert alert-info">
                        <i class="fa fa-info-circle"></i>
                        <strong>'.tr('Totale seriali da generare').': <span id="totale_generazione" class="badge badge-primary">0</span></strong>
                    </div>
                </div>

                <div class="col-md-6 text-right">
                    <button type="button" class="btn btn-success btn-lg" onclick="addSerial(\'#generazione\', $(\'#totale_generazione\').text())">
                        <i class="fa fa-magic"></i> '.tr('Genera seriali').'
                    </button>
                </div>
            </div>
        </form>

        <form action="" method="post" role="form" class="tab-pane" id="inserimento">
            <input type="hidden" name="backto" value="record-edit">
            <input type="hidden" name="op" value="add_serials">
            <input type="hidden" name="id_module" value="'.$id_module.'">
            <input type="hidden" name="id_record" value="'.$id_record.'">

            <div class="row">
                <div class="col-md-12">
                    <h4><i class="fa fa-barcode"></i> '.tr('Inserimento seriali').'</h4>
                    <hr>
                </div>
            </div>

            <div class="row">
                <div class="col-md-12">
                    <div class="form-group">
                        <label>'.tr('Nuovi seriali').'</label>
                        <small class="help-block">'.tr('Digita i seriali e premi Invio o virgola per aggiungerli alla lista. Puoi inserire più seriali separandoli con virgole.').'</small>
                        {[ "type": "select", "name": "serials[]", "extra": "onchange=\"ricalcola_inserimento();\"", "multiple": 1, "values": [] ]}
                    </div>
                </div>
            </div>

            <div class="row">
                <div class="col-md-6">
                    <div class="alert alert-info">
                        <i class="fa fa-info-circle"></i>
                        <strong>'.tr('Totale seriali da inserire').': <span id="totale_inserimento" class="badge badge-primary">0</span></strong>
                    </div>
                </div>
                <div class="col-md-6 text-right">
                    <button type="button" class="btn btn-success btn-lg" onclick="addSerial(\'#inserimento\', $(\'#totale_inserimento\').text())">
                        <i class="fa fa-plus"></i> '.tr('Inserisci seriali').'
                    </button>
                </div>
            </div>
        </form>
    </div>
</div>';

// Elenco
if (empty(get('modal'))) {
    echo '
<div class="card">
    <div class="card-header with-border">
        <h3 class="card-title">'.tr('Elenco seriali').'</h3>
    </div>
    <div class="card-body">';

    // Conteggio totale prodotti
    $rs = $dbo->fetchArray('SELECT COUNT(id) AS tot FROM mg_prodotti WHERE id_articolo='.prepare($id_record));
    $tot_prodotti = $rs[0]['tot'];

    // Visualizzazione di tutti i prodotti
    $search_serial = get('search_serial');
    $query = 'SELECT id, serial, created_at FROM mg_prodotti WHERE serial IS NOT NULL AND id_articolo='.prepare($id_record).(!empty($search_serial) ? ' AND serial LIKE '.prepare('%'.$search_serial.'%') : '').' GROUP BY serial ORDER BY created_at DESC, serial DESC, lotto DESC, altro DESC';
    $rs2 = $dbo->fetchArray($query);

    echo '
    <table id="table-serials" class="table table-striped table-hover table-sm table-bordered text-center datatables">
        <thead>
            <tr>
                <th width="20%">'.tr('Serial').'</th>
                <th width="10%">'.tr('Data di creazione').'</th>
                <th width="20%">'.tr('Documento di acquisto').'</th>
                <th width="15%">'.tr('Prezzo di acquisto').'</th>
                <th width="15%">'.tr('Documento di vendita').'</th>
                <th width="15%">'.tr('Prezzo di vendita').'</th>
                <th class="text-center">#</th>
            </tr>
        </thead>
        <tbody>';

    for ($i = 0; $i < count($rs2); ++$i) {
        echo '
        <tr>

            <td>'.$rs2[$i]['serial'].'</td>';

        echo '
            <td>'.Translator::timestampToLocale($rs2[$i]['created_at']).'</td>';

        // Ricerca acquisti
        $acquisti = $dbo->fetchArray('SELECT * FROM mg_prodotti WHERE dir=\'uscita\' AND id_articolo='.prepare($id_record).' AND (id_riga_documento IS NOT NULL OR id_riga_ordine IS NOT NULL OR id_riga_ddt IS NOT NULL) AND serial='.prepare($rs2[$i]['serial']));

        if (!empty($acquisti)) {
            echo '
            <td>';

            $totali = [];

            foreach ($acquisti as $acquisto) {
                // Acquistato su fatture
                if (!empty($acquisto['id_riga_documento'])) {
                    // Ricerca vendite su fatture
                    $query = 'SELECT *, `co_tipi_documento_lang`.`title` AS tipo_documento, `co_tipi_documento`.`dir`, `co_documenti`.`numero`, `co_documenti`.`numero_esterno`, `co_documenti`.`data` FROM `co_righe_documenti` INNER JOIN `co_documenti` ON `co_righe_documenti`.`id_documento` = `co_documenti`.`id` INNER JOIN `co_tipi_documento` ON `co_documenti`.`id_tipo_documento` = `co_tipi_documento`.`id` LEFT JOIN `co_tipi_documento_lang` ON (`co_tipi_documento`.`id` = `co_tipi_documento_lang`.`id_record` AND `co_tipi_documento_lang`.`id_lang` = '.prepare(Models\Locale::getDefault()->id).') WHERE `co_righe_documenti`.`id`='.prepare($acquisto['id_riga_documento']);
                    $data = $dbo->fetchArray($query);

                    // Determina il modulo in base alla direzione effettiva del documento
                    $module = ($data[0]['dir'] == 'entrata') ? 'Fatture di vendita' : 'Fatture di acquisto';

                    $id = $data[0]['id_documento'];
                }

                // Acquistato su ddt
                elseif (!empty($acquisto['id_riga_ddt'])) {
                    $module = 'Ddt in entrata';

                    $query = 'SELECT
                            *,
                            `dt_tipi_ddt_lang`.`title` AS tipo_documento,
                            `dt_tipi_ddt`.`dir` AS `dir`,
                            `dt_ddt`.`numero` AS numero,
                            `dt_ddt`.`data` AS data,
                            `dt_ddt`.`numero_esterno` AS numero_esterno
                        FROM
                            `dt_righe_ddt`
                            INNER JOIN `dt_ddt` ON `dt_righe_ddt`.`id_ddt` = `dt_ddt`.`id`
                            INNER JOIN `dt_tipi_ddt` ON `dt_ddt`.`id_tipo_ddt` = `dt_tipi_ddt`.`id`
                            LEFT JOIN `dt_tipi_ddt_lang` ON (`dt_tipi_ddt`.`id` = `dt_tipi_ddt_lang`.`id_record` AND `dt_tipi_ddt_lang`.`id_lang` = '.prepare(Models\Locale::getDefault()->id).')
                        WHERE
                            `dt_righe_ddt`.`id`='.prepare($acquisto['id_riga_ddt']);
                    $data = $dbo->fetchArray($query);

                    $id = $data[0]['id_ddt'];
                }

                // Inserito su ordini
                elseif (!empty($acquisto['id_riga_ordine'])) {
                    $module = 'Ordini cliente';

                    // Ricerca inserimenti su ordini
                    $query = 'SELECT
                            *,
                            `or_tipi_ordine_lang`.`title` AS tipo_documento,
                            `or_tipi_ordine`.`dir`,
                            `or_ordini`.`numero`,
                            `or_ordini`.`numero_esterno`,
                            `or_ordini`.`data`
                        FROM
                            `or_righe_ordini`
                            INNER JOIN `or_ordini` ON `or_righe_ordini`.`id_ordine`=`or_ordini`.`id`
                            INNER JOIN `or_tipi_ordine` ON `or_ordini`.`id_tipo_ordine`=`or_tipi_ordine`.`id`
                            LEFT JOIN `or_tipi_ordine_lang` ON (`or_tipi_ordine`.`id` = `or_tipi_ordine_lang`.`id_record` AND `or_tipi_ordine_lang`.`id_lang` = '.prepare(Models\Locale::getDefault()->id).')
                        WHERE
                            `or_righe_ordini`.`id`='.prepare($acquisto['id_riga_ordine']);
                    $data = $dbo->fetchArray($query);

                    $id = $data[0]['id_ordine'];
                }

                $totali[] = [$data[0]['prezzo_unitario'] - $data[0]['sconto_unitario'], $data[0]['iva_unitaria']];

                $numero = !empty($data[0]['numero_esterno']) ? $data[0]['numero_esterno'] : $data[0]['numero'];

                // The localized document type can come back empty when the language
                // row is missing, which left the label without any document word.
                if (empty($data[0]['tipo_documento'])) {
                    $data[0]['tipo_documento'] = tr($module);
                }

                $text = tr('_DOC_ num. _NUM_ del _DATE_', [
                    '_DOC_' => $data[0]['tipo_documento'],
                    '_NUM_' => $numero,
                    '_DATE_' => Translator::dateToLocale($data[0]['data']),
                ]).(!empty($extra) ? ' '.$extra : '');

                echo Modules::link($module, $id, $text).'<br>';
            }

            echo '
            </td>

            <td class="text-center">';
            foreach ($totali as $value) {
                $subtotale = $value[0];
                $iva = $value[1];

                echo '
                <span>'.moneyFormat($subtotale + $iva).'</span>';
                if (!empty($subtotale) && !empty($iva)) {
                    echo '
                <small style="color:#555;">('.Translator::numberToLocale($subtotale).' + '.Translator::numberToLocale($iva).')</small>';
                }
                echo '
                <br>';
            }

            echo '
            </td>';
        }

        // Non venduto
        else {
            echo '
            <td></td>
            <td></td>';
        }

        // Ricerca vendite
        $vendite = $dbo->fetchArray('SELECT * FROM mg_prodotti WHERE dir=\'entrata\' AND id_articolo='.prepare($id_record).' AND serial='.prepare($rs2[$i]['serial']));

        if (!empty($vendite)) {
            echo '
            <td>';

            $totali = [];

            foreach ($vendite as $vendita) {
                // Venduto su fatture
                if (!empty($vendita['id_riga_documento'])) {
                    // Ricerca vendite su fatture
                    $query = 'SELECT *, `co_tipi_documento_lang`.`title` AS tipo_documento, `co_tipi_documento`.`dir`, `co_documenti`.`numero`, `co_documenti`.`numero_esterno`,`co_documenti`.`data` FROM `co_righe_documenti` INNER JOIN `co_documenti` ON `co_righe_documenti`.`id_documento`=`co_documenti`.`id` INNER JOIN `co_tipi_documento` ON `co_documenti`.`id_tipo_documento`=`co_tipi_documento`.`id` LEFT JOIN `co_tipi_documento_lang` ON (`co_tipi_documento`.`id`=`co_tipi_documento_lang`.`id_record` AND `co_tipi_documento_lang`.`id_lang`='.prepare(Models\Locale::getDefault()->id).') WHERE `co_righe_documenti`.`id`='.prepare($vendita['id_riga_documento']);
                    $data = $dbo->fetchArray($query);

                    // Determina il modulo in base alla direzione effettiva del documento
                    $module = ($data[0]['dir'] == 'entrata') ? 'Fatture di vendita' : 'Fatture di acquisto';

                    $id = $data[0]['id_documento'];
                }

                // Venduto su ddt
                elseif (!empty($vendita['id_riga_ddt'])) {
                    $module = 'Ddt in uscita';

                    $query = 'SELECT
                            *,
                            `dt_tipi_ddt_lang`.`title` AS tipo_documento,
                            `dt_tipi_ddt`.`dir`,
                            `dt_ddt`.`numero`,
                            `dt_ddt`.`numero_esterno`,
                            `dt_ddt`.`data`
                        FROM
                            `dt_righe_ddt`
                            INNER JOIN `dt_ddt` ON `dt_righe_ddt`.`id_ddt`=`dt_ddt`.`id`
                            INNER JOIN `dt_tipi_ddt` ON `dt_ddt`.`id_tipo_ddt`=`dt_tipi_ddt`.`id`
                            LEFT JOIN `dt_tipi_ddt_lang` ON (`dt_tipi_ddt_lang`.`id_record`=`dt_tipi_ddt`.`id` AND `dt_tipi_ddt_lang`.`id_lang`='.prepare(Models\Locale::getDefault()->id).')
                        WHERE
                            `dt_righe_ddt`.`id`='.prepare($vendita['id_riga_ddt']);
                    $data = $dbo->fetchArray($query);

                    $id = $data[0]['id_ddt'];
                }

                // Inserito su ordini
                elseif (!empty($vendita['id_riga_ordine'])) {
                    $module = 'Ordini cliente';

                    // Ricerca inserimenti su ordini
                    $query = 'SELECT
                            *,
                            `or_tipi_ordine_lang`.`title` AS tipo_documento,
                            `or_tipi_ordine`.`dir`,
                            `or_ordini`.`numero`,
                            `or_ordini`.`numero_esterno`,
                            `or_ordini`.`data`
                        FROM
                            `or_righe_ordini`
                            INNER JOIN `or_ordini` ON `or_righe_ordini`.`id_ordine`=`or_ordini`.`id`
                            INNER JOIN `or_tipi_ordine` ON `or_ordini`.`id_tipo_ordine`=`or_tipi_ordine`.`id`
                            LEFT JOIN `or_tipi_ordine_lang` ON (`or_tipi_ordine_lang`.`id_record`=`or_tipi_ordine`.`id` AND `or_tipi_ordine_lang`.`id_lang`='.prepare(Models\Locale::getDefault()->id).')
                        WHERE
                            `or_righe_ordini`.`id`='.prepare($vendita['id_riga_ordine']);
                    $data = $dbo->fetchArray($query);

                    $id = $data[0]['id_ordine'];
                }

                // Inserito su intervento
                elseif (!empty($vendita['id_riga_intervento'])) {
                    $module = 'Interventi';

                    // Ricerca inserimenti su interventi
                    $query = 'SELECT in_righe_interventi.*, in_interventi.codice AS numero, in_interventi.data_richiesta AS data FROM in_righe_interventi JOIN in_interventi ON in_interventi.id = in_righe_interventi.id_intervento WHERE in_righe_interventi.id='.prepare($vendita['id_riga_intervento']);
                    $data = $dbo->fetchArray($query);

                    $id = $data[0]['id_intervento'];

                    $data[0]['tipo_documento'] = tr('Intervento');
                }

                // Inserito su contratto
                elseif (!empty($vendita['id_riga_contratto'])) {
                    $module = 'Contratti';

                    // Ricerca vendite su contratti
                    $query = 'SELECT *, "Contratto" AS tipo_documento, ( SELECT data_bozza FROM co_contratti WHERE id=id_contratto ) AS data, ( SELECT numero FROM co_contratti WHERE id=id_contratto ) AS numero FROM co_righe_contratti WHERE co_righe_contratti.id='.prepare($vendita['id_riga_contratto']);
                    $data = $dbo->fetchArray($query);

                    $id = $data[0]['id_contratto'];
                }

                // Inserito su vendita banco
                elseif (!empty($vendita['id_riga_venditabanco'])) {
                    $module = 'Vendita al banco';

                    // Ricerca vendite su contratti
                    $query = 'SELECT *, "Vendita al banco" AS tipo_documento, ( SELECT data FROM vb_venditabanco WHERE id=idvendita ) AS data, ( SELECT numero FROM vb_venditabanco WHERE id=idvendita ) AS numero FROM vb_righe_venditabanco WHERE vb_righe_venditabanco.id='.prepare($vendita['id_riga_venditabanco']);
                    $data = $dbo->fetchArray($query);

                    $id = $data[0]['idvendita'];
                }

                $totali[] = [$data[0]['prezzo_unitario'] - $data[0]['sconto_unitario'], $data[0]['iva_unitaria']];

                $numero = !empty($data[0]['numero_esterno']) ? $data[0]['numero_esterno'] : $data[0]['numero'];

                // The localized document type can come back empty when the language
                // row is missing, which left the label without any document word.
                if (empty($data[0]['tipo_documento'])) {
                    $data[0]['tipo_documento'] = tr($module);
                }

                $text = tr('_DOC_ num. _NUM_ del _DATE_', [
                    '_DOC_' => $data[0]['tipo_documento'],
                    '_NUM_' => $numero,
                    '_DATE_' => Translator::dateToLocale($data[0]['data']),
                ]);

                echo Modules::link($module, $id, $text).'<br>';
            }

            echo '
            </td>

            <td class="text-center">';
            foreach ($totali as $value) {
                $subtotale = $value[0];
                $iva = $value[1];

                echo '
                <span>'.moneyFormat($subtotale + $iva).'</span>';
                if (!empty($subtotale) && !empty($iva)) {
                    echo '
                <small style="color:#555;">('.Translator::numberToLocale($subtotale).' + '.Translator::numberToLocale($iva).')</small>';
                }
                echo '
                <br>';
            }

            echo '
            </td>

            <td></td>';
        }

        // Non venduto
        else {
            // Documento di vendita
            echo '
            <td></td>
            <td></td>

            <td class="text-center">
                <a class="btn btn-danger btn-sm ask" data-backto="record-edit" data-op="delprodotto" data-idprodotto="'.$rs2[$i]['id'].'">
                    <i class="fa fa-trash"></i>
                </a>
            </td>';
        }
        echo '
            </tr>';
    }
    echo '
            </tbody>
        </table>
    </div>
</div>';
}

echo '
<script type="text/javascript">
$(document).ready(function() {
    $("#table-serials").DataTable().draw();
    $("#table-serials").DataTable().columns.adjust();
    $("#serials").removeClass("superselect");
    $("#serials").select2().select2("destroy");

    $("#serials").select2({
        theme: "bootstrap4",
        language: "it",
        allowClear: true,
        tags: true,
        tokenSeparators: [\',\']
    });

    // Gestione cambio tab per far funzionare il tab "Inserimento singolo"
    $(\'a[data-toggle="tab"]\').on(\'shown.bs.tab\', function (e) {
        var target = $(e.target).attr("href");
        if (target === "#inserimento") {
            // Reinizializza il campo serials quando si apre il tab inserimento
            setTimeout(function() {
                if (!$("#serials").hasClass("select2-hidden-accessible")) {
                    $("#serials").select2({
                        theme: "bootstrap4",
                        language: "it",
                        allowClear: true,
                        tags: true,
                        tokenSeparators: [\',\']
                    });
                }
                ricalcola_inserimento();
            }, 100);
        }
    });

});

function addSerial(form_id, numero) {
    // Blocco la generazione/inserimento se i seriali sono disabilitati per l\'articolo
    if ('.($abilita_serial_reale ? 'false' : 'true').') {
        Swal.fire("'.tr('Errore').'", "'.tr('Serial number disabilitato per questo articolo!').'", "error");
        return;
    }

    if (numero > 0){
        Swal.fire({
            title: "'.tr('Nuovi seriali').'",
            html: "'.tr("Confermi l'inserimento di _NUM_ nuovi seriali?", [
    '_NUM_' => '" + numero + "',
]).'",
            icon: "success",
            showCancelButton: true,
            confirmButtonText: "'.tr('Continua').'"
        }).then(function (result) {
            if (result.isConfirmed) {
                if ($("div[id^=bs-popup").is(":visible")) {
                    salvaForm($(form_id), {
                    }).then(function(response) {
                        $(form_id).closest("div[id^=bs-popup").modal("hide");
                    });
                } else {
                    $(form_id).submit();
                }
            }
        })
    } else {
        Swal.fire("'.tr('Errore').'", "'.tr('Nessun seriale inserito').'", "error");
    }
}

function ricalcola_generazione(){
	if($("#serial_start").val() == undefined) return 0;

    var serial_start = get_last_numeric_part( $("#serial_start").val().toString() );
    var serial_end = get_last_numeric_part( $("#serial_end").val().toString() );
    var serial = Math.abs(parseInt(serial_end, 10) - parseInt(serial_start, 10))+1;

    // Se tutti i campi sono vuoti, il numero di prodotti è zero!
    if(isNaN(serial)) {
        serial = 0;
    }

    $("#totale_generazione").text(serial);
}

function ricalcola_inserimento(){
    $("#totale_inserimento").text($("#serials").select2("data").length);
}

/*
	Questa funzione restituisce la parte numerica di una stringa
*/
function get_last_numeric_part(str){
	var matches = str.match(/(.*?)([\d]*$)/);
	return matches[2];
}
</script>';
