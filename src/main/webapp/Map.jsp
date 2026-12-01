<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="s" uri="/struts-tags" %>
<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Carte des bâtiments · DPexplorer</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Space+Grotesk:wght@400;500;600;700&family=Syne:wght@600;700;800&display=swap" rel="stylesheet">
<link rel="stylesheet" href="./css/app.css">
<link rel="stylesheet" href="https://unpkg.com/leaflet@1.7.1/dist/leaflet.css" />
<script src="https://unpkg.com/leaflet@1.7.1/dist/leaflet.js"></script>
</head>
<body class="page-map">
	<div class="container">
		<%@ include file="fragments/sidebar.jspf" %>

		<main class="right-part-container">
			<header class="page-header">
				<h1>Carte des bâtiments</h1>
				<p class="lede">Sélectionnez une ville puis une rue pour localiser les logements et connaître la répartition des classes énergétiques.</p>
			</header>

			<div class="map-layout">
				<div class="card map-form">
					<form action="Map" method="post">
						<div class="part-map-form">
							<div class="map-fields">
								<label for="villeSelected">Ville</label>
								<s:select
									id="villeSelected"
									name="villeSelected"
									list="listVilles"
									listKey="id"
									listValue="cPostal.code + ' ' + nom"
									cssClass="input-filter"
									headerKey="-1"
									headerValue="-- Sélectionner --"
									/>
								<label for="rueSelected">Rue</label>
								<s:select
									id="rueSelected"
									name="rueSelected"
									list="{}"
									listKey="id"
									listValue="nom"
									cssClass="input-filter"
									headerKey="-1"
									headerValue="-- Sélectionner --"
									disabled="true"
									/>
								<label for="numeroSelected">Numéro</label>
								<s:select
									name="numeroSelected"
									id="numeroSelected"
									list="{}"
									listKey="numero"
									listValue="numero"
									cssClass="input-filter"
									headerKey="-1"
									headerValue="Tous"
									disabled="true"
									/>
								<button name="actionName" id="rechercher-adresse" value="Rechercher par adresse" class="btn-primary" type="submit">
									Rechercher par adresse
								</button>
							</div>
						</div>
					</form>
				</div>

				<div class="card map-card">
					<div id="map" role="application" aria-label="Carte des bâtiments"></div>
				</div>
			</div>
		</main>
	</div>
</body>

<script>

// Vérifier si l'utilisateur a internet
fetch('https://www.google.com', { mode: 'no-cors' })
	.catch(error => {
		["villeSelected", "classEnergySelect", "rechercher-classe"].forEach(id => {
			const el = document.getElementById(id);
			if (el) el.disabled = true;
		});
	})

var defaultLatitude = 50.7;
var defaultLongitude = 2.23;

async function assignDefaultCoordinates() {
	try {
		var resp = await getCoordinates("Pas-de-Calais, France");
		if (resp.lat != -1 && resp.lon != -1) {
			defaultLatitude = resp.lat;
			defaultLongitude = resp.lon;
		}
	} catch {}
}
assignDefaultCoordinates();

var map = L.map('map');

if ("geolocation" in navigator) {

    navigator.geolocation.getCurrentPosition(function(position) {
        latitude = position.coords.latitude;
        longitude = position.coords.longitude;
        map.setView([latitude, longitude], 13);
    }, function(error) {
    	map.setView([defaultLatitude, defaultLongitude], 13);
    });

} else {
    console.error("Geolocation is not supported by this browser.");
    map.setView([defaultLatitude, defaultLongitude], 13);
}

L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png').addTo(map);

var markersLayer = L.layerGroup().addTo(map);

function sleep(ms) {
    return new Promise(resolve => setTimeout(resolve, ms));
}

