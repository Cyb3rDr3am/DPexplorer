<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="s" uri="/struts-tags" %>
<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Formulaire ville · DPexplorer</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Space+Grotesk:wght@400;500;600;700&family=Syne:wght@600;700;800&display=swap" rel="stylesheet">
<link rel="stylesheet" href="./css/app.css">
</head>
<body class="page-add">
	<div class="container">
		<%@ include file="fragments/sidebar.jspf" %>
		<main class="right-part-container">
			<% String subnav = "ville"; %>
			<%@ include file="fragments/subnav.jspf" %>
			<div class="bottom-container">
				<div class="form-card">
					<s:if test="%{villeForm.id != null}">
						<h1 class="form-title">Modifier une ville</h1>
					</s:if>
					<s:else>
						<h1 class="form-title">Insérer une ville</h1>
					</s:else>
					<s:form action="villeForm">
						<s:hidden name="villeForm.id" />
						<s:fielderror fieldName="villeForm.cPostal" />
						<s:textfield name="villeForm.cPostal" label="Code Postal" />
						<s:fielderror fieldName="villeForm.nom" />
						<s:textfield name="villeForm.nom" label="Nom" />
						<s:fielderror fieldName="villeForm.idRues" />
						<s:select label="Rues rattachées"
							name="villeForm.idRues"
							multiple="true"
							id="idRues"
							list="rues"
							listKey="id"
							listValue="nom"
							hidden="true" />
						<s:select
							id="idRue"
							list="rues"
							listKey="id"
							listValue="nom"
							headerKey="-1"
							headerValue="-- Ajouter une rue --"
							onChange="addRue()"
							cssClass="custom-select"
							label="Ajouter une rue" />
						<div class="submit-container">
							<s:submit value="Enregistrer" cssClass="blue-submit-button" />
						</div>
					</s:form>
				</div>
			</div>
		</main>
	</div>
</body>
<script>
	function addRue() {
		var select = document.getElementById("idRue");
		var multiselect = document.getElementById("idRues");
		for (var i = 0; i < multiselect.options.length; i++) {
			  var option = multiselect.options[i];
			  if (option.value === select.value) {
				  addRueListe(option);
				  break;
			  }
		}
	}
	function addRueListe(option) {
		var select = document.getElementById("idRue");
		var multiselect = document.getElementById("idRues");
		var listRue = document.getElementById("listRue");
	    option.selected = true;
	    select.remove(select.selectedIndex);
	    select.options[0].selected = true;
	    var li = document.createElement("li");
	    var deleteButton = document.createElement("button");
	    deleteButton.textContent = "Retirer";

	    deleteButton.addEventListener("click", function () {
	      option.selected = false;
		  var newOption = document.createElement("option");
		  newOption.value = option.value;
		  newOption.textContent = option.textContent;
		  select.appendChild(newOption);
	      li.parentNode.removeChild(li);
	    });
	    li.textContent = option.textContent;
	    li.appendChild(deleteButton);
	    listRue.appendChild(li);
	}
	window.onload = function() {
		document.querySelectorAll('ul.errorMessage').forEach(el => el.remove());
		var ulElement = document.createElement("ul");
		ulElement.id = "listRue";
		var idRueElement = document.getElementById("idRue");
		idRueElement.parentNode.insertBefore(ulElement, idRueElement.nextSibling);
		var select = document.getElementById("idRue");
		var multiselect = document.getElementById("idRues");
		for (var i = 0; i < multiselect.options.length; i++) {
			  var option = multiselect.options[i];
				if (option.selected) {
					select.value = option.value;
					addRueListe(option);
				}
		}

	}
</script>
</html>
