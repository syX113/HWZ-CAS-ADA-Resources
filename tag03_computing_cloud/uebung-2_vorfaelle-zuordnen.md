# Vorfälle zuordnen

| Format | Richtzeit | Sozialform |
|---|---|---|
| Zuordnung im Raster | 15 Minuten (10 einzeln, 5 Abgleich im Plenum) | einzeln, Abgleich im Plenum |

## Ausgangslage

Die Datenplattform des Onlinehändlers läuft seit einem Jahr in der Cloud. Die
interne Revision geht das Vorfallprotokoll durch. Sie will wissen, wer jeweils
verantwortlich war und welche Festlegung der Landing Zone den Vorfall verhindert
oder den Schaden begrenzt hätte.

## Material

### Vorfallprotokoll 2025, Auszug

| Nr. | Vorfall |
|---|---|
| A | In der Datenbank-Engine des Warehouse Service wird eine Sicherheitslücke bekannt. Der Anbieter betreibt den Warehouse Service als Managed Service. |
| B | Dieselbe Lücke betrifft die Datenbank des Altsystems. Das Team betreibt sie selbst auf einer virtuellen Maschine. |
| C | Eine Entwicklerin kopiert den CRM-Abzug vom 15.11.2025 (94'082 Zeilen mit Name, E-Mail und Ort) zum Testen in einen Storage Account in einer US-Region. |
| D | Der Ladelauf schreibt den Lagerbestand Dezember unter dem Namen der Novemberdatei. Die 144'797 Zeilen des Novembers sind überschrieben. |
| E | Die Cloud-Rechnung für Oktober liegt beim Dreifachen des Budgets. Niemand kann sagen, welches Team die Kosten verursacht hat. |
| F | Eine US-Behörde verlangt vom Cloud-Anbieter die Herausgabe von Kundendaten, die in der Region Schweiz gespeichert sind. |

### Layers des Shared Responsibility Model

Von unten nach oben: Rechenzentrum & physisches Netz, Virtualisierung & Server,
Betriebssystem, Runtime, Anwendung, Konfiguration, Daten & Zugriffsrechte.

### Raster

| Nr. | verantwortlich | Layer | Festlegung der Landing Zone |
|---|---|---|---|
| A | | | |
| B | | | |
| C | | | |
| D | | | |
| E | | | |
| F | | | |

## Aufgabe

Füllen Sie das Raster aus.

1. Entscheiden Sie je Vorfall, wer verantwortlich war: Anbieter, Kunde oder
   geteilt.
2. Benennen Sie den Layer des Shared Responsibility Model, in dem der Vorfall
   liegt.
3. Nennen Sie je Vorfall eine Festlegung der Landing Zone, die ihn verhindert
   oder den Schaden begrenzt hätte.

## Ergebnis

Ausgefülltes Raster mit einer konkreten Festlegung je Vorfall, etwa einer
Policy, einer Rolle oder einem Tag.

> [!TIP]
> Tipps und Lösung: [Lösungen/tag03_computing_cloud/uebung-2_vorfaelle-zuordnen.md](../Lösungen/tag03_computing_cloud/uebung-2_vorfaelle-zuordnen.md)
