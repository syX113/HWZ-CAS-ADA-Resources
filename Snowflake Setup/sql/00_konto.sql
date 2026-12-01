--  00_konto.sql
--  Kontoweite Einstellungen: Warehouse, Resource Monitor, Anmelderichtlinie.
--  Wird als ACCOUNTADMIN ausgefuehrt.
--
--  Platzhalter:
--    ${WAREHOUSE}        Name des Compute Warehouse
--    ${WH_GROESSE}       Groesse, etwa XSMALL
--    ${KREDIT_KONTINGENT} Monatliches Kreditkontingent des Resource Monitors

USE ROLE ACCOUNTADMIN;

--  1  Resource Monitor
--  Ein Trial-Konto verfuegt ueber 400 Dollar Guthaben. Zwanzig Benutzer mit
--  ACCOUNTADMIN koennen es ohne Begrenzung in wenigen Tagen aufbrauchen. Der
--  Monitor haelt das Warehouse an, bevor das geschieht.
CREATE RESOURCE MONITOR IF NOT EXISTS ${WAREHOUSE}_RM
  WITH CREDIT_QUOTA = ${KREDIT_KONTINGENT}
       FREQUENCY = MONTHLY
       START_TIMESTAMP = IMMEDIATELY
       TRIGGERS
         ON 75  PERCENT DO NOTIFY
         ON 90  PERCENT DO SUSPEND
         ON 100 PERCENT DO SUSPEND_IMMEDIATE;

--  2  Compute Warehouse
--  AUTO_SUSPEND auf 60 Sekunden: Ein vergessenes Warehouse ist die haeufigste
--  Ursache fuer verbrauchtes Guthaben. INITIALLY_SUSPENDED verhindert, dass
--  bereits das Anlegen Kredite kostet.
CREATE WAREHOUSE IF NOT EXISTS ${WAREHOUSE}
  WAREHOUSE_SIZE = ${WH_GROESSE}
  AUTO_SUSPEND = 60
  AUTO_RESUME = TRUE
  INITIALLY_SUSPENDED = TRUE
  STATEMENT_TIMEOUT_IN_SECONDS = 3600
  COMMENT = 'CAS Applied Data Analytics, gemeinsames Warehouse der Tage 5 bis 8';

ALTER WAREHOUSE ${WAREHOUSE} SET RESOURCE_MONITOR = ${WAREHOUSE}_RM;

--  3  Anmelderichtlinie
--  Snowflake fuehrt die Pflicht zur Mehrfaktor-Anmeldung fuer Passwort-Logins
--  schrittweise ein. Zwanzig Kursbenutzer mit gemeinsamem Passwort sind damit
--  nicht vereinbar. Die Richtlinie nimmt sie davon aus.
--
--  ACHTUNG: MFA_ENROLLMENT = OPTIONAL ist laut Snowflake-Dokumentation nur noch
--  aus Kompatibilitaetsgruenden vorhanden. Faellt die Option weg, muessen die
--  Kursbenutzer MFA einrichten oder auf Schluesselpaare umgestellt werden.
CREATE AUTHENTICATION POLICY IF NOT EXISTS CAS_KURS_ANMELDUNG
  AUTHENTICATION_METHODS = ('PASSWORD', 'KEYPAIR')
  MFA_ENROLLMENT = OPTIONAL
  COMMENT = 'Kursbenutzer melden sich mit gemeinsamem Passwort an';

--  Die Richtlinie gilt kontoweit. Damit sind auch der Administrationszugang und
--  die Verbindung der GitHub Action eingeschlossen, die sich mit Passwort
--  anmeldet.
ALTER ACCOUNT SET AUTHENTICATION POLICY CAS_KURS_ANMELDUNG;
