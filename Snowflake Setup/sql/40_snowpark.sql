--  40_snowpark.sql
--  Richtet Snowpark ein und weist nach, dass es benutzbar ist.
--
--  Snowpark braucht kontoseitig keine Aktivierung. Was es braucht, ist ein
--  laufendes Warehouse, eine Datenbank fuer eigene Objekte und die Bestaetigung,
--  dass serverseitiger Python-Code ausgefuehrt werden kann. Genau das prueft
--  dieses Skript.
--
--  MANUELLER SCHRITT: Fuer Pakete aus dem Anaconda-Kanal, etwa pandas oder
--  scikit-learn, muss ACCOUNTADMIN die Anaconda-Nutzungsbedingungen einmalig
--  im Snowsight bestaetigen unter Admin, Billing & Terms. Dieser Schritt laesst
--  sich nicht per SQL ausloesen. Ohne ihn schlaegt jede Funktion mit einer
--  PACKAGES-Angabe fehl; die Snowpark-DataFrame-Schnittstelle selbst und
--  Python ohne Zusatzpakete arbeiten auch ohne die Bestaetigung.
--
--  Platzhalter:
--    ${WAREHOUSE}   Name des Compute Warehouse

USE ROLE ACCOUNTADMIN;
USE WAREHOUSE ${WAREHOUSE};

--  Eine eigene Datenbank fuer alles, was die Teilnehmenden selbst bauen:
--  Prozeduren, Funktionen, Notebooks, Zwischenergebnisse.
CREATE DATABASE IF NOT EXISTS ARBEIT
  COMMENT = 'Arbeitsbereich der Teilnehmenden fuer eigene Objekte';
CREATE SCHEMA IF NOT EXISTS ARBEIT.SNOWPARK;
CREATE STAGE IF NOT EXISTS ARBEIT.SNOWPARK.PAKETE
  DIRECTORY = (ENABLE = TRUE)
  COMMENT = 'Ablage fuer eigene Python-Dateien und Abhaengigkeiten';

GRANT USAGE ON DATABASE ARBEIT TO ROLE KURS;
GRANT ALL ON SCHEMA ARBEIT.SNOWPARK TO ROLE KURS;
GRANT ALL ON STAGE ARBEIT.SNOWPARK.PAKETE TO ROLE KURS;

--  ---------------------------------------------------------------------------
--  Nachweis 1: Serverseitiges Python ohne Zusatzpakete
--  ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION ARBEIT.SNOWPARK.PYTHON_VERSION()
  RETURNS VARCHAR
  LANGUAGE PYTHON
  RUNTIME_VERSION = '3.11'
  HANDLER = 'lauf'
AS
$$
import sys

def lauf():
    return sys.version.split()[0]
$$;

--  ---------------------------------------------------------------------------
--  Nachweis 2: Snowpark-Sitzung in einer gespeicherten Prozedur
--  Die Prozedur liest ueber die DataFrame-Schnittstelle aus der Rohschicht und
--  gibt die Zeilenzahl zurueck. Laeuft sie durch, ist Snowpark benutzbar.
--  ---------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE ARBEIT.SNOWPARK.PROBE_BESTELLUNGEN()
  RETURNS VARCHAR
  LANGUAGE PYTHON
  RUNTIME_VERSION = '3.11'
  PACKAGES = ('snowflake-snowpark-python')
  HANDLER = 'lauf'
AS
$$
from snowflake.snowpark import Session
from snowflake.snowpark.functions import col

def lauf(sitzung: Session) -> str:
    bestellung = sitzung.table("SHOP.RAW.BESTELLUNG")
    gesamt = bestellung.count()
    storniert = bestellung.filter(col("STATUS") == "storniert").count()
    return f"{gesamt} Bestellungen, davon {storniert} storniert"
$$;

GRANT USAGE ON FUNCTION ARBEIT.SNOWPARK.PYTHON_VERSION() TO ROLE KURS;
GRANT USAGE ON PROCEDURE ARBEIT.SNOWPARK.PROBE_BESTELLUNGEN() TO ROLE KURS;

--  ---------------------------------------------------------------------------
--  Nachweis 3: Notebooks
--  Notebooks brauchen eine Datenbank, ein Schema und ein Warehouse. Alle drei
--  liegen vor. Angelegt werden sie im Snowsight, nicht per SQL.
--  ---------------------------------------------------------------------------
