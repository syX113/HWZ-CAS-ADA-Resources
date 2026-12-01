# Sprint 4: Galaxy Schema

15.35 bis 16.05 Uhr, danach die Zusatzaufgabe mit Python bis 16.20 Uhr.

## Auftrag

Alle Teams beantworten gemeinsam die Frage des Auftrags: Wie viel Umsatz
entsteht je Produktansicht, je Monat und Kategorie? Die Abfrage verbindet
eine Fact Table aus Tagesdateien (`fakt_bestellung`) mit einer aus dem
Ereignisstrom (`fakt_ansicht`). Möglich ist das nur, weil beide dieselben
Dimensionen verwenden: `dim_datum` und `dim_artikel` sind Conformed
Dimensions.

Datei: [sql/50_analyse/umsatz_je_ansicht.sql](sql/50_analyse/umsatz_je_ansicht.sql)

**Fertig, wenn** beide Fact Tables über die gemeinsamen Dimensionen verbunden
sind, getrennt aggregiert und danach verbunden, der gemeinsame Ladeschnitt
genannt ist, die Invarianten stimmen und der Kopfkommentar die fünf
Governance-Angaben der Beiträge zusammenführt: strengste `classification`,
späteste `freshness_slo`.

## Tipps aus der Praxis

- Zwei Fact Tables nie direkt miteinander verbinden. Jede zuerst auf die
  gemeinsame Ebene verdichten (Monat, Kategorie), dann die beiden Ergebnisse
  verbinden.
- `FULL OUTER JOIN` behält Kategorien, die nur in einer der beiden Fact Tables
  vorkommen. `COALESCE` holt die Schlüssel aus der Seite, die einen Wert hat.
- Eine Invariante prüft, dass die Auswertung nichts verändert: Die Summe der
  Ergebnisspalte `revenue` muss gleich der Summe von `umsatz` in
  `fakt_bestellung` sein.

---

## Aufgabe 6.1: Umsatz je Ansicht

**Situation.** Das Gerüst enthält die beiden Teilabfragen und die
Invariantenprüfung. Es fehlen die Verbindung der beiden Teile und der
Kopfkommentar.

**Frage.** Füllen Sie die Lücken und führen Sie die Datei aus. In welchem
Monat und welcher Kategorie ist der Umsatz je Ansicht am höchsten? Welche
Zeilen haben Ansichten, aber keinen Umsatz, und woher kommen sie?

**Erwartet.** Ergebnis mit 336 Zeilen, Invarianten erfüllt, zwei Sätze zu den
beiden Fragen.

## Aufgabe 6.2: Zwei Abfragen, zwei Summen

**Situation.** Ein Teammitglied verbindet zuerst und verdichtet danach:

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

Über alle Zeilen ergibt `SUM(o.umsatz)` in dieser Fassung 3'486'918'837.45,
in der Fassung aus 6.1 4'299'423.38.

**Frage.** Woher kommt der Unterschied? Warum fällt der Fehler im Quotienten
weniger auf als in der Summe? Welche Prüfung aus dem Gerüst hätte ihn
gefunden?

**Erwartet.** Eine Erklärung in drei Sätzen.

## Aufgabe 6.3: Darf das Ergebnis weitergegeben werden?

**Situation.** Die Leitung E-Commerce möchte das Ergebnis an eine externe
Agentur für Onlinewerbung schicken. Das Ergebnis enthält keine Kundennummer.
Die Plattform kennt eine Regel aus Tag 4: Eine Zelle, hinter der weniger als
fünf Kunden stehen, gilt als nicht ausreichend aggregiert. Das Gerüst enthält
eine Abfrage, die solche Zellen auflistet.

**Frage.** Welche `classification` erhält das Ergebnis nach dem
Maximumprinzip? Gibt es Zellen unter fünf Kunden, und was tun Sie mit ihnen?
Unter welcher Bedingung dürfte die Einstufung sinken?

**Erwartet.** Der Kopfkommentar mit den fünf Angaben und eine Entscheidung zu
den kleinen Zellen mit Begründung.

## Aufgabe 6.4: Zusatz, Auswertung mit Python

**Situation.** Für die Präsentation braucht die Leitung ein Diagramm der fünf
umsatzstärksten Kategorien über das Jahr. In einem Snowflake Notebook
(Snowsight, *Projects, Notebooks*, Python) steht das Ergebnis aus 6.1 bereit.

**Frage.** Ergänzen Sie die Lücke. Warum rechnet die Abfrage in SQL und nur
das Diagramm in Python?

```python
from snowflake.snowpark.context import get_active_session
import matplotlib.pyplot as plt

session = get_active_session()
query = """
-- Abfrage aus 6.1 einsetzen, ohne ORDER BY und ohne Semikolon
"""
result = session.sql(query).to_pandas()      # Spaltennamen in Grossbuchstaben

top_categories = result.groupby("CATEGORY")["REVENUE"].sum().nlargest(5).index
chart_data = result[result["CATEGORY"].isin(top_categories)].pivot(
    index="MONTH_NO", columns="CATEGORY", values="...")    # Lücke: welche Spalte?
chart_data.plot(marker="o", figsize=(9, 4), title="Umsatz je Ansicht in CHF")
plt.show()
```

Fehlt `matplotlib`, im Notebook unter *Packages* hinzufügen.

**Erwartet.** Ein Liniendiagramm mit fünf Linien und ein Satz zur Frage.
