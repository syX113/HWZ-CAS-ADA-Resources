# Wie viele Kunden haben wir?

Aufgabe: [tag07_sql/uebung-1_wie-viele-kunden.sql](../../tag07_sql/uebung-1_wie-viele-kunden.sql)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Die Spalte `quelldatei` nennt den Abzug, aus dem eine Zeile stammt. Wenn eine Zeile genau einen Kunden in genau einem Abzug darstellt, wie viele Zeilen erwarten Sie dann im Vergleich zur Zahl der Paare aus Abzug und Kunde?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Vergleichen Sie in Schritt 2 `row_count` mit `snapshot_customer_count` und in Schritt 3 je Abzug `row_count` mit `customer_count`. Für die Zusatzaufgabe: Der Ausdruck `CASE WHEN name = UPPER(name) THEN 1 ELSE 0 END` liefert für Namen in Grossbuchstaben 1, sonst 0. Aufsteigend sortiert kommt so die normale Schreibweise zuerst.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [uebung-1_wie-viele-kunden_loesung.sql](uebung-1_wie-viele-kunden_loesung.sql)

### Ergebnis

| Zahl | Was sie zählt |
|---:|---|
| 262'878 | alle Zeilen der drei Abzüge, Dubletten eingeschlossen |
| 94'043 | die verschiedenen Kunden im Abzug vom 15.11.2025 |
| 94'082 | die Zeilen des Abzugs vom 15.11.2025, Dubletten eingeschlossen |

Antwort an die Leiterin Marketing: Am 15.11.2025 führt das CRM 94'043 Kunden.

### Begründung

CRM.RAW.KUNDE enthält drei Vollabzüge des CRM vom 15.3., 15.7. und 15.11.2025. Gemeint ist eine Zeile je Abzug und Kunde. Die Tabelle hat aber 262'878 Zeilen und nur 262'764 Paare aus Abzug und Kunde, weil in jedem Abzug einige Kunden doppelt vorkommen. Die beiden Zeilen eines solchen Kunden unterscheiden sich nur im Namen, der einmal in Grossbuchstaben steht.

| Abzug | Zeilen | Kunden | Dubletten |
|---|---:|---:|---:|
| 15.3.2025 | 81'232 | 81'195 | 37 |
| 15.7.2025 | 87'564 | 87'526 | 38 |
| 15.11.2025 | 94'082 | 94'043 | 39 |

`COUNT(DISTINCT kunde_id)` über die ganze Tabelle liefert zufällig ebenfalls 94'043, weil kein Kunde in einem späteren Abzug fehlt. Die Frage nennt aber einen Stichtag, also zählt man im Abzug vom 15.11.2025. Der Core Layer bestätigt die Zahl: `ARBEIT.CORE.KUNDE` hat 94'043 Zeilen.

### Für Schnelle

`ORDER BY CASE WHEN name = UPPER(name) THEN 1 ELSE 0 END, name` gibt der Zeile mit normaler Schreibweise die Nummer 1. Es bleiben 262'764 Zeilen, gleich viele wie Paare aus Abzug und Kunde. Genau so bereinigt auch der Core Layer (`vorbereitung-1_core-layer.sql`).

### Typische Denkfehler

- `COUNT(*)` ohne Blick auf den Grain: 262'878 zählt Kundenzeilen aus drei Abzügen, nicht Kunden.
- `SELECT DISTINCT *` als Reparatur: Die Dubletten unterscheiden sich im Namen, `DISTINCT` über alle Spalten entfernt sie deshalb nicht.
- Sortierung nur nach `name`: Im Zeichenvergleich stehen Grossbuchstaben vor Kleinbuchstaben, die Nummer 1 erhielte also die Zeile in Grossbuchstaben.

</details>
