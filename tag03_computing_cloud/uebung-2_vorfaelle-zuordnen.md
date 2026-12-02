# Vorfälle zuordnen

Einzelarbeit, 10 Minuten, danach 5 Minuten im Plenum.

## Ausgangslage

Die Datenplattform des Onlinehändlers läuft seit einem Jahr in der Cloud. Die
interne Revision geht das Vorfallprotokoll 2025 durch. Sie will für jeden
Vorfall wissen, wer verantwortlich war und welche Festlegung der Landing Zone
ihn verhindert oder den Schaden begrenzt hätte.

## Unterlagen

### Vorfallprotokoll 2025, Auszug

| Nr. | Vorfall |
|---|---|
| A | Eine Entwicklerin kopiert den CRM-Abzug vom 15.11.2025 (94'082 Zeilen mit Name, E-Mail und Ort) zum Testen in einen Storage Account in einer US-Region. |
| B | In der Datenbank-Engine des Warehouse Service wird eine Sicherheitslücke bekannt. Der Anbieter betreibt den Warehouse Service als Managed Service. |
| C | Dieselbe Lücke betrifft die Datenbank des Altsystems. Das Team betreibt sie selbst auf einer virtuellen Maschine. |
| D | Eine US-Behörde verlangt vom Cloud-Anbieter die Herausgabe von Kundendaten, die in der Region Schweiz gespeichert sind. |
| E | Der Ladelauf schreibt den Lagerbestand Dezember unter dem Namen der Novemberdatei. Die 144'797 Zeilen des Novembers sind überschrieben. |
| F | Die Cloud-Rechnung für Oktober liegt beim Dreifachen des Budgets. Niemand kann sagen, welches Team die Kosten verursacht hat. |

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

Füllen Sie das Raster für die sechs Vorfälle aus.

1. Wer war verantwortlich: der Anbieter, der Kunde oder beide gemeinsam
   (geteilt)?
2. In welchem Layer des Shared Responsibility Model liegt der Vorfall?
3. Welche Festlegung der Landing Zone hätte den Vorfall verhindert oder den
   Schaden begrenzt? Nennen Sie etwas Konkretes, etwa eine Policy, eine Rolle
   oder einen Tag.

> [!TIP]
> Tipps und Lösung: [Lösungen/tag03_computing_cloud/uebung-2_vorfaelle-zuordnen.md](../Lösungen/tag03_computing_cloud/uebung-2_vorfaelle-zuordnen.md)
