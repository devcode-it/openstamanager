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
include_once __DIR__.'/../init.php';

echo '
<form action="" method="post" id="form-posizione">
    <input type="hidden" name="backto" value="record-edit">
    <input type="hidden" name="op" value="posizione">

    <div class="row">
        <div class="col-md-6" id="geocomplete">
            {[ "type": "text", "label": "'.tr('Indirizzo').'", "name": "gaddress", "value": "'.prepareToField($record['gaddress']).'", "extra": "data-geo=\'formatted_address\'" ]}
        </div>

        <div class="col-md-2">
            <label>&nbsp;</label>
            <br><button type="button" class="btn btn-primary" onclick="initGeocomplete();"><i class="fa fa-search"></i> '.tr('Cerca').'</button>
        </div>

        <div class="col-md-2">
            {[ "type": "text", "label": "'.tr('Latitudine').'", "name": "lat", "value": "'.prepareToField($record['lat']).'", "extra": "data-geo=\'lat\' min=\'-90\' max=\'90\' step=\'any\'", "class": "text-right" ]}
        </div>

        <div class="col-md-2">
            {[ "type": "text", "label": "'.tr('Longitudine').'", "name": "lng", "value": "'.prepareToField($record['lng']).'", "extra": "data-geo=\'lng\' min=\'-180\' max=\'180\' step=\'any\'", "class": "text-right" ]}
        </div>

    </div>

    <div class="row">
        <div class="col-md-12">
            <div id="map" style="height:400px;"></div>
        </div>
    </div>
    <div>&nbsp;</div>
    <!-- PULSANTI -->
	<div class="row">
		<div class="col-md-12 text-right">
			<button type="submit" class="btn btn-primary">
                <i class="fa fa-save"></i> '.tr('Salva').'
            </button>
		</div>
	</div>
</form>';

echo '
<script>$(document).ready(init)</script>

<script>
var indirizzi = [];
var coords = [];

$("#modals > div").on("shown.bs.modal", function () {
    if (input("lat").get() && input("lng").get()) {
        caricaMappa();
    }
});

function initGeocomplete() {
    $.ajax({
        url: "https://nominatim.openstreetmap.org/search.php?q=" + encodeURI(input("gaddress").get()) + "&format=jsonv2&accept-language='.$lang.'",
        type : "GET",
        dataType: "JSON",
        success: function(data){
            // Estrazione lista luoghi
            for (var i = 0; i < data.length; i++) {
                indirizzi.push(data[i].display_name);
                coords[data[i].display_name] = [data[i].lat, data[i].lon];
            }

            // Autocompletamento indirizzi con risposta da Nominatim
            $("#gaddress").autocomplete({
                source: indirizzi,
                minLength: 0,
                select: function(event, ui) {
                    input("lat").set(coords[ui.item.value][0]);
                    input("lng").set(coords[ui.item.value][1]);
                    input("gaddress").set(ui.item.value);
                    caricaMappa();
                }
            }).autocomplete("search", "");

            // Azzeramento indirizzi raccolti
            indirizzi = [];
        }
    });
}

var map = null;
const icon = new L.Icon({
    iconUrl: globals.rootdir + "/assets/dist/img/marker-icon.png",
    shadowUrl:globals.rootdir + "/assets/dist/img/leaflet/marker-shadow.png",
    iconSize: [25, 41],
    iconAnchor: [12, 41],
    popupAnchor: [1, -34],
    shadowSize: [41, 41]
});

function caricaMappa() {
    const lat = parseFloat(input("lat").get());
    const lng = parseFloat(input("lng").get());
   
    var container = L.DomUtil.get("map");

    if (!lat || !lng){
     
        var div = document.createElement("div");
        div.innerHTML = "<div class=\'alert alert-info\'> <i class=\'fa fa-info\'></i> '.tr('La posizione non è stata definita').'.</div>";
        container.appendChild(div);
         
        indirizzo = $("#indirizzo").val();
        citta = $("#citta").val();

        if (indirizzo || citta) {
            $("#gaddress").val(indirizzo + ", " + citta);
            initGeocomplete();
        }

        return false;
    }

    // Controllo dei limiti geografici: latitudine [-90, 90], longitudine [-180, 180]
    if (lat < -90 || lat > 90 || lng < -180 || lng > 180) {
        var div = document.createElement("div");
        div.innerHTML = "<div class=\'alert alert-warning\'> <i class=\'fa fa-warning\'></i> '.tr('Le coordinate inserite non sono valide: la latitudine deve essere compresa tra -90 e 90, la longitudine tra -180 e 180').'.</div>";
        container.appendChild(div);

        return false;
    }


    if(container._leaflet_id != null){ 
        map.eachLayer(function (layer) {
			if(layer instanceof L.Marker) {
				map.removeLayer(layer);
			}
		});
	} else {
		map = L.map("map", {
			gestureHandling: true,
			minZoom: 3,
			maxBounds: L.latLngBounds([-90, -180], [90, 180]),
			maxBoundsViscosity: 1.0
		});

		// Riattiva le interazioni se il cursore e gia dentro la mappa
		map.fire("mouseover");

		L.tileLayer("'.setting('Tile server OpenStreetMap').'", {
			maxZoom: 17,
			attribution: "© OpenStreetMap"
		}).addTo(map); 
	}

    var marker = L.marker([lat, lng], {
        icon: icon
    }).addTo(map);

    L.control
        .fullscreen({
            position: "topright",
            title: "'.tr('Vai a schermo intero').'",
            titleCancel: "'.tr('Esci dalla modalità schermo intero').'",
            content: null,
            forceSeparateButton: true,
            forcePseudoFullscreen: true,
            fullscreenElement: false
        }).addTo(map);

	map.setView([lat, lng], 14);

    map.on("click", function(e) {
        // Riconduzione delle coordinate nel range valido (latitudine [-90, 90], longitudine [-180, 180])
        const latlng = e.latlng.wrap();

        marker.setLatLng(latlng);
        input("lat").set(latlng.lat);
        input("lng").set(latlng.lng);
    });
}

// Ricaricamento della pagina alla chiusura
$("#modals > div button.close").on("click", function() {
    location.reload();
});

// Avvio ricerca indirizzo premendo Invio
$("#gaddress").on("keypress", function(e){
    if(e.which == 13){
        e.preventDefault();
        initGeocomplete();
    }
});

// Normalizzazione dei decimali con la virgola in punto
$("#form-posizione").on("change", "#lat, #lng", function () {
    $(this).val(String($(this).val()).trim().replace(",", "."));
});
</script>';
