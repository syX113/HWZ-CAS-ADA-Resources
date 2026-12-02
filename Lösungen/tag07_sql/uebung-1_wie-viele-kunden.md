# Wie viele Kunden haben wir?

Aufgabe: [tag07_sql/uebung-1_wie-viele-kunden.sql](../../tag07_sql/uebung-1_wie-viele-kunden.sql)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Die Spalte `quelldatei` nennt den Abzug, aus dem eine Zeile stammt. Wenn eine Zeile genau einen Kunden in genau einem Abzug darstellt, wie viele Zeilen erwarten Sie dann, verglichen mit der Zahl der Paare aus Abzug und Kunde?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Vergleichen Sie in Schritt 2 `row_count` mit `snapshot_customer_count` und in Schritt 3 je Abzug `row_count` mit `customer_count`. Für den Zusatz: Eine Expression wie `CASE WHEN name = UPPER(name) THEN 1 ELSE 0 END` liefert für Namen in Grossbuchstaben 1, sonst 0. Aufsteigend sortiert kommt die normale Schreibweise zuerst.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [uebung-1_wie-viele-kunden_loesung.sql](uebung-1_wie-viele-kunden_loesung.sql)

### Grain

CRM.RAW.KUNDE enthält drei Vollabzüge des CRM (15.3., 15.7. und 15.11.2025). Gemeint ist eine Zeile je Abzug und Kunde. Tatsächlich sind es 262'878 Zeilen, aber nur 262'764 Paare aus Abzug und Kunde: In jedem Abzug stehen einige Kunden doppelt (37, 38 und 39 Zeilen, zusammen 114). Die beiden Zeilen eines Kunden unterscheiden sich nur im Namen, der einmal in Grossbuchstaben steht.

| Abzug | Zeilen | Kunden | Dubletten |
|---|---:|---:|---:|
| 15.3.2025 | 81'232 | 81'195 | 37 |
| 15.7.2025 | 87'564 | 87'526 | 38 |
| 15.11.2025 | 94'082 | 94'043 | 39 |

### Was jede Zahl zählt

- 262'878: alle Zeilen aller drei Abzüge. Jeder Kunde erscheint bis zu dreimal, 39 Kunden zusätzlich als Dublette.
- 94'082: die Zeilen des letzten Abzugs, Dubletten eingeschlossen.
- 94'043: die verschiedenen Kunden im Abzug vom 15.11.2025.

Antwort an die Leiterin Marketing: Am 15.11.2025 führt das CRM 94'043 Kunden.

Zufällig liefert `COUNT(DISTINCT kunde_id)` über die ganze Tabelle dieselbe Zahl, weil kein Kunde aus einem späteren Abzug verschwindet. Die Frage nennt aber einen Stichtag. Sauber ist die Zählung im Abzug vom 15.11.2025; eine Gegenprobe liefert `ARBEIT.CORE.KUNDE`, ebenfalls 94'043.

### Zusatz

`ORDER BY CASE WHEN name = UPPER(name) THEN 1 ELSE 0 END, name` gibt der Zeile mit normaler Schreibweise die Nummer 1. Ergebnis: 262'764 Zeilen, gleich viele wie Paare aus Abzug und Kunde. So bereinigt auch der Core Layer (`vorbereitung-1_core-layer.sql`).

### Typische Denkfehler

- `COUNT(*)` ohne Blick auf den Grain: 262'878 zählt Kundenabzüge, nicht Kunden.
- `DISTINCT` als Reparatur über alle Spalten: Die Dubletten unterscheiden sich im Namen, `SELECT DISTINCT *` entfernt sie nicht.
- Eine Sortierung nur nach `name`: Im Zeichenvergleich stehen Grossbuchstaben vor Kleinbuchstaben, die Nummer 1 erhielte also die Zeile in Grossbuchstaben.

</details>
