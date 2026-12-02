# Zwei Entwürfe vergleichen

Aufgabe: [tag04_architektur_governance/uebung-1_zwei-entwuerfe-vergleichen.md](../../tag04_architektur_governance/uebung-1_zwei-entwuerfe-vergleichen.md)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Gehen Sie jede Frage als Weg durch das Diagramm. Wo starten Sie, über welche Linie kommen Sie zur Antwort? Endet der Weg in einem Textattribut, ist die Antwort unsicher oder unmöglich.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Zwei Stellen in A: die Attribute `kleidungsstueck` und `qualifikationen`. Drei Stellen in B: das Linienende bei BESTELLUNG, die Linie von MATERIAL zu sich selbst, das Attribut `zustand`.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

#### Fünf Fragen

| Frage der Leiterin | A | B |
|---|---|---|
| Wartezeit auf Material | ja, über ZUSTANDSWECHSEL | nein, `zustand` zeigt nur den aktuellen Zustand |
| Reparaturhistorie eines Stücks | nein, freier Text je Auftrag; dasselbe Stück ist nicht wiedererkennbar | ja, über KLEIDUNGSSTÜCK und ANMELDUNG |
| Wer darf Lederarbeiten ausführen? | nur per Textsuche, unsicher bei «Leder», «Lederarbeit», «Lederverarbeitung» | ja, über QUALIFIKATIONSNACHWEIS |
| Stück annehmen, das nicht bei uns gekauft wurde | ja, Bestellung optional | nein, jeder Auftrag braucht genau eine Bestellung |
| In welchen Sets steckt der Reissverschluss 20 cm? | ja, über SET_BESTANDTEIL | nein, ein Material gehört höchstens zu einem Set |

#### Empfehlung

Entwurf A als Basis. Er braucht zwei Korrekturen: KLEIDUNGSSTÜCK als eigener Entitätstyp, QUALIFIKATION mit QUALIFIKATIONSNACHWEIS statt Textliste. Entwurf B braucht drei, darunter eine Kardinalität, die den Betrieb blockiert (Pflichtbestellung).

#### Regel als Satz

> Ein Arbeitsschritt wird nur einer Schneiderin zugeordnet, die die vorausgesetzte Qualifikation besitzt; sonst wird die Zuordnung abgewiesen und die Atelierleitung informiert.

Nur in B kann das Modell die Regel selbst durchsetzen. Nach der Korrektur mit QUALIFIKATIONSNACHWEIS kann es auch A.

### Begründung

#### Fehler und vertretbare Unterschiede

Fehler in A:

- Kleidungsstück als Textattribut des Auftrags. Vertretbar nur, wenn «Kleidungsstück» als Artikel verstanden wird; F1 verlangt das Exemplar.
- Qualifikationen als Textliste. Die Regel aus Frage 4 ist so nicht prüfbar.

Fehler in B:

- Zustand als Attribut statt Zustandswechsel. Die Zeitpunkte verlangt der Text ausdrücklich.
- Bestellung als Pflicht (`||` bei BESTELLUNG). Aufträge auf Rechnung und fremd gekaufte Stücke sind so nicht erfassbar.
- Set als 1:n (`|o` bei MATERIAL). Der Text sagt, ein Material kann in mehreren Sets stecken.

Vertretbar ist ANMELDUNG als eigener Entitätstyp in B, 1:1 zum Auftrag. Das ist sinnvoll, wenn es Anmeldungen ohne Auftrag gibt, etwa abgelehnte. Sonst genügt der Auftrag.

Wer B wählt und alle drei Korrekturen nennt, liegt nicht falsch. Entscheidend ist die Begründung über die Fragen der Leiterin, nicht die Zahl der Entitätstypen.

#### Durchsetzung der Regel im Modell

In B verweist ARBEITSSCHRITT dann nicht getrennt auf SCHNEIDERIN und QUALIFIKATION, sondern mit dem Paar (Personalnummer, Qualifikationscode) auf QUALIFIKATIONSNACHWEIS:

```mermaid
erDiagram
    SCHNEIDERIN ||--o{ QUALIFIKATIONSNACHWEIS : "besitzt"
    QUALIFIKATION ||--o{ QUALIFIKATIONSNACHWEIS : "ist belegt durch"
    QUALIFIKATIONSNACHWEIS ||..o{ ARBEITSSCHRITT : "berechtigt zu"
    AUFTRAG ||--|{ ARBEITSSCHRITT : "umfasst"
```

Eine Zuordnung ohne Nachweis verweist dann ins Leere und ist referenziell unmöglich. Durchgesetzt wird das im operativen System des Service. Auf einer Analyseplattform wie Snowflake werden Foreign Keys auf Standardtabellen nicht erzwungen; dort bleibt die Regel eine Prüfung in der Pipeline. In A ist ohne Korrektur nur eine Prüfung in der Anwendung möglich, die Textlisten vergleicht. Mit der Korrektur, die die Empfehlung verlangt, gilt für A dasselbe wie für B.

### Typische Denkfehler

- Den Entwurf mit mehr Entitätstypen für besser halten. B hat mehr, beantwortet aber drei Fragen nicht.
- ANMELDUNG in B als Fehler werten. 1:1 ist ein Hinweis zum Prüfen, kein Fehler.
- Den Entwurf empfehlen, in dem sich die Regel heute schon durchsetzen lässt, und die übrigen Fragen übergehen. In A lässt sich die Regel mit einer der beiden Korrekturen nachrüsten.

</details>
