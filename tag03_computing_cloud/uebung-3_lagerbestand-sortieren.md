# Lagerbestand sortieren

Zuerst allein, dann zu zweit, 15 Minuten.

## Ausgangslage

Das Datenteam hat den Lagerbestand 2025 aus den zwölf Monatsdateien in eine
Parquet-Datei umgeschrieben, mit einer Row Group je Monat, nach Datum und
Artikel sortiert. Zwei Stellen werden die Datei jeden Morgen abfragen:

- Die Logistik zeigt in ihrem Lagercockpit den Bestand je Lager an einem
  Stichtag, zum Beispiel am 31.12.2025 (Q1).
- Der Einkauf will für einige hundert Artikel den Tagesbestand über das ganze
  Jahr sehen, zum Beispiel für den Artikel A00005 (Q2).

Bevor die beiden Abfragen in Betrieb gehen, will das Datenteam wissen, ob die
Sortierung zu beiden passt.

## Unterlagen

### Footer der Datei `bestand_2025.parquet`

Die Datei hat 1'782'501 Zeilen und die Spalten `datum`, `artikel_id`, `lager_id`
und `bestand`. Der Footer hält für jede Row Group (RG) den kleinsten und den
grössten Wert fest:

| RG | Zeilen | `datum` | `artikel_id` | `lager_id` |
|---:|---:|---|---|---|
| 1 | 154'783 | 1.1. bis 31.1. | A00005 bis A29120 | L01 bis L10 |
| 2 | 129'818 | 1.2. bis 28.2. | A00005 bis A29120 | L01 bis L10 |
| 3 | 149'790 | 1.3. bis 31.3. | A00005 bis A29120 | L01 bis L10 |
| 4 | 144'797 | 1.4. bis 30.4. | A00005 bis A29120 | L01 bis L10 |
| 5 | 154'783 | 1.5. bis 31.5. | A00005 bis A29120 | L01 bis L10 |
| 6 | 149'790 | 1.6. bis 30.6. | A00005 bis A29120 | L01 bis L10 |
| 7 | 149'790 | 1.7. bis 31.7. | A00005 bis A29120 | L01 bis L10 |
| 8 | 154'783 | 1.8. bis 31.8. | A00005 bis A29120 | L01 bis L10 |
| 9 | 144'797 | 1.9. bis 30.9. | A00005 bis A29120 | L01 bis L10 |
| 10 | 154'783 | 1.10. bis 31.10. | A00005 bis A29120 | L01 bis L10 |
| 11 | 144'797 | 1.11. bis 30.11. | A00005 bis A29120 | L01 bis L10 |
| 12 | 149'790 | 1.12. bis 31.12. | A00005 bis A29120 | L01 bis L10 |

Grösse der Spalten über alle Row Groups, 1 KB = 1'000 Byte:

| Spalte | Grösse KB |
|---|---:|
| `datum` | 8.6 |
| `artikel_id` | 3'172.8 |
| `lager_id` | 900.5 |
| `bestand` | 1'192.5 |

### Drei Vorschläge aus dem Datenteam

- (A) Die Datei nach Artikel und Datum sortieren statt nach Datum und Artikel.
- (B) Eine zweite Kopie anlegen, nach Artikel und Datum sortiert, und Q2 auf
  diese Kopie lenken. Die bisherige Datei bleibt für Q1.
- (C) Den Lagerbestand nach Artikel partitionieren, also eine Datei je Artikel
  anlegen.

## Aufgabe

1. Welche Row Groups und welche Spalten muss das Werkzeug für Q1 lesen, welche
   für Q2? Begründen Sie mit den Statistiken im Footer.
2. Welchen Vorschlag empfehlen Sie, damit beide Abfragen wenig lesen? Nennen
   Sie, was er kostet, und warum Sie die beiden anderen nicht wählen.
3. Warum ist die Spalte `datum` so viel kleiner als `artikel_id`, obwohl beide
   gleich viele Werte enthalten? Was würde sich daran mit Vorschlag A ändern?

> [!TIP]
> Tipps und Lösung: [Lösungen/tag03_computing_cloud/uebung-3_lagerbestand-sortieren.md](../Lösungen/tag03_computing_cloud/uebung-3_lagerbestand-sortieren.md)
