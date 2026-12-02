-- Übergabe an Tag 15: die Plattform aus dem Repository neu herstellen
--
-- Führt alle Dateien des Projekttags in der Reihenfolge des Tages aus, jede
-- Teamdatei in der Rolle und im Warehouse ihres Teams. So gehört jedes Objekt
-- wieder dem Team, das es verantwortet («owner»).
--
-- Quelle            die Referenzlösungen im Ordner Lösungen/tag08_datenplattform.
--                   Wer die eigenen, ausgefüllten Teamdateien verwenden will,
--                   ersetzt die Pfade durch tag08_datenplattform/sql/... ohne
--                   «_loesung».
-- Voraussetzung     Kurs-Setup der Instanz (Git-Repository WERKSTATT.GIT.KURSREPOSITORY,
--                   Benutzer mit ACCOUNTADMIN und DEFAULT_SECONDARY_ROLES ALL);
--                   die Lösungen sind im Kursrepository veröffentlicht.
-- Ergebnis          Stand am Ende des Kurstags, alle drei Nachlieferungen
--                   übernommen; Kontrollwerte in Abschnitt 6
-- Laufzeit          einige Minuten, vor allem Bestand und Event Stream
-- Hinweis           EXECUTE IMMEDIATE FROM liefert nur das Ergebnis der letzten
--                   Anweisung einer Datei. Die Prüf-Queries am Ende der Dateien
--                   laufen mit, ihr Ergebnis ist hier nicht zu sehen.
--                   Ungetestet: Pfad mit Umlaut und USE-Anweisungen in den
--                   ausgeführten Dateien. Scheitert ein Schritt, die Datei im
--                   Workspace öffnen und von Hand ausführen.

USE ROLE ACCOUNTADMIN;
USE WAREHOUSE CAS_WH;
ALTER GIT REPOSITORY WERKSTATT.GIT.KURSREPOSITORY FETCH;

-- ---------------------------------------------------------------
-- 0  Plattform: Datenbank, Rollen, Warehouses, Landing Zone, Kalender und Kanal
EXECUTE IMMEDIATE FROM '@WERKSTATT.GIT.KURSREPOSITORY/branches/main/tag08_datenplattform/sql/00_setup/00_setup_plattform.sql';
EXECUTE IMMEDIATE FROM '@WERKSTATT.GIT.KURSREPOSITORY/branches/main/tag08_datenplattform/sql/00_setup/10_setup_kalender_kanal.sql';

-- alle drei Nachlieferungen auf einmal: Der Stand des Tagesendes ist das Ziel
COPY FILES INTO @cas_ada.plattform.landezone/web/
  FROM @WERKSTATT.GIT.KURSREPOSITORY/branches/main/daten/web/
  FILES = ('nachlieferung_1.jsonl.gz', 'nachlieferung_2.jsonl.gz', 'nachlieferung_3.jsonl.gz');
ALTER STAGE cas_ada.plattform.landezone REFRESH;

-- ---------------------------------------------------------------
-- 1  Raw Layer (Sprint 1)
USE ROLE team_a;  USE WAREHOUSE wh_team_a;
EXECUTE IMMEDIATE FROM '@WERKSTATT.GIT.KURSREPOSITORY/branches/main/Lösungen/tag08_datenplattform/sql/10_raw/team-a_shop_crm_loesung.sql';
USE ROLE team_b;  USE WAREHOUSE wh_team_b;
EXECUTE IMMEDIATE FROM '@WERKSTATT.GIT.KURSREPOSITORY/branches/main/Lösungen/tag08_datenplattform/sql/10_raw/team-b_web_pim_loesung.sql';
USE ROLE team_c;  USE WAREHOUSE wh_team_c;
EXECUTE IMMEDIATE FROM '@WERKSTATT.GIT.KURSREPOSITORY/branches/main/Lösungen/tag08_datenplattform/sql/10_raw/team-c_lager_loesung.sql';
USE ROLE team_d;  USE WAREHOUSE wh_team_d;
EXECUTE IMMEDIATE FROM '@WERKSTATT.GIT.KURSREPOSITORY/branches/main/Lösungen/tag08_datenplattform/sql/10_raw/team-d_retoure_loesung.sql';

-- ---------------------------------------------------------------
-- 2  Core Layer (Sprint 2a). Team D braucht raw_shop.bestellung von Team A,
--    Team C braucht mart.dim_datum aus Abschnitt 0.
USE ROLE team_a;  USE WAREHOUSE wh_team_a;
EXECUTE IMMEDIATE FROM '@WERKSTATT.GIT.KURSREPOSITORY/branches/main/Lösungen/tag08_datenplattform/sql/20_core/team-a_bestellung_kunde_loesung.sql';
USE ROLE team_b;  USE WAREHOUSE wh_team_b;
EXECUTE IMMEDIATE FROM '@WERKSTATT.GIT.KURSREPOSITORY/branches/main/Lösungen/tag08_datenplattform/sql/20_core/team-b_event_artikel_loesung.sql';
USE ROLE team_c;  USE WAREHOUSE wh_team_c;
EXECUTE IMMEDIATE FROM '@WERKSTATT.GIT.KURSREPOSITORY/branches/main/Lösungen/tag08_datenplattform/sql/20_core/team-c_bestand_loesung.sql';
USE ROLE team_d;  USE WAREHOUSE wh_team_d;
EXECUTE IMMEDIATE FROM '@WERKSTATT.GIT.KURSREPOSITORY/branches/main/Lösungen/tag08_datenplattform/sql/20_core/team-d_retoure_loesung.sql';

