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

$v_iva = [];
$v_totale = [];
$v_imponibile = [];
$v_rivalsa = [];

$prezzi_ivati = setting('Utilizza prezzi di vendita comprensivi di IVA');

// Creazione righe fantasma ottimizzata
$autofill = new Util\Autofill(6, 70, $settings['font-size']);
$rows_per_page = $fattura_accompagnatoria ? 20 : 25;

// Calcolo ottimizzato delle righe da sottrarre
$c = 0;

// Calcolo ottimizzato delle righe intestazione
if ($f_sito_web || $f_pec) {
    ++$c;
}
if ($destinazione) {
    $c += 2;
}

// Gestione ottimizzata destinazione
if ($destinazione) {
    $c += $codice_destinatario ? 2 : 1;
}

// Diminuisco le righe disponibili per pagina
$autofill->setRows($rows_per_page - $c, 0, 35 - $c);

// Intestazione tabella per righe
echo "
<table class='table table-striped' id='contents'>
    <thead>
        <tr>
            <th class='text-center border-bottom' style='width:5%'>".tr('#', [], ['upper' => true])."</th>
            <th class='text-center border-bottom' style='width:40%'>".tr('Descrizione', [], ['upper' => true])."</th>
            <th class='text-center border-bottom' style='width:13%'>".tr('Q.tà', [], ['upper' => true])."</th>
            <th class='text-center border-bottom' style='width:16%'>".tr('Prezzo unitario', [], ['upper' => true])."</th>
            <th class='text-center border-bottom' style='width:16%'>".tr('Importo', [], ['upper' => true])."</th>
            <th class='text-center border-bottom' style='width:10%'>".tr('IVA', [], ['upper' => true]).' (%)</th>
        </tr>
    </thead>

    <tbody>';

// Righe documento
if (setting('Raggruppa attività per tipologia in fattura')) {
    $righe = get_righe_composte($documento);
} else {
    $righe = $documento->getRighe();
}

$num = 0;

if (!setting('Visualizza riferimento su ogni riga in stampa')) {
    $riferimenti = [];
    $id_rif = [];

    foreach ($righe as $riga) {
        $riferimento = ($riga->getOriginalComponent() ? $riga->getOriginalComponent()->getDocument()->getReference() : null);
        if (!empty($riferimento)) {
            if (!array_key_exists($riferimento, $riferimenti)) {
                $riferimenti[$riferimento] = [];
            }

            if (!in_array($riga->id, $riferimenti[$riferimento])) {
                $id_rif[] = $riga->id;
                $riferimenti[$riferimento][] = $riga->id;
            }
        }
    }
}

// Pre-calcola valori per ottimizzare il ciclo
$righe_count = count($righe);

