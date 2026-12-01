--  50_git.sql
--  API-Integration und Git-Repository, damit im Snowsight Workspaces aus dem
--  Repository erzeugt werden koennen.
--
--  Die API-Integration erlaubt Snowflake ausgehende Verbindungen zu den unter
--  ALLOWED_PREFIXES genannten Adressen. Sie ist bewusst auf das
--  Kursrepository begrenzt.
--
--  Ein oeffentliches Repository braucht keine Zugangsdaten. Fuer ein privates
--  wird ein SECRET mit einem Personal Access Token gesetzt; ${GIT_TOKEN} bleibt
--  in diesem Fall nicht leer.
--
--  Platzhalter:
--    ${WAREHOUSE}      Name des Compute Warehouse
--    ${GIT_PRAEFIX}    Erlaubte Adresse, etwa https://github.com/syX113/hzw-ada-data-setup
--    ${GIT_ORIGIN}     Vollstaendige Repository-Adresse mit .git
--    ${GIT_BENUTZER}   GitHub-Benutzername, nur bei privatem Repository
--    ${GIT_TOKEN}      Personal Access Token, nur bei privatem Repository

USE ROLE ACCOUNTADMIN;
USE WAREHOUSE ${WAREHOUSE};

CREATE DATABASE IF NOT EXISTS WERKSTATT
  COMMENT = 'Git-Anbindung und Workspaces';
CREATE SCHEMA IF NOT EXISTS WERKSTATT.GIT;

--  Zugangsdaten fuer ein privates Repository. Bei einem oeffentlichen
--  Repository bleibt das Secret ungenutzt; es wird trotzdem angelegt, damit
--  der Wechsel auf privat spaeter nur eine Zeile kostet.
CREATE OR REPLACE SECRET WERKSTATT.GIT.GITHUB_ZUGANG
  TYPE = PASSWORD
  USERNAME = '${GIT_BENUTZER}'
  PASSWORD = '${GIT_TOKEN}'
  COMMENT = 'Personal Access Token fuer das Kursrepository';

CREATE OR REPLACE API INTEGRATION GITHUB_INTEGRATION
  API_PROVIDER = git_https_api
  API_ALLOWED_PREFIXES = ('${GIT_PRAEFIX}')
  ALLOWED_AUTHENTICATION_SECRETS = (WERKSTATT.GIT.GITHUB_ZUGANG)
  ENABLED = TRUE
  COMMENT = 'Ausgehende Verbindung zum Kursrepository auf GitHub';

CREATE OR REPLACE GIT REPOSITORY WERKSTATT.GIT.KURSREPOSITORY
  API_INTEGRATION = GITHUB_INTEGRATION
  GIT_CREDENTIALS = WERKSTATT.GIT.GITHUB_ZUGANG
  ORIGIN = '${GIT_ORIGIN}'
  COMMENT = 'Kursrepository, Grundlage fuer Workspaces im Snowsight';

--  Den Stand einmal abrufen, damit die Verbindung nachweislich steht.
ALTER GIT REPOSITORY WERKSTATT.GIT.KURSREPOSITORY FETCH;

--  Die Teilnehmenden sollen Workspaces aus dem Repository erzeugen koennen.
GRANT USAGE ON DATABASE WERKSTATT TO ROLE KURS;
GRANT USAGE ON SCHEMA WERKSTATT.GIT TO ROLE KURS;
GRANT READ ON GIT REPOSITORY WERKSTATT.GIT.KURSREPOSITORY TO ROLE KURS;
GRANT USAGE ON INTEGRATION GITHUB_INTEGRATION TO ROLE KURS;

--  Hinweis: Ein Workspace wird im Snowsight erzeugt unter Projects, Workspaces,
--  From Git repository. Die Integration und das Repository muessen dafuer
--  vorhanden sein; beides legt dieses Skript an.
