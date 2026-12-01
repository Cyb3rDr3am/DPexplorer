<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="s" uri="/struts-tags" %>
<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Test · DPexplorer</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Space+Grotesk:wght@400;500;600;700&family=Syne:wght@600;700;800&display=swap" rel="stylesheet">
<link rel="stylesheet" href="./css/app.css">
</head>
<body class="page-test">
	<div class="container">
		<%@ include file="fragments/sidebar.jspf" %>
		<main class="right-part-container">
			<header class="page-header">
				<h1>${message}</h1>
			</header>
			<div class="table-wrap">
				<table class="form-table">
					<thead>
						<tr>
							<th>Identifiant</th>
							<th>Classe</th>
							<th>Bâtiment</th>
							<th aria-label="Actions"></th>
						</tr>
					</thead>
					<tbody>
						<s:iterator value="batiments" var="batiment">
							<tr>
								<td><s:property value="#batiment.id" /></td>
								<td>
									<span class="chip bgColor<s:property value='#batiment.diagnostic.cEnergetique'/>">
										<s:property value="#batiment.diagnostic.cEnergetique" />
									</span>
								</td>
								<td><s:property value="#batiment" /></td>
								<td>
									<a class="row-action edit-link" href="<s:url value='submitDPE'>
											<s:param name='id' value='#batiment.id' />
										</s:url>" title="Modifier" aria-label="Modifier"></a>
									<a class="row-action delete-button" href="<s:url value='deleteDPE'>
											<s:param name='id' value='#batiment.id' />
										</s:url>" title="Supprimer" aria-label="Supprimer"></a>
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
