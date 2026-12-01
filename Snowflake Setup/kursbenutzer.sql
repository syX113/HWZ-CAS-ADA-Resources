-- =============================================================================
-- CAS Applied Data Analytics · Kursbenutzer für Tag 8
-- =============================================================================
-- Nur auf der gemeinsamen Kursinstanz für Tag 8, nach setup.sql.
-- An Tag 8 arbeiten alle Teams auf derselben Snowflake-Instanz. Jede Person
-- meldet sich dort mit einem eigenen Benutzer KURS01 bis KURS20 an.
--
-- Vorgehen:
--   1  In Zeile 27 das Startpasswort eintragen. Die geänderte Datei nicht
--      speichern und nicht ins Repository übernehmen.
--   2  «Run All».
--   3  Jeder Person ihren Benutzernamen und das Startpasswort geben. Beim
--      ersten Anmelden setzt sie ein eigenes Passwort; je nach Kontoeinstellung
--      verlangt Snowflake zusätzlich eine Mehrfaktor-Anmeldung (App auf dem
--      Telefon). Deshalb hat jede Person ihren eigenen Benutzer.
--
-- Ein zweiter Lauf legt nur fehlende Benutzer an und lässt bestehende
-- Passwörter unverändert. Die Kursbenutzer erhalten ACCOUNTADMIN: In einem
-- Trial-Konto, das nach dem Kurs gelöscht wird, ist das vertretbar, in einem
-- produktiven Konto nicht.
-- =============================================================================

USE ROLE ACCOUNTADMIN;

EXECUTE IMMEDIATE $$
DECLARE
  start_password VARCHAR DEFAULT 'HIER_STARTPASSWORT_EINTRAGEN';
  user_name VARCHAR;
BEGIN
  -- Schutz vor einem Lauf mit dem Platzhalter
  IF (start_password = 'HIER_STARTPASSWORT_EINTRAGEN' OR LENGTH(start_password) < 14) THEN
    RETURN 'Abgebrochen: zuerst das Startpasswort eintragen (mindestens 14 Zeichen).';
  END IF;
  FOR i IN 1 TO 20 DO
    user_name := 'KURS' || LPAD(i::VARCHAR, 2, '0');
    EXECUTE IMMEDIATE 'CREATE USER IF NOT EXISTS ' || user_name ||
      ' PASSWORD = ''' || start_password || '''' ||
      ' MUST_CHANGE_PASSWORD = TRUE' ||
      ' DEFAULT_ROLE = ACCOUNTADMIN' ||
      ' DEFAULT_SECONDARY_ROLES = (''ALL'')' ||
      ' DEFAULT_WAREHOUSE = CAS_WH' ||
      ' COMMENT = ''Kursbenutzer Tag 8''';
    EXECUTE IMMEDIATE 'GRANT ROLE ACCOUNTADMIN TO USER ' || user_name;
  END FOR;
  RETURN 'Kursbenutzer KURS01 bis KURS20 bereit.';
END;
$$;

-- Kontrolle: 20 Zeilen
SHOW USERS LIKE 'KURS%';

-- Passwort vergessen? Einzeln zurücksetzen, zum Beispiel:
-- ALTER USER KURS07 SET PASSWORD = '...' MUST_CHANGE_PASSWORD = TRUE;
