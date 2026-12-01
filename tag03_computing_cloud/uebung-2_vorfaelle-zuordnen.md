# Vorfälle zuordnen

Zuordnung im Raster · 15 Minuten (10 einzeln, 5 Abgleich im Plenum)

## Situation

Die Datenplattform des Onlinehändlers läuft seit einem Jahr in der Cloud.
Die interne Revision geht das Vorfallprotokoll durch. Sie will wissen, wer
jeweils verantwortlich war und welche Festlegung der Landing Zone den Vorfall
verhindert oder den Schaden begrenzt hätte.

## Vorfallprotokoll 2025 (Auszug)

| Nr. | Vorfall |
|---|---|
| A | In der Datenbank-Engine des verwalteten Warehouse-Dienstes (Managed Service) wird eine Sicherheitslücke bekannt. |
| B | Dieselbe Lücke betrifft die Datenbank des Altsystems. Das Team betreibt sie selbst auf einer virtuellen Maschine. |
| C | Eine Entwicklerin kopiert den CRM-Abzug vom 15.11.2025 (94'082 Zeilen mit Name, E-Mail und Ort) zum Testen in einen Speicher in einer US-Region. |
| D | Der Ladelauf schreibt den Lagerbestand Dezember unter dem Namen der Novemberdatei. Die 144'797 Zeilen des Novembers sind überschrieben. |
| E | Die Cloud-Rechnung für Oktober liegt beim Dreifachen des Budgets. Niemand kann sagen, welches Team die Kosten verursacht hat. |
| F | Eine US-Behörde verlangt vom Cloud-Anbieter die Herausgabe von Kundendaten, die in der Region Schweiz gespeichert sind. |

## Ihre Aufgabe

Füllen Sie das Raster aus. Schichten des Shared Responsibility Model:
Rechenzentrum & physisches Netz, Virtualisierung & Server, Betriebssystem,
Runtime, Anwendung, Konfiguration, Daten & Zugriffsrechte.

| Nr. | verantwortlich: Anbieter, Kunde oder geteilt | Schicht | Festlegung der Landing Zone, die verhindert oder begrenzt |
|---|---|---|---|
| A | | | |
| B | | | |
| C | | | |
| D | | | |
| E | | | |
| F | | | |

## Ergebnis

Ausgefülltes Raster mit einer konkreten Festlegung je Vorfall, etwa einer
Policy, einer Rolle oder einem Tag.
