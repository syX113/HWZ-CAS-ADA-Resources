# Wie viele Kunden haben wir?

Aufgabe: [tag07_sql/uebung-1_wie-viele-kunden.sql](../../tag07_sql/uebung-1_wie-viele-kunden.sql)

<details>
<summary><strong>Tipp 1</strong></summary>

Die Spalte `quelldatei` nennt den Abzug, aus dem eine Zeile stammt. Wenn jede Zeile genau einen Kunden in genau einem Abzug darstellt, wie viele Zeilen erwarten Sie dann im Vergleich zur Zahl der Paare aus Abzug und Kunde?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Vergleichen Sie in Schritt 2 `row_count` mit `snapshot_customer_count` und in Schritt 3 je Abzug `row_count` mit `customer_count`. Für die Zusatzaufgabe: `CASE WHEN name = UPPER(name) THEN 1 ELSE 0 END` liefert für Namen in Grossbuchstaben 1, sonst 0. Aufsteigend sortiert kommt so die normale Schreibweise zuerst.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [uebung-1_wie-viele-kunden_loesung.sql](uebung-1_wie-viele-kunden_loesung.sql)

Am 15.11.2025 führt das CRM 94'043 Kunden. Diese Zahl geht an die Leiterin Marketing.

### Grain (Schritte 1 und 2)

CRM.RAW.KUNDE enthält drei Vollabzüge des CRM, vom 15.3., 15.7. und 15.11.2025. Gemeint ist eine Zeile je Abzug und Kunde. Dann müsste `row_count` gleich `snapshot_customer_count` sein. Die Tabelle hat aber 262'878 Zeilen für 262'764 Paare aus Abzug und Kunde, also 114 zu viel.

### Dubletten (Schritte 3 und 4)

In jedem Abzug kommen einige Kunden doppelt vor:

| Abzug | Zeilen | Kunden | Dubletten |
|---|---:|---:|---:|
| 15.3.2025 | 81'232 | 81'195 | 37 |
| 15.7.2025 | 87'564 | 87'526 | 38 |
| 15.11.2025 | 94'082 | 94'043 | 39 |

Die beiden Zeilen eines solchen Kunden unterscheiden sich nur im Namen, einmal steht er in Grossbuchstaben. Ein `SELECT DISTINCT *` lässt deshalb beide stehen.

### Die drei Zahlen (Schritt 5)

| Zahl | zählt |
|---:|---|
| 262'878 | alle Zeilen der drei Abzüge, Dubletten eingeschlossen |
| 94'043 | die verschiedenen Kunden im Abzug vom 15.11.2025 |
| 94'082 | die Zeilen dieses Abzugs, Dubletten eingeschlossen |

Die Frage nennt einen Stichtag, gezählt wird deshalb im Abzug vom 15.11.2025. `COUNT(DISTINCT kunde_id)` über die ganze Tabelle ergibt hier dieselbe Zahl, aber nur, weil kein Kunde in einem späteren Abzug fehlt. `ARBEIT.CORE.KUNDE` hat ebenfalls 94'043 Zeilen.

### Zusatzaufgabe

`ORDER BY CASE WHEN name = UPPER(name) THEN 1 ELSE 0 END, name` gibt der Zeile in normaler Schreibweise die Nummer 1. Es bleiben 262'764 Zeilen, so viele wie Paare aus Abzug und Kunde. Eine Sortierung nur nach `name` behielte die Zeile in Grossbuchstaben, weil diese im Zeichenvergleich vor den Kleinbuchstaben stehen. `vorbereitung-1_core-layer.sql` bereinigt die Abzüge auf dieselbe Weise.

</details>
