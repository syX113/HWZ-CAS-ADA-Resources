# Sprint 4: Galaxy Schema

Sprint 4 dauert von 15.35 bis 16.05 Uhr, danach folgt die Zusatzaufgabe mit
Python bis 16.20 Uhr.

## Auftrag

Alle Teams beantworten gemeinsam die Frage der Leitung E-Commerce: Wie viel
Umsatz entsteht je Produktansicht, je Monat und Kategorie? Die Query verbindet
eine Fact Table aus Tagesdateien (`fakt_bestellung`) mit einer aus dem
Event Stream (`fakt_ansicht`). Das ist nur möglich, weil beide dieselben
Dimensionen verwenden; `dim_datum` und `dim_artikel` sind Conformed
Dimensions.

Im Galaxy Schema der Plattform teilen sich vier Fact Tables sechs
Dimensionen. Jede Linie steht für einen Surrogate Key in der Fact Table,
etwa `datum_sid`.

```mermaid
erDiagram
    dim_kanal ||--o{ fakt_bestellung : ""
    dim_kanal ||--o{ fakt_ansicht : ""
    dim_kunde ||--o{ fakt_bestellung : ""
    dim_kunde ||--o{ fakt_ansicht : ""
    dim_kunde ||--o{ fakt_retoure : ""
    dim_datum ||--o{ fakt_bestellung : ""
    dim_datum ||--o{ fakt_ansicht : ""
    dim_datum ||--o{ fakt_lagerbestand : ""
    dim_datum ||--o{ fakt_retoure : ""
    dim_artikel ||--o{ fakt_bestellung : ""
    dim_artikel ||--o{ fakt_ansicht : ""
    dim_artikel ||--o{ fakt_lagerbestand : ""
    dim_artikel ||--o{ fakt_retoure : ""
    dim_lager ||--o{ fakt_lagerbestand : ""
    dim_lager ||--o{ fakt_retoure : ""
    dim_grund ||--o{ fakt_retoure : ""
```

Datei: [sql/50_analyse/umsatz_je_ansicht.sql](sql/50_analyse/umsatz_je_ansicht.sql)

### Definition of Done

- Beide Fact Tables sind zuerst getrennt verdichtet und danach über die
  gemeinsamen Dimensionen verbunden.
- Der gemeinsame Ladeschnitt ist genannt.
- Die Invarianten stimmen.
- Der Kopfkommentar führt die fünf Governance-Angaben der Beiträge zusammen:
  strengste `classification`, späteste `freshness_slo`.

## Tipps aus der Praxis

- Zwei Fact Tables nie direkt miteinander verbinden. Jede zuerst auf die
  gemeinsame Ebene verdichten (Monat, Kategorie), dann die beiden Ergebnisse
  verbinden.
- `FULL OUTER JOIN` behält Kategorien, die nur in einer der beiden Fact Tables
  vorkommen. `COALESCE` holt die Keys aus der Seite, die einen Wert hat.
- Eine Invariante prüft, dass die Auswertung nichts verändert: Die Summe der
  Ergebnisspalte `revenue` muss gleich der Summe von `umsatz` in
  `fakt_bestellung` sein.

## Aufgabe 6.1: Umsatz je Ansicht

Im Team, 15 Minuten. Alle Teams arbeiten mit derselben Datei.

### Ausgangslage

Die Leitung E-Commerce erwartet die Antwort auf ihre Frage am Ende des Tages.
Das Gerüst enthält die beiden Teil-Queries und die Prüfung der Invarianten. Es
fehlen der Join der beiden Teile und der Kopfkommentar.

### Unterlagen

[sql/50_analyse/umsatz_je_ansicht.sql](sql/50_analyse/umsatz_je_ansicht.sql)

### Aufgabe

1. Füllen Sie die Lücken und führen Sie die Datei aus.
2. In welchem Monat und welcher Kategorie ist der Umsatz je Ansicht am
   höchsten?
3. Welche Zeilen haben Ansichten, aber keinen Umsatz, und woher kommen sie?

Das Ergebnis hat 336 Zeilen, und die Invarianten sind erfüllt. Beantworten Sie
Frage 2 und 3 mit je einem Satz.

## Aufgabe 6.2: Zwei Queries, zwei Summen

Im Team, 5 Minuten.

### Ausgangslage

