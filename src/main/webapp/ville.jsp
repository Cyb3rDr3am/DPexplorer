<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="s" uri="/struts-tags" %>
<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Villes · DPexplorer</title>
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

			<header class="page-header">
				<h1>Gestion des villes</h1>
				<p class="lede">Consultez les villes enregistrées, leurs rues rattachées, et leurs identifiants.</p>
			</header>

			<div class="error-message">
				<s:property value="error" escapeHtml="false" />
			</div>

			<div class="center-form">
				<s:form action="villeForm">
					<s:submit value="Insérer une ville" id="insert-button" />
				</s:form>
			</div>

			<div class="table-wrap">
				<table class="form-table">
					<thead>
						<tr>
							<th>Identifiant</th>
							<th>Code postal</th>
							<th>Nom</th>
							<th>Rues</th>
							<th aria-label="Actions"></th>
						</tr>
					</thead>
					<tbody>
						<s:iterator value="villes" var="ville">
							<tr>
								<td><s:property value="#ville.id" /></td>
								<td><s:property value="#ville.cPostal.code" /></td>
								<td><s:property value="#ville.nom" /></td>
								<td>
									<ul class="ville-rues">
										<s:iterator value="#ville.rues" var="rue">
											<li><s:property value="#rue.nom" /></li>
										</s:iterator>
									</ul>
								</td>
								<td>
									<a class="row-action edit-link" href="<s:url value='villeForm'>
											<s:param name='id' value='#ville.id' />
										</s:url>" title="Modifier" aria-label="Modifier cette ville"></a>
									<s:form action="deleteVille">
										<s:hidden name="id" value="%{#ville.id}" />
										<s:submit value="❌" cssClass="delete-button" title="Supprimer" aria-label="Supprimer cette ville" />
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
