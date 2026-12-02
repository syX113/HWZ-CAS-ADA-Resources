# Vorlage: Bus Matrix

Je Zeile steht ein Geschäftsprozess, je Spalte eine Dimension. Ein `x` heisst,
dass die Fact Table des Prozesses diese Dimension verwendet. Den Grain
schreiben Sie als Satz («eine Zeile je ...»), nicht als Liste von Spalten.

| Prozess (Team) | Fact Table | Grain | Kennzahlen und Art | `dim_datum` | `dim_artikel` | `dim_kunde` | `dim_kanal` | `dim_lager` | `dim_grund` | Summe |
|---|---|---|---|---|---|---|---|---|---|---:|
| Bestellung (A) | `fakt_bestellung` | | | | | | | | | |
| Produktansicht (B) | `fakt_ansicht` | | | | | | | | | |
| Lagerbestand (C) | `fakt_lagerbestand` | | | | | | | | | |
| Retoure (D) | `fakt_retoure` | | | | | | | | | |
| **Summe** | | | | | | | | | | |
| **erstellt von** | | | | Plattform | B | A | Plattform | C | D | |

## Lesart

- Die **Spaltensumme** zeigt, wie viele Prozesse eine Dimension verwenden. Je
  höher die Zahl, desto früher und genauer muss die Dimension abgestimmt sein.
- Die **Zeilensumme ohne die eigene Dimension** zeigt, wie viele fremde
  Zusagen ein Prozess voraussetzt. Das Team mit der höchsten Zahl hängt am
  stärksten von den anderen ab und plant Pufferzeit ein.

## Prüffragen

- Verwendet jede Fact Table `dim_datum`?
- Hat jede Dimension, die mehr als ein Prozess verwendet, einen Data Contract?
- Welche Dimensionen verbinden `fakt_bestellung` und `fakt_ansicht`? Über
  diese Dimensionen lassen sich Umsatz und Ansichten vergleichen.
- Welche Kennzahl ist nicht über alle Dimensionen summierbar?

## Auswertung

1. Die meiste Abstimmung verlangt ...
2. Am stärksten von anderen abhängig ist ...
3. Die Dimensionen werden in dieser Reihenfolge abgestimmt: ...
