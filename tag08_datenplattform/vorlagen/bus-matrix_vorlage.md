# Vorlage: Bus Matrix

Je Zeile ein Geschäftsprozess, je Spalte eine Dimension. Ein `x` heisst: Die
Fact Table des Prozesses verwendet diese Dimension. Der Grain steht als Satz
da («eine Zeile je ...»), nicht als Liste von Spalten.

| Prozess (Team) | Fact Table | Grain | Kennzahlen und Art | `dim_datum` | `dim_artikel` | `dim_kunde` | `dim_kanal` | `dim_lager` | `dim_grund` | Summe |
|---|---|---|---|---|---|---|---|---|---|---:|
| Bestellung (A) | `fakt_bestellung` | | | | | | | | | |
| Produktansicht (B) | `fakt_ansicht` | | | | | | | | | |
| Lagerbestand (C) | `fakt_lagerbestand` | | | | | | | | | |
| Retoure (D) | `fakt_retoure` | | | | | | | | | |
| **Summe** | | | | | | | | | | |
| **erstellt von** | | | | Plattform | B | A | Plattform | C | D | |

## Lesart

- **Spaltensumme:** Wie viele Prozesse verwenden die Dimension? Je höher die
  Zahl, desto früher und genauer muss die Dimension abgestimmt sein.
- **Zeilensumme ohne die eigene Dimension:** Wie viele fremde Zusagen
  setzt ein Prozess voraus? Das Team mit der höchsten Zahl hängt am stärksten
  von den anderen ab und plant Pufferzeit ein.

## Prüffragen

- Verwendet jede Fact Table `dim_datum`?
- Hat jede Dimension, die mehr als ein Prozess verwendet, einen Data Contract?
- Lässt sich die Leitfrage des Auftrags beantworten: Welche Dimensionen
  verbinden `fakt_bestellung` und `fakt_ansicht`?
- Welche Kennzahl ist nicht über alle Dimensionen summierbar?

## Auswertung in zwei Sätzen

1. Die meiste Abstimmung verlangt ...
2. Am stärksten von anderen abhängig ist ...
