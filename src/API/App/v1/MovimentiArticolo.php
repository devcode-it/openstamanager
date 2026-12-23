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

namespace API\App\v1;

use API\Exceptions\ResourceNotFound;
use API\Interfaces\RetrieveInterface;
use API\Resource;
use Carbon\Carbon;
use Models\Module;
use Modules\Articoli\Articolo;

/**
 * Ultimi movimenti di un articolo, raggruppati per documento come nel plugin "Movimenti" dell'articolo.
 */
class MovimentiArticolo extends Resource implements RetrieveInterface
{
    protected const LIMITE = 20;

    /**
     * Rifiuta gli utenti senza accesso al modulo Articoli.
     *
     * {@inheritdoc}
     */
    public function open($request)
    {
        return !in_array(Module::where('name', 'Articoli')->first()->permission, ['r', 'rw']);
    }

    /**
     * @SuppressWarnings(PHPMD.StaticAccess)
     */
    public function retrieve($request)
    {
        $articolo = Articolo::find($request['id_articolo'] ?? null);
        if (empty($articolo)) {
            throw new ResourceNotFound();
        }

        $movimenti = $articolo->movimentiComposti();

        // Come nel plugin, solo la sede legale e le sedi assegnate all'utente
        $user = $this->getUser();
        if (!$user->is_admin) {
            $sedi = database()->fetchArray('SELECT `id_sede` FROM `zz_user_sedi` WHERE `id_user` = '.prepare($user->id));
            $movimenti->whereIn('mg_movimenti.id_sede', [0, ...array_column($sedi, 'id_sede')]);
        }

        $records = $movimenti
            ->orderByDesc('mg_movimenti.data')
            ->orderByDesc('mg_movimenti.created_at')
            ->orderByDesc('mg_movimenti.id')
            ->limit(self::LIMITE)
            ->get()
            ->map(function ($movimento) {
                // Assente per i movimenti manuali e per i documenti eliminati
                $documento = $movimento->getDocument();

                return [
                    'id' => $movimento->id,
                    'qta' => $movimento->qta_documento,
                    'data' => Carbon::parse($movimento->data ?: $movimento->data_movimento)->toDateString(),
                    'descrizione' => $movimento->descrizione,
                    'documento' => $documento?->getReference(),
                    'ragione_sociale' => $documento?->getReferenceRagioneSociale(),
                ];
            })
            ->all();

        return [
            'records' => $records,
            'total-count' => count($records),
        ];
    }
}
