<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="s" uri="/struts-tags" %>
<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Recherche · DPexplorer</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Space+Grotesk:wght@400;500;600;700&family=Syne:wght@600;700;800&display=swap" rel="stylesheet">
<link rel="stylesheet" href="./css/app.css">
</head>
<body class="page-search">

	<div class="container">
		<%@ include file="fragments/sidebar.jspf" %>

		<main class="right-part-container">

			<header class="page-header">
				<h1>Explorer les diagnostics</h1>
				<p class="lede">Recherchez un logement par nom de rue ou de ville, triez les colonnes et filtrez par classe énergétique.</p>
				<div class="dpe-scale" aria-hidden="true">
					<span class="dpe-row"><span class="dpe-bar bar-a">A</span></span>
					<span class="dpe-row"><span class="dpe-bar bar-b">B</span></span>
					<span class="dpe-row"><span class="dpe-bar bar-c">C</span></span>
					<span class="dpe-row"><span class="dpe-bar bar-d">D</span></span>
					<span class="dpe-row"><span class="dpe-bar bar-e">E</span></span>
					<span class="dpe-row"><span class="dpe-bar bar-f">F</span></span>
					<span class="dpe-row"><span class="dpe-bar bar-g">G</span></span>
				</div>
				<p class="dpe-caption">Étiquette énergie — de A (excellent) à G (passoire énergétique)</p>
			</header>

			<form action="SearchForm" method="post">

				<div class="filter-form" role="search">
					<div class="part-filter-form">
						<s:textfield label="Recherche par mot" type="text" name="searchInput" cssClass="input-filter"
							placeholder="Nom de rue et ville" />
					</div>
					<div class="part-filter-form">
						<s:select list="{'Tous','A','B','C','D','E','F'}" name="classEnergySelect"
							cssClass="input-filter" label="Classe(s) énergétique(s)" />
					</div>
					<div class="part-filter-form part-filter-submit">
						<s:submit name="actionName" value="Rechercher" cssClass="btn-primary" />
					</div>
				</div>

				<div class="table-wrap">
					<table class="form-table">
						<thead>
							<tr>
								<s:iterator value="columnNames" var="colName">
									<th>
										<s:if test="#colName != 'Actions'">
											<s:url var="actionSortingURL">
												<s:param name="search"><s:property value="searchInput" /></s:param>
												<s:param name="class"><s:property value="classEnergySelect" /></s:param>
												<s:param name="sortBy"><s:property value="#colName" /></s:param>
												<s:param name="page"><s:property value="currentPage" /></s:param>
												<s:param name="isAscending">
													<s:if test="#colName == columnSorted">
														<s:if test="isAscending">false</s:if>
														<s:else>true</s:else>
													</s:if>
													<s:else>true</s:else>
												</s:param>
												<s:param name="searchInput"><s:property value="searchInput" /></s:param>
											</s:url>
											<a class="sort-link" href="${actionSortingURL}">
												<span class="button-table">
													<s:property value="#colName" />
													<s:if test='#colName == columnSorted'>
														<s:if test='isAscending'>
															<span class="sort-arrow">↓</span>
														</s:if>
														<s:else>
															<span class="sort-arrow">↑</span>
														</s:else>
													</s:if>
												</span>
											</a>
										</s:if>
									</th>
								</s:iterator>
							</tr>
						</thead>
						<tbody>
							<s:iterator value="batimentsResp" var="batiment">
								<tr>
									<td><s:property value="#batiment.id" /></td>
									<td><s:property value="#batiment.numero" /></td>
									<td><s:property value="#batiment.nomRue" /></td>
									<td><s:property value="#batiment.nomVille" /></td>
									<td><s:property value="#batiment.codePostal" /></td>
									<td><s:property value="#batiment.anneeConstruction" /></td>
									<td><s:property value="#batiment.consommation" /></td>
									<td>
										<span class="chip bgColor<s:property value='#batiment.classeEnergetique.toString()'/>">
											<s:property value='#batiment.classeEnergetique.toString()' />
										</span>
									</td>
									<td>
										<button class="actions-button icon-edit" type="button" name="actionName" value="Modifier" title="Modifier" aria-label="Modifier ce diagnostic"></button>
										<button class="actions-button icon-delete" type="submit" name="actionName" value="Supprimer<s:property value='#batiment.id'/>"
											title="Supprimer" aria-label="Supprimer ce diagnostic"></button>
									</td>
								</tr>
							</s:iterator>
						</tbody>
					</table>
				</div>

				<nav class="pagination" aria-label="Pagination des résultats">
					<s:iterator value="numPageDisplayed" var="numPage">
						<s:if test='#numPage == currentPage'>
							<s:submit disabled="true" cssClass="page-input" value="%{numPage}" name="actionName" />
						</s:if>
						<s:elseif test='#numPage == "..."'>
							<span class="page-input"><s:property value="#numPage" /></span>
						</s:elseif>
						<s:else>
							<s:url var="actionPageURL">
								<s:param name="search"><s:property value="searchInput" /></s:param>
								<s:param name="class"><s:property value="classEnergySelect" /></s:param>
								<s:param name="sortBy"><s:property value="columnSorted" /></s:param>
								<s:param name="page"><s:property value="#numPage" /></s:param>
								<s:param name="isAscending"><s:property value="isAscending" /></s:param>
							</s:url>
							<a class="sort-link" href="${actionPageURL}">
								<span class="page-input"><s:property value="numPage" /></span>
							</a>
						</s:else>
					</s:iterator>
				</nav>
			</form>

		</main>
	</div>

</body>
<script>
document.addEventListener("DOMContentLoaded", function() {
    var buttons = document.querySelectorAll(".actions-button");

    buttons.forEach(function(button) {

        if (button.getAttribute("title") === "Modifier") {
            button.addEventListener("click", async function() {
            	event.preventDefault();
                const batimentId = this.closest("tr").querySelector("td:nth-child(1)").textContent;
                window.location.href = "${path}/submitDPE?id=" + batimentId;
            });
        }
    });
});
</script>
</html>