foreach ($righe as $riga) {
    ++$num;
    $r = $riga->toArray();

    $v_imponibile[$r['desc_iva']] += $riga->totale_imponibile;
    $v_rivalsa[$r['desc_iva']] += $riga->rivalsa_inps;
    $aliquota = $database->fetchOne('SELECT percentuale FROM co_iva WHERE id = '.prepare($riga->id_iva))['percentuale'];
    $v_iva[$r['desc_iva']] += ($riga->totale_imponibile + $riga->rivalsa_inps) * $aliquota / 100;

    echo '
    <tr>
        <td class="text-center" style="vertical-align: middle">';

    $text = '';

    // Gestione ottimizzata dei riferimenti
    foreach ($riferimenti as $key => $riferimento) {
        if (in_array($riga->id, $riferimento)) {
            if ($riga->id === $riferimento[0]) {
                $riga_ordine = $database->fetchOne('SELECT numero_cliente, data_cliente FROM or_ordini WHERE id = '.prepare($riga->id_ordine));
                if (!setting('Visualizza numero ordine cliente')) {
                    if (!empty($riga_ordine['numero_cliente']) && !empty($riga_ordine['data_cliente'])) {
                        $text = $text.'<b>Ordine n. '.$riga_ordine['numero_cliente'].' del '.Translator::dateToLocale($riga_ordine['data_cliente']).'</b><br>';
                    }
                }
                $r['descrizione'] = str_replace("\nRif. ".strtolower((string) $key), '', $r['descrizione']);

                if (preg_match("/Rif\.(.*)/s", $r['descrizione'], $rif2)) {
                    $r['descrizione'] = str_replace('\nRif.'.strtolower($rif2[1] ?: ''), '', $r['descrizione']);
                    $text .= '<b>'.$rif2[0].'</b><br>';
                }

                $text .= '<b>'.$key.'</b></td><td></td><td></td><td></td><td></td></tr><tr><td class="text-center" nowrap="nowrap" style="vertical-align: middle">';

                echo '
                    </td>

                    <td>
                        '.nl2br($text);
                $autofill->count($text);
            }
        }
        $r['descrizione'] = preg_replace("/(\r\n|\r|\n)Rif\.(.*)/s", '', (string) $r['descrizione']);
    }

    $source_type = $riga::class;

    // Calcolo ottimizzato dell'altezza della descrizione
    $autofill->count($r['descrizione']);
    echo $num.'
    </td>
    <td>'.nl2br((string) $r['descrizione']);

    // Aggiungi riferimento alla fattura di acquisto originale per le autofatture
    if (!empty($documento['ref_documento']) && $documento['is_fattura_conto_terzi']) {
        $fattura_origine = Modules\Fatture\Fattura::find($documento['ref_documento']);
        if ($fattura_origine) {
            $riferimento_autofattura = $fattura_origine->getReference();
            if (!empty($riferimento_autofattura)) {
                echo '
        <br><small>Rif. '.$riferimento_autofattura.'</small>';
                $autofill->count($riferimento_autofattura, true);
            }
        }
    }

    if ($riga->isArticolo()) {
        echo '<small><br>'.$riga->codice.'</small>';
        $autofill->count($riga->codice, true);
    }

    if ($riga->isArticolo()) {
        // Seriali
        $seriali = $riga->serials;
        if (!empty($seriali)) {
            $text = tr('SN').': '.implode(', ', $seriali);
            echo '
                    <small>'.$text.'</small>';

            $autofill->count($text, true);
        }
    }

    // Informazioni su CIG, CUP, ...
    if ($riga->hasOriginalComponent()) {
        $documento_originale = $riga->getOriginalComponent()->getDocument();

        $num_item = $documento_originale['num_item'];
        $codice_commessa = $documento_originale['codice_commessa'];
        $codice_cig = $documento_originale['codice_cig'];
        $codice_cup = $documento_originale['codice_cup'];
        $id_documento_fe = $documento_originale['id_documento_fe'];

        $extra_riga = replace('_ID_DOCUMENTO__NUMERO_RIGA__CODICE_COMMESSA__CODICE_CIG__CODICE_CUP_', [
            '_ID_DOCUMENTO_' => $id_documento_fe ? 'DOC: '.$id_documento_fe : null,
            '_NUMERO_RIGA_' => $num_item ? ', NRI: '.$num_item : null,
            '_CODICE_COMMESSA_' => $codice_commessa ? ', COM: '.$codice_commessa : null,
            '_CODICE_CIG_' => $codice_cig ? ', CIG: '.$codice_cig : null,
            '_CODICE_CUP_' => $codice_cup ? ', CUP: '.$codice_cup : null,
        ]);
        $text = '<br><small>'.$extra_riga.'</small>';
        echo $text;
        $autofill->count($text, true);
    }

    echo '
        </td>';

    if (!$riga->isDescrizione()) {
        echo '
            <td class="text-center">
                '.Translator::numberToLocale(abs($riga->qta), $d_qta).' '.$r['um'].'
            </td>';

        // Prezzo unitario
        $prezzo_unitario_visualizzato = $prezzi_ivati ? $riga->prezzo_unitario_ivato : $riga->prezzo_unitario;
        if ($riga->sconto_unitario < 0) {
            $prezzo_unitario_visualizzato = $riga->prezzo_unitario - $riga->sconto_unitario;
            if ($prezzi_ivati) {
                $prezzo_unitario_visualizzato = $riga->prezzo_unitario_ivato - ($riga->sconto_unitario * (1 + $riga->aliquota->percentuale / 100));
            }
        }
        echo '
            <td class="text-right">
				'.moneyFormat($prezzo_unitario_visualizzato, $d_importi);

        if ($riga->sconto > 0) {
            $text = discountInfo($riga, true);

            echo '
                <br><small class="text-muted">'.$text.'</small>';
        }

        echo '
            </td>';

        // Imponibile
        echo '
            <td class="text-right">
				'.moneyFormat($prezzi_ivati ? ($riga->totale_imponibile + $riga->iva) : $riga->totale_imponibile, $d_importi).'
            </td>';

        // Iva
        echo '
            <td class="text-center">
                '.Translator::numberToLocale($riga->aliquota->percentuale, 0).'
            </td>';
    } else {
        echo '
            <td></td>
            <td></td>
            <td></td>
            <td></td>';
    }

    echo '
        </tr>';

    $autofill->next();
}

// Imponibile e rivalsa arrotondati separatamente, come nel totale del documento e nella fattura elettronica
foreach ($v_imponibile as $key => $value) {
    $v_totale[$key] = round(round($value, 2) + round($v_rivalsa[$key], 2), 2);
}

$diciture = [];

// Aggiungo diciture particolari per l'anagrafica cliente
$diciture[] = $dbo->fetchOne('SELECT `dicitura_fissa_fattura` AS dicitura FROM `an_anagrafiche` WHERE `id` = '.prepare($id_cliente))['dicitura'];

// Aggiungo diciture per condizioni iva particolari
foreach ($v_iva as $key => $value) {
    $diciture[] = $dbo->fetchOne('SELECT `dicitura` FROM `co_iva` WHERE `name` = '.prepare($key))['dicitura'];
}

// Conteggio righe per dicitura condizioni IVA
foreach ($diciture as $dicitura) {
    $autofill->count($dicitura);
    $autofill->count(1);
}

if ($documento['note']) {
    $autofill->count($documento['note']);
    $autofill->count(1);
}
$autofill->next();

echo '
        |autofill|
    </tbody>
</table>';

// Aggiungo diciture per condizioni iva particolari
foreach ($diciture as $dicitura) {
    if (!empty($dicitura)) {
        echo '
<p>
    <b>'.nl2br((string) $dicitura).'</b>
</p>';
    }
}
echo '
<table class="table">';
echo '
    <tr>
        <td width="100%">';

if (!empty($record['note'])) {
    echo '
            <p class="small-bold text-muted">'.tr('Note', [], ['upper' => true]).':</p>
            <p><small>'.nl2br((string) $record['note']).'</small></p>';
}

echo '
        </td>';

echo '
    </tr>';
echo '
</table>';
