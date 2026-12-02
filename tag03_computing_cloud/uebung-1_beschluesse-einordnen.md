# Beschlüsse einordnen

Zu zweit, 10 Minuten, danach 5 Minuten im Plenum.

## Ausgangslage

Seit der Übernahme des britischen Händlers tagt jeden Monat ein
Projektausschuss. Sie sind neu im Datenteam. Die Leiterin Datenplattform gibt
Ihnen das Protokoll der letzten Sitzung und möchte wissen, welche Beschlüsse
Architekturentscheidungen sind und ob jeweils die richtige Stelle entschieden
hat. Den Beschluss zum Lagerbestand will sie zudem als Architecture Decision
Record (ADR) nachführen.

## Unterlagen

### Protokoll, Auszug

| Nr. | Beschluss | beschlossen von |
|---:|---|---|
| 1 | Der Lagerbestand wird nach Monat abgelegt, eine Datei je Monat. | Datenteam |
| 2 | Das Umsatz-Dashboard erhält die neuen Hausfarben. | Designteam |
| 3 | Kundendaten werden in allen Systemen nur in der Schweiz gespeichert. | Geschäftsleitung |
| 4 | Die CRM-Kundennummer wird in allen Systemen als Key für Kunden verwendet, auch im Shop und im Altsystem. | Projektleiterin Webshop |
| 5 | Gelieferte Dateien werden nie verändert. Korrekturen erfolgen in einer nachgelagerten Stufe der Datenplattform. | Leiterin Datenplattform |
| 6 | Stornierte Bestellungen zählen in allen Berichten nicht zum Umsatz. | ein Analyst im Controlling |

### ADR zu Beschluss 1

```text
ADR 008: Ablage des Lagerbestands

Kontext
  Tagesbestand je Artikel 2025: 1'782'501 Zeilen an 357 Tagen,
  4'993 Artikel, 10 Lager. Jeder Artikel liegt in genau einem Lager.
  Zeilen je Monat: 129'818 (Februar) bis 154'783.
  Anteil der Lager an den Zeilen: 6.2 % (L10) bis 13.4 % (L01).
  Häufige Fragen der Logistik:
    Bestand aller Lager an einem Stichtag
    Verlauf eines Artikels über das Jahr
    Bestand eines Lagers über das Jahr

Optionen
  (ergänzen)

Entscheidung
  Eine Datei je Monat.

Konsequenzen
  (ergänzen)
```

## Aufgabe

1. Welche Beschlüsse sind Architekturentscheidungen? Als Architekturentscheidung
   gilt, was die Struktur von Systemen und Daten oder eine Regel dafür festlegt
   und sich später nur mit hohem Aufwand rückgängig machen lässt.
2. Welche Reichweite haben diese Architekturentscheidungen: Enterprise, Domäne
   oder Solution?
3. Bei zwei Beschlüssen passt die Stelle, die entschieden hat, nicht zur
   Tragweite. Welche sind es, und wer hätte entscheiden müssen?
4. Ergänzen Sie im ADR zu Beschluss 1 die Optionen und die Konsequenzen in
   Stichworten.

> [!TIP]
> Tipps und Lösung: [Lösungen/tag03_computing_cloud/uebung-1_beschluesse-einordnen.md](../Lösungen/tag03_computing_cloud/uebung-1_beschluesse-einordnen.md)