async function getCoordinates(adresse) {

    // Nominatim limite a 1 requete/seconde : on retente une fois apres une pause
    for (var tentative = 0; tentative < 2; tentative++) {

        try {
            const response = await fetch('${path}//coordinatesMap.action?adresse=' + encodeURIComponent(adresse));
            if (!response.ok) throw new Error("HTTP " + response.status);
            const data = await response.json();
            if (data.lat != -1 && data.lon != -1) return data;
        } catch (error) {

        }
        await sleep(1500);
    }
    return { lat: -1, lon: -1 };
}

//////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////

async function centerMapOn(candidates, zoom) {

    // essaie chaque adresse candidate jusqu'a obtenir des coordonnees (repli sur la ville, puis le departement)
    for (var i = 0; i < candidates.length; i++) {

        const resp = await getCoordinates(candidates[i] + ", France");
        if (resp.lat != -1 && resp.lon != -1) {

            map.setView([resp.lat, resp.lon], zoom);
            return [resp.lat, resp.lon];
        }
        await sleep(1100);
    }
    return null;
}

async function loadDataRues(idVille, select) {

    return new Promise((resolve, reject) => {

        fetch('${path}//listRue.action?idVille=' + idVille)
        .then(response => response.json())
        .then(data => {

            for (var i = select.options.length - 1; i > 0; i--) {

            	select.remove(i);
        	}
            for (k in data) {
                let nouvelleOption = document.createElement("option");
                nouvelleOption.text = data[k]["nom"];
                nouvelleOption.value = data[k]["id"];
                select.appendChild(nouvelleOption);
            }
            resolve();
        })
        .catch(error => {
            reject(error);
        });
    });
}

async function loadDataNumeros(idVille, idRue, select) {

    return new Promise((resolve, reject) => {

        fetch('${path}//listDPE.action?idVille=' + idVille + '&idRue=' + idRue)
        .then(response => response.json())
        .then(data => {

            for (var i = select.options.length - 1; i > 0; i--) {

            	select.remove(i);
        	}
            for (k in data) {
                let nouvelleOption = document.createElement("option");
                nouvelleOption.text = data[k]["numero"];
                nouvelleOption.value = data[k]["numero"];
                select.appendChild(nouvelleOption);
            }
            resolve();
        })
        .catch(error => {
            reject(error);
        });
    });
}

async function getDataDPE(idVille, idRue, numero) {

	try {
        const response = await fetch('${path}//listDPE.action?' +
      		'idVille=' + (idVille ? + idVille : '-1') +
      		'&idRue=' + (idRue ? idRue : '-1') +
      		'&numero=' + (numero ?  + numero : '-1')
        );
        const data = await response.json();
        return data;
    } catch (error) {
        throw error;
    }
}

var idVilleSelected = -1;
var idRueSelected = -1;
var numeroSelected = -1;
document.getElementById("villeSelected").value = "-1";

// load rues
document.getElementById("villeSelected").addEventListener("change", async () => {
	idVilleSelected = document.getElementById("villeSelected").value;
	document.getElementById("rueSelected").disabled = idVilleSelected == -1;
	if (idVilleSelected != -1) {
		var selectRues = document.getElementById('rueSelected');
		await loadDataRues(idVilleSelected, selectRues);
		document.getElementById("rueSelected").disabled = false;
		var valueVille = document.getElementById("villeSelected").options[document.getElementById("villeSelected").selectedIndex].innerText;
		await centerMapOn([valueVille, "Pas-de-Calais"], 13);
	} else {
		rueSelected = -1;
		document.getElementById("rueSelected").disabled = true;
		document.getElementById("rechercher-adresse").disabled = true;
	}
	document.getElementById("rueSelected").value = -1;
	document.getElementById("numeroSelected").value = -1;
	numeroSelected = -1;
	document.getElementById("numeroSelected").disabled = true;
});

