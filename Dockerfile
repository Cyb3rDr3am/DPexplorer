# DPexplorer — application Struts 2 (Jakarta EE 10), compilée depuis les sources.
# Struts 7 / jakarta.* nécessite Tomcat 10.1+ et Java 17+.

# ---- Stage 1 : compilation du WAR depuis les sources ----
FROM tomcat:10.1-jdk17 AS build
WORKDIR /build

COPY src/main/java ./java
COPY src/main/resources ./resources
COPY src/main/webapp ./webapp

# Compiler les sources (servlet-api.jar fourni par l'image Tomcat)
RUN mkdir -p webapp/WEB-INF/classes \
 && find java -name '*.java' > sources.txt \
 && javac -encoding UTF-8 -nowarn \
      -cp "webapp/WEB-INF/lib/*:/usr/local/tomcat/lib/servlet-api.jar" \
      -d webapp/WEB-INF/classes @sources.txt \
 && cp resources/struts.xml webapp/WEB-INF/classes/struts.xml \
 && cd webapp && jar -cf /build/DPexplorer.war .

# ---- Stage 2 : image d'exécution ----
FROM tomcat:10.1-jdk17

# Nettoyer les webapps par défaut (docs, examples, manager, ...)
RUN rm -rf /usr/local/tomcat/webapps/*

# Déployer le WAR compilé (contexte : /DPexplorer)
COPY --from=build /build/DPexplorer.war /usr/local/tomcat/webapps/DPexplorer.war

# L'application crée sa base Derby embarquée dans ./DPEDB, relatif au
# répertoire de travail du process Tomcat. On place ce répertoire dans /data
# (et PAS dans /usr/local/tomcat) : Derby refuse de créer une base dans un
# dossier existant (erreur XBM0J), donc le point de montage du volume ne doit
# pas pré-exister. Montez un volume sur /data (voir docker-compose.yml) pour
# persister la base : au premier démarrage /data/DPEDB n'existe pas et Derby
# le crée dans le volume.
RUN mkdir -p /data
WORKDIR /data

EXPOSE 8080