Bevor die Zahlen an die Leitung gehen, liest ein Teammitglied die Query
gegen. Es hat selbst eine kürzere Fassung geschrieben, die zuerst verbindet
und danach verdichtet. Über alle Zeilen ergibt `SUM(o.umsatz)` in dieser
Fassung 3'486'918'837.45, in der Fassung aus 6.1 4'299'423.38.

### Unterlagen

```sql
WITH orders AS (
  SELECT d.monat, a.kategorie, f.umsatz
  FROM mart.fakt_bestellung f
  JOIN mart.dim_datum d   ON d.datum_sid = f.datum_sid
  JOIN mart.dim_artikel a ON a.artikel_sid = f.artikel_sid
), page_views AS (
  SELECT d.monat, a.kategorie, f.ansichten
  FROM mart.fakt_ansicht f
  JOIN mart.dim_datum d   ON d.datum_sid = f.datum_sid
  JOIN mart.dim_artikel a ON a.artikel_sid = f.artikel_sid
)
SELECT o.monat, o.kategorie,
       SUM(o.umsatz) / SUM(v.ansichten) AS revenue_per_view
FROM orders o
JOIN page_views v ON v.monat = o.monat AND v.kategorie = o.kategorie
GROUP BY o.monat, o.kategorie;
```

### Aufgabe

1. Woher kommt der Unterschied?
2. Warum fällt der Fehler im Quotienten weniger auf als in der Summe?
3. Welche Prüfung aus dem Gerüst hätte ihn gefunden?

Beantworten Sie jede Frage mit einem Satz.

## Aufgabe 6.3: Darf das Ergebnis weitergegeben werden?

Im Team, 10 Minuten.

### Ausgangslage

Die Leitung E-Commerce möchte das Ergebnis an eine externe Agentur für
Onlinewerbung schicken und fragt per Mail, ob das geht. Das Ergebnis enthält
keine Kundennummer. Die Plattform kennt eine Regel aus Tag 4: Eine Zelle,
hinter der weniger als fünf Kunden stehen, gilt als nicht ausreichend
verdichtet. Das Gerüst enthält eine Query, die solche Zellen auflistet.

### Aufgabe

1. Welche `classification` erhält das Ergebnis nach dem Maximumprinzip?
2. Gibt es Zellen unter fünf Kunden, und was tun Sie mit ihnen?
3. Unter welcher Bedingung dürfte die Einstufung sinken?

Ergänzen Sie den Kopfkommentar mit den fünf Angaben und beantworten Sie die
Mail der Leitung in wenigen Sätzen.

## Aufgabe 6.4: Zusatz, Auswertung mit Python

Im Team, 15 Minuten, als Zusatz bis 16.20 Uhr.

### Ausgangslage

Für die Präsentation braucht die Leitung ein Diagramm der fünf
umsatzstärksten Kategorien über das Jahr. Legen Sie dazu in Ihrem Workspace
ein Notebook an (Snowsight, *Projects, Workspaces*) und wählen Sie oben links
Rolle und Warehouse des Teams. Das Notebook läuft auf Container Runtime;
`matplotlib` ist dort vorinstalliert.

### Unterlagen

```python
from snowflake.snowpark.context import get_active_session
import matplotlib.pyplot as plt

session = get_active_session()
session.use_database("CAS_ADA")              # ein Notebook setzt keine Datenbank
query = """
-- Query aus 6.1 einsetzen, ohne ORDER BY und ohne Semikolon
"""
result = session.sql(query).to_pandas()      # Spaltennamen in Grossbuchstaben

top_categories = result.groupby("CATEGORY")["REVENUE"].sum().nlargest(5).index
chart_data = result[result["CATEGORY"].isin(top_categories)].pivot(
    index="MONTH_NO", columns="CATEGORY", values="...")    # Lücke: welche Spalte?
chart_data.plot(marker="o", figsize=(9, 4), title="Umsatz je Ansicht in CHF")
plt.show()
```

### Aufgabe

1. Ergänzen Sie die Lücke, sodass ein Liniendiagramm mit fünf Linien
   entsteht.
2. Warum rechnet die Query in SQL und nur das Diagramm in Python?

> [!TIP]
> Tipps und Lösung: [Lösungen/tag08_datenplattform/sprint-4_galaxy-schema.md](../Lösungen/tag08_datenplattform/sprint-4_galaxy-schema.md)
