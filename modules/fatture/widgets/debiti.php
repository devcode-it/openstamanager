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

use Models\Module;
use Modules\Segmenti\Segmento;

$module_fatture = Module::where('name', 'Fatture di acquisto')->first();

// Segmento attivo sul modulo Fatture di acquisto, come per il widget
$segment_condition = '';
if (!empty($module_fatture) && !empty($_SESSION['module_'.$module_fatture->id]['id_segment'])) {
    $id_segment = $_SESSION['module_'.$module_fatture->id]['id_segment'];
    $segmento = Segmento::find($id_segment);
    if (!empty($segmento) && $segmento['is_sezionale']) {
        $segment_condition = ' AND `co_documenti`.`id_segment` = '.prepare($id_segment);
    }
}

// Rate con residuo diverso da zero che compongono il totale del widget (stesse condizioni della query del widget)
$rs = $dbo->fetchArray('SELECT
        `co_scadenzario`.`id` AS `id_scadenza`,
        `co_scadenzario`.`scadenza`,
        `co_scadenzario`.`da_pagare`,
        `co_scadenzario`.`pagato`,
        `co_documenti`.`id` AS `id_documento`,
        `co_documenti`.`numero`,
        `co_documenti`.`numero_esterno`,
        `co_documenti`.`data`,
        `an_anagrafiche`.`ragione_sociale`
    FROM `co_scadenzario`
        INNER JOIN `co_documenti` ON `co_scadenzario`.`id_documento` = `co_documenti`.`id`
        INNER JOIN `co_tipi_documento` ON `co_documenti`.`id_tipo_documento` = `co_tipi_documento`.`id`
        INNER JOIN `an_anagrafiche` ON `co_documenti`.`id_anagrafica` = `an_anagrafiche`.`id`
    WHERE `co_tipi_documento`.`dir` = \'uscita\'
        AND `co_documenti`.`id_stato` != 1
        '.$segment_condition.'
        AND `co_scadenzario`.`da_pagare` <> `co_scadenzario`.`pagato`
    ORDER BY `co_scadenzario`.`scadenza` ASC, `an_anagrafiche`.`ragione_sociale` ASC');

if (empty($rs)) {
    echo '<div class="alert alert-info">'.tr('Non ci sono debiti aperti verso i fornitori.').'</div>';

    return;
}

echo '
<p>'.tr('Dettaglio delle rate aperte verso i fornitori che compongono il totale').':</p>
<div class="table-responsive">
<table class="table table-hover table-striped">
    <tr>
        <th>'.tr('Fornitore').'</th>
        <th>'.tr('Documento').'</th>
        <th width="12%">'.tr('Scadenza').'</th>
        <th class="text-center" width="15%">'.tr('Da pagare').'</th>
        <th class="text-center" width="15%">'.tr('Pagato').'</th>
        <th class="text-center" width="15%">'.tr('Residuo').'</th>
    </tr>';

$totale = 0;

foreach ($rs as $r) {
    $residuo = $r['da_pagare'] - $r['pagato'];
    $totale += $residuo;

    $numero_documento = !empty($r['numero_esterno']) ? $r['numero_esterno'] : $r['numero'];
    $scadenza = Translator::dateToLocale($r['scadenza']);
    if ($r['scadenza'] < date('Y-m-d')) {
        $scadenza = '<span class="text-danger" title="'.tr('Scadenza superata').'"><i class="fa fa-warning"></i> '.$scadenza.'</span>';
    }

    echo '
    <tr>
        <td>'.prepareToField($r['ragione_sociale']).'</td>
        <td>'.Modules::link('Fatture di acquisto', $r['id_documento'], tr('Num.').' '.$numero_documento.' '.tr('del').' '.Translator::dateToLocale($r['data'])).'</td>
        <td>'.$scadenza.'</td>
        <td class="text-center">'.Translator::numberToLocale($r['da_pagare'], 2).' &euro;</td>
        <td class="text-center">'.Translator::numberToLocale($r['pagato'], 2).' &euro;</td>
        <td class="text-center">'.Translator::numberToLocale($residuo, 2).' &euro;</td>
    </tr>';
}

$totale = abs($totale);

echo '
    <tr>
        <th colspan="5" class="text-right">'.tr('Totale debiti verso fornitori').':</th>
        <th class="text-center">'.Translator::numberToLocale($totale, 2).' &euro;</th>
    </tr>
</table>
</div>';
