# ADR-Entwürfe vergleichen

| Format | Richtzeit | Sozialform |
|---|---|---|
| Vergleich zweier Lösungen | 10 Minuten | in den Gruppen der Skizze |

## Ausgangslage

Für die Zone Silver muss das Format festgelegt werden. Zwei Teammitglieder haben
je einen Entwurf für den Architecture Decision Record (ADR) geschrieben. Die
Leiterin Datenplattform will einen davon übernehmen und fragt Ihre Gruppe nach
einer Empfehlung.

## Material

### Entwurf A

```text
ADR 012: Format der Zone Silver

Kontext       Wir brauchen ein modernes Format.
Optionen      Parquet mit Iceberg.
Entscheidung  Parquet mit Iceberg. Parquet ist splittbar, deshalb können
              wir die Ladeläufe auf 20 Rechner verteilen.
Konsequenzen  keine
```

### Entwurf B

```text
ADR 012: Format der Zone Silver

Kontext       Silver hält die bereinigten Daten aller Quellen. Grösste
              Tabelle: Lagerbestand mit 1'782'501 Zeilen. Auswertungen
              lesen meist wenige Spalten über lange Zeiträume.
              Kundendaten werden korrigiert, Löschbegehren nach DSG
              müssen umgesetzt werden. Team: zwei Personen.
Optionen      1  CSV mit gzip
              2  Parquet-Dateien
              3  Parquet mit Table Format (Delta Lake oder Iceberg)
              4  internes Table Format des Warehouse-Anbieters
Entscheidung  Option 1, CSV mit gzip, weil alle Werkzeuge CSV lesen.
Konsequenzen  Queries lesen nur die benötigten Spalten und überspringen
              Row Groups. Einzelne Zeilen lassen sich transaktional
              löschen.
```

## Aufgabe

1. Welcher Entwurf ist für eine Nachfolgerin in zwei Jahren nützlicher?
   Begründen Sie mit den vier Teilen eines ADR.
2. Entwurf B widerspricht sich selbst. Wo?
3. Prüfen Sie die Begründung in Entwurf A an den mentalen Modellen. Alle
   Lieferungen 2025 zusammen sind entpackt 358.9 MB gross.
4. Schreiben Sie Entscheidung und Konsequenzen für Entwurf B neu, in
   Stichworten.

## Ergebnis

Empfehlung mit Begründung, der Widerspruch in einem Satz, ein Satz zu Entwurf A,
neue Entscheidung und Konsequenzen.

> [!TIP]
> Tipps und Lösung: [Lösungen/tag03_computing_cloud/uebung-4_adr-entwuerfe-vergleichen.md](../Lösungen/tag03_computing_cloud/uebung-4_adr-entwuerfe-vergleichen.md)
