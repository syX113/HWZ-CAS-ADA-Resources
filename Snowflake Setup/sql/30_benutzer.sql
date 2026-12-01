--  30_benutzer.sql
--  Zwanzig nicht personalisierte Kursbenutzer mit gemeinsamem Passwort.
--
--  Die Benutzer heissen ${BENUTZER_PRAEFIX}01 bis ${BENUTZER_PRAEFIX}20 und
--  tragen alle dasselbe Passwort. Ueber alle Instanzen hinweg sind Name und
--  Passwort identisch, damit sich jede Teilnehmerin an jeder Instanz anmelden
--  kann, ohne dass Zugangsdaten verteilt werden muessen.
--
--  ACCOUNTADMIN ist verlangt und in einem Wegwerf-Trial vertretbar. In einer
--  produktiven Umgebung waere das nicht zulaessig.
--
--  Platzhalter:
--    ${BENUTZER_PRAEFIX}  Namensteil vor der laufenden Nummer
--    ${BENUTZER_PASSWORT} Gemeinsames Passwort
--    ${WAREHOUSE}         Standard-Warehouse der Benutzer

USE ROLE ACCOUNTADMIN;

--  Eine eigene Rolle haelt fest, dass es sich um Kursbenutzer handelt, und
--  traegt die Berechtigungen auf die acht Datenbanken. ACCOUNTADMIN kommt
--  zusaetzlich dazu.
CREATE ROLE IF NOT EXISTS KURS
  COMMENT = 'Kursbenutzer der Tage 5 bis 8';

GRANT USAGE ON WAREHOUSE ${WAREHOUSE} TO ROLE KURS;
GRANT OPERATE ON WAREHOUSE ${WAREHOUSE} TO ROLE KURS;

--  Lesen auf allen acht Quelldatenbanken, Schreiben fuer die eigenen Schichten.
GRANT USAGE ON DATABASE SHOP      TO ROLE KURS;
GRANT USAGE ON DATABASE CRM       TO ROLE KURS;
GRANT USAGE ON DATABASE PIM       TO ROLE KURS;
GRANT USAGE ON DATABASE LAGER     TO ROLE KURS;
GRANT USAGE ON DATABASE RETOURE   TO ROLE KURS;
GRANT USAGE ON DATABASE ALTSYSTEM TO ROLE KURS;
GRANT USAGE ON DATABASE WEB       TO ROLE KURS;
GRANT USAGE ON DATABASE REFERENZ  TO ROLE KURS;

GRANT USAGE ON ALL SCHEMAS IN DATABASE SHOP      TO ROLE KURS;
GRANT USAGE ON ALL SCHEMAS IN DATABASE CRM       TO ROLE KURS;
GRANT USAGE ON ALL SCHEMAS IN DATABASE PIM       TO ROLE KURS;
GRANT USAGE ON ALL SCHEMAS IN DATABASE LAGER     TO ROLE KURS;
GRANT USAGE ON ALL SCHEMAS IN DATABASE RETOURE   TO ROLE KURS;
GRANT USAGE ON ALL SCHEMAS IN DATABASE ALTSYSTEM TO ROLE KURS;
GRANT USAGE ON ALL SCHEMAS IN DATABASE WEB       TO ROLE KURS;
GRANT USAGE ON ALL SCHEMAS IN DATABASE REFERENZ  TO ROLE KURS;

GRANT SELECT ON ALL TABLES IN DATABASE SHOP      TO ROLE KURS;
GRANT SELECT ON ALL TABLES IN DATABASE CRM       TO ROLE KURS;
GRANT SELECT ON ALL TABLES IN DATABASE PIM       TO ROLE KURS;
GRANT SELECT ON ALL TABLES IN DATABASE LAGER     TO ROLE KURS;
GRANT SELECT ON ALL TABLES IN DATABASE RETOURE   TO ROLE KURS;
GRANT SELECT ON ALL TABLES IN DATABASE ALTSYSTEM TO ROLE KURS;
GRANT SELECT ON ALL TABLES IN DATABASE WEB       TO ROLE KURS;
GRANT SELECT ON ALL TABLES IN DATABASE REFERENZ  TO ROLE KURS;

--  Auch spaeter angelegte Objekte sollen lesbar sein.
GRANT SELECT ON FUTURE TABLES IN DATABASE SHOP      TO ROLE KURS;
GRANT SELECT ON FUTURE TABLES IN DATABASE CRM       TO ROLE KURS;
GRANT SELECT ON FUTURE TABLES IN DATABASE PIM       TO ROLE KURS;
GRANT SELECT ON FUTURE TABLES IN DATABASE LAGER     TO ROLE KURS;
GRANT SELECT ON FUTURE TABLES IN DATABASE RETOURE   TO ROLE KURS;
GRANT SELECT ON FUTURE TABLES IN DATABASE ALTSYSTEM TO ROLE KURS;
GRANT SELECT ON FUTURE TABLES IN DATABASE WEB       TO ROLE KURS;
GRANT SELECT ON FUTURE TABLES IN DATABASE REFERENZ  TO ROLE KURS;

--  Die Anmelderichtlinie aus 00_konto.sql gilt kontoweit und muss den Benutzern
--  nicht einzeln zugewiesen werden.

--  ---------------------------------------------------------------------------
--  Die zwanzig Benutzer
--  Ein Skriptblock statt zwanzig gleichlautender Anweisungen. Der Block ist
--  wiederholbar: Vorhandene Benutzer werden nicht angelegt, ihr Passwort und
--  ihre Zuordnungen werden aber neu gesetzt.
--  ---------------------------------------------------------------------------
EXECUTE IMMEDIATE $$
DECLARE
  nummer     INTEGER;
  benutzer   VARCHAR;
BEGIN
  FOR nummer IN 1 TO 20 DO
    benutzer := '${BENUTZER_PRAEFIX}' || LPAD(nummer::VARCHAR, 2, '0');

    EXECUTE IMMEDIATE
      'CREATE USER IF NOT EXISTS ' || benutzer ||
      ' COMMENT = ''Kursbenutzer, nicht personalisiert''';

    --  Passwort, Standardobjekte und Anmeldeverhalten immer neu setzen, damit
    --  ein zweiter Lauf einen abweichenden Zustand korrigiert.
    EXECUTE IMMEDIATE
      'ALTER USER ' || benutzer || ' SET' ||
      ' PASSWORD = ''${BENUTZER_PASSWORT}''' ||
      ' MUST_CHANGE_PASSWORD = FALSE' ||
      ' DEFAULT_ROLE = ACCOUNTADMIN' ||
      ' DEFAULT_SECONDARY_ROLES = (''ALL'')' ||
      ' DEFAULT_WAREHOUSE = ${WAREHOUSE}' ||
      ' DEFAULT_NAMESPACE = SHOP.RAW';

    EXECUTE IMMEDIATE 'GRANT ROLE KURS TO USER ' || benutzer;
    EXECUTE IMMEDIATE 'GRANT ROLE ACCOUNTADMIN TO USER ' || benutzer;
  END FOR;

  RETURN 'Zwanzig Kursbenutzer angelegt oder aktualisiert.';
END;
$$;
