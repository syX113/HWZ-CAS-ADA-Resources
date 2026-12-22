# Zwei Entwürfe vergleichen

Aufgabe: [tag04_architektur_governance/uebung-1_zwei-entwuerfe-vergleichen.md](../../tag04_architektur_governance/uebung-1_zwei-entwuerfe-vergleichen.md)

<details>
<summary><strong>Tipp 1</strong></summary>

Gehen Sie jede Frage als Weg durch das Diagramm. Wo starten Sie, und über welche Linie kommen Sie zur Antwort? Endet der Weg in einem Textattribut, ist die Antwort unsicher oder unmöglich.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Schauen Sie sich in A die Attribute `kleidungsstueck` und `qualifikationen` genauer an, in B das Linienende bei BESTELLUNG, die Linie von MATERIAL zu sich selbst und das Attribut `zustand`.

</details>

<details>
<summary><strong>Lösung</strong></summary>

| Frage der Leiterin | A | B |
|---|---|---|
| Wartezeit auf Material | ja, über ZUSTANDSWECHSEL | nein, `zustand` zeigt nur den aktuellen Zustand |
| Reparaturhistorie eines Stücks | nein, freier Text je Auftrag; dasselbe Stück ist nicht wiederzuerkennen | ja, über KLEIDUNGSSTÜCK und ANMELDUNG |
| Wer darf Lederarbeiten ausführen? | nur per Textsuche, unsicher bei «Leder», «Lederarbeit», «Lederverarbeitung» | ja, über QUALIFIKATIONSNACHWEIS |
| Stück annehmen, das nicht bei uns gekauft wurde | ja, die Bestellung ist optional | nein, jeder Auftrag braucht genau eine Bestellung |
| In welchen Sets steckt der Reissverschluss 20 cm? | ja, über SET_BESTANDTEIL | nein, ein Material gehört höchstens zu einem Set |

### Empfehlung an die Leiterin

Entwurf A ist die bessere Basis. Vom Anbieter braucht es zwei Korrekturen: KLEIDUNGSSTÜCK als eigenen Entitätstyp und QUALIFIKATION mit QUALIFIKATIONSNACHWEIS statt der Textliste. Entwurf B braucht drei Korrekturen, und mit der Pflichtbestellung könnte der Service weder Aufträge auf Rechnung noch fremd gekaufte Kleidung erfassen.

Wer B wählt und alle drei Korrekturen nennt, liegt auch richtig. B hat zwar mehr Entitätstypen, lässt aber drei der fünf Fragen offen; darauf kommt es an.

### Fehler und vertretbare Unterschiede

In A ist das Kleidungsstück ein Textattribut des Auftrags. Das ginge nur, wenn der Artikel gemeint wäre; die Leiterin will aber wissen, wie oft ein bestimmtes Stück repariert wurde. Die Qualifikationen stehen als Textliste bei der Schneiderin, deshalb lässt sich nicht prüfen, wer einen Schritt ausführen darf.

In B fehlen die Zeitpunkte der Zustandswechsel, die der Anforderungstext ausdrücklich verlangt. Die Bestellung ist Pflicht (`||` bei BESTELLUNG). Das Set ist als 1:n modelliert (`|o` bei MATERIAL), obwohl ein Material in mehreren Sets stecken kann.

Kein Fehler ist die ANMELDUNG in B als eigener Entitätstyp. Eine 1:1-Beziehung ist ein Anlass nachzufragen: Gibt es Anmeldungen ohne Auftrag, etwa abgelehnte, ist sie sinnvoll. Sonst genügt der Auftrag.

### Die Regel zur Qualifikation

> Ein Arbeitsschritt wird nur einer Schneiderin zugeordnet, die die vorausgesetzte Qualifikation besitzt; sonst wird die Zuordnung abgewiesen und die Atelierleitung informiert.

Durchsetzen kann das heute nur Entwurf B, denn nur er führt den QUALIFIKATIONSNACHWEIS. ARBEITSSCHRITT verweist dann nicht getrennt auf SCHNEIDERIN und QUALIFIKATION, sondern mit dem Paar (Personalnummer, Qualifikationscode) auf den Nachweis:

```mermaid
erDiagram
    SCHNEIDERIN ||--o{ QUALIFIKATIONSNACHWEIS : "besitzt"
    QUALIFIKATION ||--o{ QUALIFIKATIONSNACHWEIS : "ist belegt durch"
    QUALIFIKATIONSNACHWEIS ||..o{ ARBEITSSCHRITT : "berechtigt zu"
    AUFTRAG ||--|{ ARBEITSSCHRITT : "umfasst"
```

Eine Zuordnung ohne Nachweis verweist ins Leere und wird abgewiesen. Mit der verlangten Korrektur gilt das auch für A; vorher bleibt dort nur eine Prüfung in der Anwendung, die Texte vergleicht.

Abgewiesen wird die Zuordnung im operativen System des Service. Auf einer Analyseplattform wie Snowflake werden Foreign Keys auf Standardtabellen nicht erzwungen, dort prüft die Pipeline die Regel.

</details>