// load numeros
document.getElementById("rueSelected").addEventListener("change", async () => {
	idRueSelected = document.getElementById("rueSelected").value;
	if (idRueSelected != -1) {
		var selectNumero = document.getElementById('numeroSelected');
		await loadDataNumeros(idVilleSelected, idRueSelected, selectNumero);
		document.getElementById("numeroSelected").disabled = false;
		var valueRue = document.getElementById("rueSelected").options[document.getElementById("rueSelected").selectedIndex].innerText;
		var valueVille = document.getElementById("villeSelected").options[document.getElementById("villeSelected").selectedIndex].innerText;
		await centerMapOn([valueRue + ", " + valueVille, valueVille], 16);
	} else {
		document.getElementById("numeroSelected").disabled = true;
		numeroSelected = -1;
		document.getElementById("numeroSelected").value = -1;
	}
});

document.getElementById("numeroSelected").addEventListener("change", async () => {
	numeroSelected = document.getElementById("numeroSelected").value;
	if (numeroSelected != -1 && idRueSelected != -1) {
		var valueRue = document.getElementById("rueSelected").options[document.getElementById("rueSelected").selectedIndex].innerText;
		var valueVille = document.getElementById("villeSelected").options[document.getElementById("villeSelected").selectedIndex].innerText;
		await centerMapOn([numeroSelected + " " + valueRue + ", " + valueVille, valueRue + ", " + valueVille, valueVille], 18);
	}
});


document.getElementById("rechercher-adresse").addEventListener("click", async (event) => {
	event.preventDefault();
	markersLayer.clearLayers();
	const valueNumero = document.getElementById("numeroSelected").value;
	const valueRue = document.getElementById("rueSelected").options[document.getElementById("rueSelected").selectedIndex].innerText;
	const valueVille = document.getElementById("villeSelected").options[document.getElementById("villeSelected").selectedIndex].innerText;
	var adresse = "";
	if (idVilleSelected == -1) adresse = "Pas-de-Calais";
	else if (idRueSelected == -1) adresse = valueVille;
	else adresse = valueRue + ", " + valueVille;
	const respBatiments = await getDataDPE(idVilleSelected, idRueSelected, valueNumero);
	// un point par DPE, colore selon sa classe energetique
	var cacheCoord = {};
	var bounds = [];
	var maxAdresses = 200; // Nominatim est limite a 1 req/s : au-dela on arrete de geocoder
	var nbGeocodes = 0;
	for (var i = 0; i < respBatiments.length; i++) {
		var b = respBatiments[i];
		var classe = b.diagnostic.cEnergetique;
		var adresseB = b.numero + " " + b.rue.nom + ", " + b.ville.cPostal.code + " " + b.ville.nom;
		var key = adresseB.toLowerCase();
		var resp = cacheCoord[key];
		if (!resp) {
			if (nbGeocodes >= maxAdresses) continue;
			nbGeocodes++;
			resp = await getCoordinates(adresseB + ", France");
			cacheCoord[key] = resp;
			await sleep(1100);
		}
		if (resp.lat == -1 || resp.lon == -1) continue;
		var latlng = [resp.lat, resp.lon];
		var icone = L.divIcon({
			className: "dpe-marker dpe-marker-" + classe,
			html: classe,
			iconSize: [30, 30],
			iconAnchor: [15, 15],
			popupAnchor: [0, -16]
		});
		L.marker(latlng, { icon: icone }).addTo(markersLayer)
			.bindPopup("<span class=\"chip bgColor" + classe + "\">" + classe + "</span> " + adresseB +
				"<br/>Conso : " + b.diagnostic.consommation + " kWh/m²/an");
		bounds.push(latlng);
	}
	if (bounds.length > 0) {
		map.fitBounds(bounds, { padding: [40, 40] });
	} else {
		// repli : centre sur la zone choisie meme si aucun point n'a pu etre place
		var candidats = [adresse];
		if (idRueSelected != -1) candidats.push(valueVille);
		if (idVilleSelected != -1) candidats.push("Pas-de-Calais");
		await centerMapOn(candidats, 13);
	}
});

</script>
</html>