-- ---------------------------------------------------------------
-- 3  Dimensionen (Sprint 2b)
USE ROLE team_a;  USE WAREHOUSE wh_team_a;
EXECUTE IMMEDIATE FROM '@WERKSTATT.GIT.KURSREPOSITORY/branches/main/Lösungen/tag08_datenplattform/sql/30_mart/team-a_dim_kunde_loesung.sql';
USE ROLE team_b;  USE WAREHOUSE wh_team_b;
EXECUTE IMMEDIATE FROM '@WERKSTATT.GIT.KURSREPOSITORY/branches/main/Lösungen/tag08_datenplattform/sql/30_mart/team-b_dim_artikel_loesung.sql';
USE ROLE team_c;  USE WAREHOUSE wh_team_c;
EXECUTE IMMEDIATE FROM '@WERKSTATT.GIT.KURSREPOSITORY/branches/main/Lösungen/tag08_datenplattform/sql/30_mart/team-c_dim_lager_loesung.sql';
USE ROLE team_d;  USE WAREHOUSE wh_team_d;
EXECUTE IMMEDIATE FROM '@WERKSTATT.GIT.KURSREPOSITORY/branches/main/Lösungen/tag08_datenplattform/sql/30_mart/team-d_dim_grund_loesung.sql';

-- ---------------------------------------------------------------
-- 4  Fact Tables (Sprint 3). Team B legt dabei die Inferred Members an.
USE ROLE team_a;  USE WAREHOUSE wh_team_a;
EXECUTE IMMEDIATE FROM '@WERKSTATT.GIT.KURSREPOSITORY/branches/main/Lösungen/tag08_datenplattform/sql/30_mart/team-a_fakt_bestellung_loesung.sql';
USE ROLE team_b;  USE WAREHOUSE wh_team_b;
EXECUTE IMMEDIATE FROM '@WERKSTATT.GIT.KURSREPOSITORY/branches/main/Lösungen/tag08_datenplattform/sql/30_mart/team-b_fakt_ansicht_loesung.sql';
USE ROLE team_c;  USE WAREHOUSE wh_team_c;
EXECUTE IMMEDIATE FROM '@WERKSTATT.GIT.KURSREPOSITORY/branches/main/Lösungen/tag08_datenplattform/sql/30_mart/team-c_fakt_lagerbestand_loesung.sql';
USE ROLE team_d;  USE WAREHOUSE wh_team_d;
EXECUTE IMMEDIATE FROM '@WERKSTATT.GIT.KURSREPOSITORY/branches/main/Lösungen/tag08_datenplattform/sql/30_mart/team-d_fakt_retoure_loesung.sql';

-- ---------------------------------------------------------------
-- 5  Der Task von Team B lädt weiter alle fünf Minuten. Bis Tag 15 anhalten:
--    Jeder Lauf startet das Warehouse und kostet mindestens 60 Sekunden.
USE ROLE team_b;
ALTER TASK cas_ada.raw_web.t_laden SUSPEND;

-- ---------------------------------------------------------------
-- 6  Kontrollwerte nach der Wiederherstellung
USE ROLE ACCOUNTADMIN;
USE WAREHOUSE CAS_WH;
SELECT 'mart.dim_kunde' AS object_name, COUNT(*) AS row_count, 116684 AS expected FROM cas_ada.mart.dim_kunde
UNION ALL SELECT 'mart.dim_artikel',       COUNT(*), 49432   FROM cas_ada.mart.dim_artikel
UNION ALL SELECT 'mart.dim_lager',         COUNT(*), 11      FROM cas_ada.mart.dim_lager
UNION ALL SELECT 'mart.dim_grund',         COUNT(*), 7       FROM cas_ada.mart.dim_grund
UNION ALL SELECT 'mart.fakt_bestellung',   COUNT(*), 71633   FROM cas_ada.mart.fakt_bestellung
UNION ALL SELECT 'mart.fakt_ansicht',      COUNT(*), 184342  FROM cas_ada.mart.fakt_ansicht
UNION ALL SELECT 'mart.fakt_lagerbestand', COUNT(*), 1782501 FROM cas_ada.mart.fakt_lagerbestand
UNION ALL SELECT 'mart.fakt_retoure',      COUNT(*), 8357    FROM cas_ada.mart.fakt_retoure;
-- danach das Governance-Gate: sql/40_qualitaet/governance_gate.sql (keine Zeile)
