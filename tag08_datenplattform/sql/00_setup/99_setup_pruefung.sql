-- =============================================================================
-- sql/00_setup/99_setup_pruefung.sql
-- Alle Teams, zu Beginn von Sprint 1, in der eigenen Rolle
--
-- Prüft Rolle, Warehouse, Landezone und dim_datum. Erwartet: vier Zeilen «ok».
-- Ausführen im Workspace oder aus dem Repository:
--   EXECUTE IMMEDIATE FROM @WERKSTATT.GIT.KURSREPOSITORY/branches/main/
--     tag08_datenplattform/sql/00_setup/99_setup_pruefung.sql;
-- =============================================================================

SELECT 'Rolle' AS check_name,
       IFF(CURRENT_ROLE() IN ('TEAM_A', 'TEAM_B', 'TEAM_C', 'TEAM_D'), 'ok', 'Rolle ' || CURRENT_ROLE() || ', erwartet TEAM_A bis TEAM_D') AS result
UNION ALL
SELECT 'Warehouse',
       IFF(CURRENT_WAREHOUSE() = 'WH_' || CURRENT_ROLE(), 'ok',
           'Warehouse ' || COALESCE(CURRENT_WAREHOUSE(), 'keines') || ', erwartet WH_' || CURRENT_ROLE())
UNION ALL
SELECT 'Landezone',
       IFF(COUNT(*) >= 827, 'ok', COUNT(*) || ' Dateien, erwartet mindestens 827')
FROM DIRECTORY(@cas_ada.plattform.landezone)
UNION ALL
SELECT 'dim_datum',
       IFF(COUNT(*) = 365, 'ok', COUNT(*) || ' Sätze, erwartet 365')
FROM cas_ada.mart.dim_datum;
