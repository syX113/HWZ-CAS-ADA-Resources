# Reflexion 1: Grain beurteilen

Aufgabe: [tag08_datenplattform/reflexion-1_grain-beurteilen.md](../../tag08_datenplattform/reflexion-1_grain-beurteilen.md)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Gehen Sie von den vier Fragen aus, nicht von den Varianten: Welche Spalte muss
eine Zeile tragen, damit sich die Frage beantworten lässt? Was im Grain fehlt,
lässt sich später aus der Fact Table nicht mehr zurückgewinnen.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Variante T hat 575 Zeilen weniger als B. Wie viele Besucher stehen hinter einer
Zeile von T, und wie viele müssten es nach der Regel aus Tag 4 sein,
damit eine Zelle als ausreichend aggregiert gilt? Verschiedene Besucher lassen
sich nicht über Zeilen summieren: Wer an zwei Tagen kommt, steht in zwei
Zeilen.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

| Mögliche Frage an Kurstag 15 | E | B | T |
|---|---|---|---|
| Ansichten nach Kundensegment | ja | ja | nein |
| Ansichten je Stunde des Tages | ja | nein | nein |
| Ansichten je Monat und Kategorie | ja | ja | ja |
| verschiedene Besucher je Monat und Kategorie | ja | ja | nein |

- Das Segment kommt über `kunde_sid` aus `dim_kunde`, in der Version am Tag der
  Ansicht. 38.4 % der Ansichten (99'571 von 259'269) stammen von nicht
  angemeldeten Besuchern und hängen am Platzhalter `-2`; ein Segment gibt es
  nur für angemeldete. T führt keinen `kunde_sid`.
- Die Stunde braucht die Uhrzeit. Nur E führt sie; B verdichtet auf den Tag.
- Ansichten je Monat und Kategorie liefern alle drei Varianten, denn alle
  führen Tag und Artikel.
- Verschiedene Besucher zählt eine Query mit `COUNT(DISTINCT besucher_id)`
  über die Zeilen einer Zelle, nie als Summe von Zeilen. T hat keine Spalte
  für den Besucher.

Die Spalte E besteht nur aus «ja», weil E dieselben Keys wie B trägt und dazu
die Uhrzeit. Was B beantwortet, beantwortet E immer auch.

### Begründung

«Viel kleiner» stimmt nicht. T spart 575 Zeilen, 0.3 % von B, 183'767 statt
184'342. Fast jede Kombination aus Tag, Artikel und Kanal gehört schon zu einem
einzigen Besucher: 183'198 der 183'767 Zeilen von T haben genau einen
Besucher, keine hat mehr als drei. Den Besucher wegzulassen spart nur dort
Platz, wo viele Besucher dieselbe Kombination teilen.

«Nur noch intern» stimmt nicht. Nach dem Maximumprinzip erbt T die Einstufung
von `core.event`, also vertraulich. Tiefer eingestuft wird nur nach einer
benannten Regel, etwa mindestens fünf Personen je Zelle (Tag 4, angewandt in
Aufgabe 6.3). Keine Zeile von T erfüllt sie: Eine typische Zeile sagt, welche
Person an welchem Tag über welchen Kanal welchen Artikel angesehen hat, nur
ohne Namen. Die Regel erfüllt erst die Verdichtung auf Monat und Kategorie:
336 Zellen, die kleinste mit 9 Besuchern.

### Mögliche Lösungen

Mehr als eine Empfehlung ist vertretbar. Entscheidend sind die Kriterien und
die Bedingung, unter der das Paar anders entscheiden würde.

1. **B behalten.** B beantwortet drei der vier Fragen, und der beschlossene
   Grain gilt weiter, ohne Änderung am Data Contract. Anders zu entscheiden
   wäre, wenn das Dashboard an Kurstag 15 nach Tageszeit, Reihenfolge oder
   Sessions fragt. Dann fehlt die Uhrzeit, und nur E hilft.
2. **Zu E wechseln.** Der atomare Grain beantwortet alle vier Fragen und jede
   spätere Verdichtung. Late Events werden zu neuen Zeilen, statt bestehende
   zu ändern: Die dritte Nachlieferung bringt in E 967 neue Zeilen, in B 589
   neue Zeilen und 377 geänderte. Der Preis sind 259'269 statt 184'342 Zeilen,
   41 % mehr, und eine Uhrzeit je Ansicht, die eine Person genauer
   beschreibt. Zurück zu B führt, wenn die Datenminimierung verlangt, keine
   Uhrzeit zu speichern, die keine Frage braucht, oder wenn das Volumen um ein
   Vielfaches wächst.
