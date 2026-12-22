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

echo '
<table style="color:#aaa; font-size:8px;">
<tr>
    <td align="left" style="width:97mm;">
        '.tr('Generato con _NAME_ il _DATE_', [
    '_NAME_' => app_name(),
    '_DATE_' => date('d/m/Y'),
]).'
    </td>

    <td class="text-right" style="width:97mm;">
        '.tr('Pagina _PAGE_ di _TOTAL_', [
    '_PAGE_' => '{PAGENO}',
    '_TOTAL_' => '{nb}',
]).'
    </td>
</tr>
</table>';
