--  50_git_oeffentlich.sql
--  Wie 50_git.sql, jedoch ohne Zugangsdaten.
--
--  Fuer ein oeffentliches Repository verlangt Snowflake kein Secret. Ein Secret
--  mit leerem Passwort waere nicht zulaessig, deshalb diese zweite Fassung.
--  Der Orchestrator waehlt sie, wenn GIT_TOKEN nicht gesetzt ist.
--
--  Platzhalter:
--    ${WAREHOUSE}    Name des Compute Warehouse
--    ${GIT_PRAEFIX}  Erlaubte Adresse, etwa https://github.com/syX113/hzw-ada-data-setup
--    ${GIT_ORIGIN}   Vollstaendige Repository-Adresse mit .git

USE ROLE ACCOUNTADMIN;
USE WAREHOUSE ${WAREHOUSE};

CREATE DATABASE IF NOT EXISTS WERKSTATT
  COMMENT = 'Git-Anbindung und Workspaces';
CREATE SCHEMA IF NOT EXISTS WERKSTATT.GIT;

CREATE OR REPLACE API INTEGRATION GITHUB_INTEGRATION
  API_PROVIDER = git_https_api
  API_ALLOWED_PREFIXES = ('${GIT_PRAEFIX}')
  ENABLED = TRUE
  COMMENT = 'Ausgehende Verbindung zum oeffentlichen Kursrepository';

CREATE OR REPLACE GIT REPOSITORY WERKSTATT.GIT.KURSREPOSITORY
  API_INTEGRATION = GITHUB_INTEGRATION
  ORIGIN = '${GIT_ORIGIN}'
  COMMENT = 'Kursrepository, Grundlage fuer Workspaces im Snowsight';

ALTER GIT REPOSITORY WERKSTATT.GIT.KURSREPOSITORY FETCH;

GRANT USAGE ON DATABASE WERKSTATT TO ROLE KURS;
GRANT USAGE ON SCHEMA WERKSTATT.GIT TO ROLE KURS;
GRANT READ ON GIT REPOSITORY WERKSTATT.GIT.KURSREPOSITORY TO ROLE KURS;
GRANT USAGE ON INTEGRATION GITHUB_INTEGRATION TO ROLE KURS;