3. **B behalten und dazu ein Aggregat Monat und Kategorie.** B bleibt für
   interne Fragen; das Aggregat mit der Zahl der Besucher je Zelle erfüllt die
   Regel aus Tag 4 und darf intern werden. Anders zu entscheiden wäre, wenn
   eine Zelle unter fünf Besucher fällt, etwa bei einer neuen, kleinen
   Kategorie.

Nicht vertretbar ist T als Ersatz für B. Sie beantwortet nur eine der vier
Fragen und spart weder Platz noch Einstufung.

### Kriterien einer guten Antwort

- Die Tabelle trennt, welche Spalte eine Frage braucht und welche Spalte im
  Grain steht.
- Verschiedene Besucher werden gezählt, nicht summiert. Im Dezember hat
  Outerwear & Coats 999 verschiedene Besucher; die Summe der Tageswerte ergäbe
  1'006. Im ganzen Jahr sind es 143'640 verschiedene Besucher; die Summe der
  Monatswerte ergäbe 155'338.
- Die Begründung zu «intern» nennt die Regel, Maximumprinzip und Mindestzahl
  je Zelle, nicht das Fehlen einer Spalte.
- Die Empfehlung nennt den Preis einer späteren Änderung. Nach Sprint 3 ist ein
  anderer Grain ein Breaking Change: `contract_version` von `fakt_ansicht`
  steigt auf 2.0, die Fact Table wird neu aufgebaut, und die Query aus
  Aufgabe 6.1 muss angepasst werden.

### Typische Denkfehler

- Viele halten einen feineren Grain immer für besser. Er beantwortet mehr
  Fragen, kostet aber Zeilen und speichert Angaben über Personen, die keine
  Frage braucht. Der Grain richtet sich nach den Fragen.
- Ein gröberer Grain spart nur dann viel Platz, wenn viele Zeilen
  zusammenfallen. Hier fallen 575 von 184'342 zusammen.
- Ohne Spalte für die Person sei die Tabelle anonym, heisst es oft. Eine Zeile
  mit einem einzigen Besucher bleibt aber eine Angabe über eine Person, und das
  Maximumprinzip fragt nach der Herkunft, nicht nach den Spalten.
- Besucher lassen sich nicht über Tage summieren. Wer an zwei Tagen kommt,
  zählt sonst doppelt.

### Prüfung in Snowflake

Nach Sprint 2a, im Core Layer. Erwartet nach allen drei Nachlieferungen
259'269, 184'342 und 183'767, vor der dritten 258'302, 183'753 und 183'203.
Die zweite Query liefert 183'767 Zellen, davon 0 mit fünf oder mehr Besuchern,
höchstens 3.

```sql
SELECT COUNT(*)                                              AS rows_per_view,
       COUNT(DISTINCT datum, besucher_id, artikel_id, kanal) AS rows_current_grain,
       COUNT(DISTINCT datum, artikel_id, kanal)              AS rows_without_visitor
FROM core.event
WHERE typ = 'ansicht' AND ist_vor_ladeschnitt;

SELECT COUNT(*)                AS cells,
       COUNT_IF(visitors >= 5) AS cells_with_five_or_more,
       MAX(visitors)           AS max_visitors
FROM (SELECT datum, artikel_id, kanal, COUNT(DISTINCT besucher_id) AS visitors
      FROM core.event
      WHERE typ = 'ansicht' AND ist_vor_ladeschnitt
      GROUP BY datum, artikel_id, kanal);
```

### Leitfragen für die Besprechung

Zwei Paare mit verschiedenen Empfehlungen stellen vor. Die anderen sagen,
welches Kriterium sie anders gewichten.

1. Welche Empfehlungen kamen vor, und was gibt jede auf?
2. Warum spart T fast nichts, und bei welchen Daten würde sie viel sparen?
3. Welche Verdichtung dürfte intern werden, und welche Zahl belegt das?
4. Was kostet dieselbe Änderung nach Sprint 3, und wen trifft sie?

</details>
