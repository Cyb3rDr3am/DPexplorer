<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ taglib prefix="s" uri="/struts-tags"%>
<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Formulaire DPE · DPexplorer</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Space+Grotesk:wght@400;500;600;700&family=Syne:wght@600;700;800&display=swap" rel="stylesheet">
<link rel="stylesheet" href="./css/app.css">
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<link href="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/css/select2.min.css" rel="stylesheet" />
<script src="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/js/select2.min.js"></script>
</head>
<body class="page-add">
	<div class="container">
		<%@ include file="fragments/sidebar.jspf" %>
		<main class="right-part-container">
			<% String subnav = "dpe"; %>
			<%@ include file="fragments/subnav.jspf" %>
			<div class="bottom-container">
				<div class="form-card">
					<s:actionerror />
					<s:if test="%{dpeForm.id != null}">
						<h1 class="form-title">Modifier un DPE</h1>
					</s:if>
					<s:else>
						<h1 class="form-title">Insérer un DPE</h1>
					</s:else>
					<s:form action="submitDPE">
						<s:hidden name="dpeForm.id" />
						<s:fielderror fieldName="dpeForm.idCodePostal" />
						<s:select label="Code Postal" name="dpeForm.idCodePostal"
							id="idCodePostal" list="codePostals" listKey="id" listValue="code"
							headerKey="-1" headerValue="-- Sélectionner --" onChange="loadVilles()"
							cssClass="custom-select" />
						<s:fielderror fieldName="dpeForm.idVille" />
						<s:select label="Ville" name="dpeForm.idVille" id="idVille"
							list="villes" listKey="id" listValue="nom" headerKey="-1"
							headerValue="-- Sélectionner --" onChange="loadRues()"
							cssClass="custom-select" />
						<s:fielderror fieldName="dpeForm.idRue" />
						<s:select label="Rue" name="dpeForm.idRue" id="idRue" list="rues"
							listKey="id" listValue="nom" headerKey="-1"
							headerValue="-- Sélectionner --" cssClass="custom-select" />
						<s:fielderror fieldName="dpeForm.classeEnergetique" />
						<s:radio name="dpeForm.classeEnergetique"
							list="classeEnergetiqueList" label="Classe Énergétique"
							cssClass="classeEnergetique" />
						<s:textfield name="dpeForm.consommation" label="Consommation (kWh/m²/an)" />
						<s:fielderror fieldName="dpeForm.numeroVoie" />
						<s:textfield name="dpeForm.numeroVoie" label="Numéro de Voie" />
						<s:fielderror fieldName="dpeForm.anneeConstruction" />
						<s:textfield name="dpeForm.anneeConstruction"
							label="Année de Construction" />
						<div class="submit-container">
							<s:submit value="Enregistrer" cssClass="blue-submit-button" />
						</div>
					</s:form>
				</div>
			</div>
		</main>
	</div>
</body>
<script type="text/javascript">
function loadData(url, id, select) {
    // Return a new Promise
    return new Promise((resolve, reject) => {
        fetch('${path}/' + url + id)
        .then(response => response.json())
        .then(data => {
            console.log(data);
            while (select.options.length > 1) {
                select.remove(1);
            }
            for (k in data) {
                let nouvelleOption = document.createElement("option");
                nouvelleOption.text = data[k]["nom"];
                nouvelleOption.value = data[k]["id"];
                select.appendChild(nouvelleOption);
            }
            resolve(); // Resolve the promise when done
        })
        .catch(error => {
            console.error('Error:', error);
            reject(error); // Reject the promise on error
        });
    });
}
async function loadVilles() {
	await loadData("/listVille.action?idCodePostal=",document.getElementById("idCodePostal").value,document.getElementById("idVille"));
	await loadRues();
}
async function loadRues() {
	await loadData("/listRue.action?idVille=",document.getElementById("idVille").value,document.getElementById("idRue"));
}
window.onload = async function() {
	document.querySelectorAll('ul.errorMessage').forEach(el => el.remove());
	<s:if test="%{dpeForm.idCodePostal != null}">
		document.getElementById("idCodePostal").value = ${dpeForm.idCodePostal}
	</s:if>
	await loadVilles();
	<s:if test="%{dpeForm.idVille != null}">
		document.getElementById("idVille").value = ${dpeForm.idVille}
	</s:if>
	await loadRues();
	<s:if test="%{dpeForm.idRue != null}">
		document.getElementById("idRue").value = ${dpeForm.idRue}
	</s:if>
	$('#idVille').select2();
	$('#idCodePostal').select2();
	$('#idRue').select2();
};
</script>
</html>
