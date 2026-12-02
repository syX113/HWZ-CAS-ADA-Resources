# Beschlüsse einordnen

| Format | Richtzeit | Sozialform |
|---|---|---|
| Zuordnung, ADR ergänzen | 15 Minuten (10 zu zweit, 5 Auswertung) | zu zweit |

## Ausgangslage

Nach der Übernahme des britischen Händlers tagt monatlich ein Projektausschuss.
Die neue Leiterin Datenplattform liest das Protokoll der letzten Sitzung. Sie
will wissen, welche Beschlüsse Architekturentscheidungen sind und ob die
richtigen Personen entschieden haben. Einen Beschluss will sie als Architecture
Decision Record (ADR) festhalten.

## Material

### Protokoll, Auszug

| Nr. | Beschluss | beschlossen von |
|---:|---|---|
| 1 | Die CRM-Kundennummer wird in allen Systemen als Key für Kunden verwendet, auch im Shop und im Altsystem. | Projektleiterin Datenplattform |
| 2 | Die Datenplattform wird in einer Cloud-Region in der Schweiz betrieben. | Geschäftsleitung |
| 3 | Gelieferte Dateien werden nie verändert. Korrekturen erfolgen in einer nachgelagerten Stufe. | Leiter Datenteam |
| 4 | Der Lagerbestand wird nach Monat abgelegt, eine Datei je Monat. | Datenteam |
| 5 | Das Umsatz-Dashboard erhält die neuen Hausfarben. | Designteam |
| 6 | Stornierte Bestellungen zählen in allen Berichten nicht zum Umsatz. | ein Analyst im Controlling |

### ADR zu Beschluss 4

```text
ADR 008: Ablage des Lagerbestands

Kontext
  Tagesbestand je Artikel 2025: 1'782'501 Zeilen, 4'993 Artikel, 10 Lager.
  Jeder Artikel liegt in genau einem Lager.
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

1. Entscheiden Sie je Beschluss, ob eine Architekturentscheidung vorliegt.
   Kriterium: Was kostet es, den Beschluss in zwei Jahren rückgängig zu machen?
2. Bestimmen Sie für die Architekturentscheidungen die Reichweite: Enterprise,
   Domäne oder Solution.
3. Bei zwei Beschlüssen passt die Person, die entschieden hat, nicht zur
   Tragweite. Welche sind es, und wer hätte entscheiden müssen?
4. Ergänzen Sie im ADR zu Beschluss 4 die Abschnitte Optionen und Konsequenzen
   in Stichworten.

## Ergebnis

Tabelle mit sechs Zeilen: Architekturentscheidung ja oder nein, Reichweite,
Begründung. Dazu zwei Beschlüsse mit der passenden Stelle und der ergänzte ADR.

> [!TIP]
> Tipps und Lösung: [Lösungen/tag03_computing_cloud/uebung-1_beschluesse-einordnen.md](../Lösungen/tag03_computing_cloud/uebung-1_beschluesse-einordnen.md)
