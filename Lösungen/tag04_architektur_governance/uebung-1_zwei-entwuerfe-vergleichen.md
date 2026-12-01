# Zwei Entwürfe vergleichen

<details>
<summary>Tipp 1</summary>

Gehen Sie jede Frage als Weg durch das Diagramm. Wo starten Sie, über welche Linie kommen Sie zur Antwort? Endet der Weg in einem Textattribut, ist die Antwort unsicher oder unmöglich.

</details>

<details>
<summary>Tipp 2</summary>

Drei Stellen in A: das Linienende bei BESTELLUNG, die Linie von MATERIAL zu sich selbst, das Attribut `zustand`. Zwei Stellen in B: die Attribute `kleidungsstueck` und `qualifikationen`.

</details>

<details>
<summary>Lösung</summary>

### Fünf Fragen

| Frage der Leiterin | A | B |
|---|---|---|
| Wartezeit auf Material | nein, `zustand` zeigt nur den aktuellen Zustand | ja, über ZUSTANDSWECHSEL |
| Reparaturhistorie eines Stücks | ja, über KLEIDUNGSSTÜCK und ANMELDUNG | nein, freier Text je Auftrag; dasselbe Stück ist nicht wiedererkennbar |
| Wer darf Lederarbeiten ausführen? | ja, über QUALIFIKATIONSNACHWEIS | nur per Textsuche, unsicher bei «Leder», «Lederarbeit», «Lederverarbeitung» |
| Stück annehmen, das nicht bei uns gekauft wurde | nein, jeder Auftrag braucht genau eine Bestellung | ja, Bestellung optional |
| In welchen Sets steckt der Reissverschluss 20 cm? | nein, ein Material gehört höchstens zu einem Set | ja, über SET_BESTANDTEIL |

### Fehler und vertretbare Unterschiede

Fehler in A:
- Zustand als Attribut statt Zustandswechsel. Die Zeitpunkte verlangt der Text ausdrücklich.
- Bestellung als Pflicht (`||` bei BESTELLUNG). Aufträge auf Rechnung und fremd gekaufte Stücke sind so nicht erfassbar.
- Set als 1:n (`|o` bei MATERIAL). Der Text sagt, ein Material kann in mehreren Sets stecken.

Fehler in B:
- Kleidungsstück als Textattribut des Auftrags. Vertretbar nur, wenn «Kleidungsstück» als Artikel verstanden wird; F1 verlangt das Exemplar.
- Qualifikationen als Textliste. Die Regel aus Frage 4 ist so nicht prüfbar.

Vertretbar:
- ANMELDUNG als eigener Entitätstyp in A, 1:1 zum Auftrag. Sinnvoll, wenn es Anmeldungen ohne Auftrag gibt, etwa abgelehnte. Sonst genügt der Auftrag.

### Empfehlung

Entwurf B als Basis. Er braucht zwei Korrekturen: KLEIDUNGSSTÜCK als eigener Entitätstyp, QUALIFIKATION mit QUALIFIKATIONSNACHWEIS statt Textliste. Entwurf A braucht drei, darunter eine Kardinalität, die den Betrieb blockiert (Pflichtbestellung).

Wer A wählt und alle drei Korrekturen nennt, liegt nicht falsch. Entscheidend ist die Begründung über die Fragen der Leiterin, nicht die Zahl der Entitätstypen.

### Regel als Satz

> Ein Arbeitsschritt wird nur einer Schneiderin zugeordnet, die die vorausgesetzte Qualifikation besitzt; sonst wird die Zuordnung abgewiesen und die Atelierleitung informiert.

Nur in A kann das Modell die Regel selbst durchsetzen. ARBEITSSCHRITT verweist dann nicht getrennt auf SCHNEIDERIN und QUALIFIKATION, sondern mit dem Paar (Personalnummer, Qualifikationscode) auf QUALIFIKATIONSNACHWEIS:

```mermaid
erDiagram
    SCHNEIDERIN ||--o{ QUALIFIKATIONSNACHWEIS : "besitzt"
    QUALIFIKATION ||--o{ QUALIFIKATIONSNACHWEIS : "ist belegt durch"
    QUALIFIKATIONSNACHWEIS ||..o{ ARBEITSSCHRITT : "berechtigt zu"
    AUFTRAG ||--|{ ARBEITSSCHRITT : "umfasst"
```

Eine Zuordnung ohne Nachweis verweist dann ins Leere und ist referenziell unmöglich. Durchgesetzt wird das im operativen System des Service. Auf einer Analyseplattform wie Snowflake werden Fremdschlüssel auf Standardtabellen nicht erzwungen; dort bleibt die Regel eine Prüfung in der Verarbeitungsstrecke. In B ist nur eine Prüfung in der Anwendung möglich, die Textlisten vergleicht.

### Typische Denkfehler

- Den Entwurf mit mehr Entitätstypen für besser halten. A hat mehr, beantwortet aber zwei Fragen nicht.
- ANMELDUNG in A als Fehler werten. 1:1 ist ein Hinweis zum Prüfen, kein Fehler.

</details>
