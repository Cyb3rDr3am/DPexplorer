<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java"%>
<%@ taglib prefix="s" uri="/struts-tags"%>
<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Rues · DPexplorer</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Space+Grotesk:wght@400;500;600;700&family=Syne:wght@600;700;800&display=swap" rel="stylesheet">
<link rel="stylesheet" href="./css/app.css">
</head>
<body class="page-add">
	<div class="container">
		<%@ include file="fragments/sidebar.jspf" %>
		<main class="right-part-container">
			<% String subnav = "rue"; %>
			<%@ include file="fragments/subnav.jspf" %>

			<header class="page-header">
				<h1>Gestion des rues</h1>
				<p class="lede">Ajoutez une rue ou supprimez-en une existante.</p>
			</header>

			<div class="error-message">
				<s:property value="error" escapeHtml="false" />
			</div>

			<div class="bottom-container">
				<div class="form-card">
					<h1 class="form-title">Ajouter une rue</h1>
					<s:form action="insertRue">
						<s:textfield name="nom" label="Nom de la rue" required="required" />
						<div class="submit-container">
							<s:submit value="Insérer" cssClass="blue-submit-button" />
						</div>
					</s:form>
				</div>
			</div>

			<div class="table-wrap after-card">
				<table class="form-table">
					<thead>
						<tr>
							<th>Identifiant</th>
							<th>Nom</th>
							<th aria-label="Actions"></th>
						</tr>
					</thead>
					<tbody>
						<s:iterator value="rues" var="rue">
							<tr>
								<td><s:property value="#rue.id" /></td>
								<td><s:property value="#rue.nom" /></td>
								<td>
									<s:form action="deleteRue">
										<s:hidden name="id" value="%{#rue.id}" />
										<s:submit value="❌" cssClass="delete-button" title="Supprimer" aria-label="Supprimer cette rue" />
									</s:form>
								</td>
							</tr>
						</s:iterator>
					</tbody>
				</table>
			</div>
		</main>
	</div>
</body>
</html>
