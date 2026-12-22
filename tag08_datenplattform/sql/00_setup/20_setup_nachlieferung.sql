-- Nachlieferungen des Event Streams ablegen
-- Plattform-Team am Kurstag, Rolle ACCOUNTADMIN
--
-- Legt eine Nachlieferung des Event Streams in die Landing Zone. Jeweils den
-- Block der fälligen Uhrzeit ausführen, danach REFRESH und Kontrolle. Die Blöcke
-- für 12.30 und 14.30 Uhr sind auskommentiert, damit «Run All» sie nicht vorzieht.
--   10.30 Uhr  Nachlieferung 1, 3'980 Zeilen
--   12.30 Uhr  Nachlieferung 2, 3'870 Zeilen
--   14.30 Uhr  Nachlieferung 3, 3'700 Zeilen
-- Der Task von Team B lädt die Datei innert fünf Minuten nach raw_web.event.

USE ROLE ACCOUNTADMIN;
USE WAREHOUSE CAS_WH;

-- ---------------------------------------------------------------
-- 10.30 Uhr
COPY FILES INTO @cas_ada.plattform.landezone/web/
  FROM @WERKSTATT.GIT.KURSREPOSITORY/branches/main/daten/web/
  FILES = ('nachlieferung_1.jsonl.gz');

-- ---------------------------------------------------------------
-- 12.30 Uhr
-- COPY FILES INTO @cas_ada.plattform.landezone/web/
--   FROM @WERKSTATT.GIT.KURSREPOSITORY/branches/main/daten/web/
--   FILES = ('nachlieferung_2.jsonl.gz');

-- ---------------------------------------------------------------
-- 14.30 Uhr
-- COPY FILES INTO @cas_ada.plattform.landezone/web/
--   FROM @WERKSTATT.GIT.KURSREPOSITORY/branches/main/daten/web/
--   FILES = ('nachlieferung_3.jsonl.gz');

ALTER STAGE cas_ada.plattform.landezone REFRESH;

-- ---------------------------------------------------------------
-- Kontrolle: welche Lieferungen liegen in der Landing Zone?
SELECT relative_path, size, last_modified
FROM DIRECTORY(@cas_ada.plattform.landezone)
WHERE relative_path LIKE 'web/nachlieferung%'
ORDER BY relative_path;
