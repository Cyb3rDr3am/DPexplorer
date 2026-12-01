# DPexplorer
## Add your files

- [ ] [Create](https://docs.gitlab.com/ee/user/project/repository/web_editor.html#create-a-file) or [upload](https://docs.gitlab.com/ee/user/project/repository/web_editor.html#upload-a-file) files
- [ ] [Add files using the command line](https://docs.gitlab.com/ee/gitlab-basics/add-file.html#add-a-file-using-the-command-line) or push an existing Git repository with the following command:

```
cd existing_repo
git remote add origin https://gitlab.univ-artois.fr/dorian_drancourt/dpexplorer.git
git branch -M main
git push -uf origin main
```

## Name
DPexplorer réalisé par Liam Mayeux et Dorian Drancourt
## Description
Project to make CRUD operation on home DPE diagnostics.
## Installation
Copy the war in tomcat/webapps directory, you must have a data directory with the csv file inside the good directory to load the data

## Installation avec Docker

```
cd DPexplorer
docker compose up -d --build
```

L'application est alors disponible sur http://localhost:8080/DPexplorer/

- L'image est basée sur `tomcat:10.1-jdk17` et compile le WAR **depuis les sources** (`src/main/java`, `src/main/webapp`) à chaque build : tes modifications de code sont prises en compte avec `docker compose up -d --build`.
- La base Derby embarquée est créée dans `/data/DPEDB` (répertoire de travail de Tomcat) et persistée dans le volume Docker `dpe-db`. Au premier démarrage, le CSV est importé ; aux redémarrages suivants, la base existante est réutilisée.
- Sans Compose : `docker build -t dpexplorer . && docker run -d -p 8080:8080 -v dpe-db:/data --name dpexplorer dpexplorer`


## Authors and acknowledgment
Dorian Drancourt
Liam Mayeux

