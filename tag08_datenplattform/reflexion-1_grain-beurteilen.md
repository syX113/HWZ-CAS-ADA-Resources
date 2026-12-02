# Reflexion 1: Grain beurteilen

Zu zweit, je eine Person aus zwei verschiedenen Teams, 10 Minuten, danach
5 Minuten im Plenum.

## Ausgangslage

Nach dem Mittag, vor Sprint 2b. Am Morgen hat jedes Team den Grain seiner Fact
Table beschlossen; gebaut werden die Fact Tables erst in Sprint 3. Jetzt
kostet eine Änderung des Grains nur einen Beschluss. Nach Sprint 3 wäre sie
ein Breaking Change: Der Data Contract bräuchte eine neue Major Version, die
Fact Table würde neu aufgebaut, und alle, die sie verwenden, müssten ihre
Queries anpassen.

Team B lädt `fakt_ansicht` mit dem Grain Tag, Besucher, Artikel, Kanal und der
Kennzahl `ansichten`. Zwei Personen aus anderen Teams schlagen in der
Mittagspause etwas anderes vor:

- **Variante E:** «Eine Zeile je Ansicht, mit Uhrzeit. Feiner ist immer
  besser.»
- **Variante T:** «Tag, Artikel und Kanal genügen für die Frage des
  Auftraggebers. Ohne Besucher wird die Tabelle viel kleiner und ist nur noch
  intern.»

## Unterlagen

Zeilen im Geschäftsjahr 2025 nach allen drei Nachlieferungen, aus demselben
Core Layer gezählt. Variante E trägt dieselben Keys wie B und dazu die Uhrzeit.

| Variante | Grain | Zeilen |
|---|---|---:|
| E | eine Zeile je Ansicht | 259'269 |
| B, beschlossen | Tag, Besucher, Artikel, Kanal | 184'342 |
| T | Tag, Artikel, Kanal | 183'767 |

Die Regeln zur Einstufung stehen in Teil 1 unter
[Vorgaben des Plattform-Teams](teil-1_auftrag-und-abstimmung.md#vorgaben-des-plattform-teams).

## Aufgabe

1. An Kurstag 15 entsteht auf dieser Plattform ein Dashboard für das
   Marketing. Welche Variante beantwortet welche der vier Fragen, die dort
   kommen könnten? Tragen Sie ja oder nein ein.

   | Mögliche Frage an Kurstag 15 | E | B | T |
   |---|---|---|---|
   | Ansichten nach Kundensegment | | | |
   | Ansichten je Stunde des Tages | | | |
   | Ansichten je Monat und Kategorie | | | |
   | verschiedene Besucher je Monat und Kategorie | | | |

2. Stimmen die beiden Begründungen für Variante T, «viel kleiner» und «nur
   noch intern»?
3. Welche Variante empfehlen Sie Team B? Nennen Sie zwei Kriterien und sagen
   Sie, unter welcher Bedingung Sie anders entscheiden würden.

Mehr als eine Empfehlung ist vertretbar; im Plenum zählt die Begründung.

> [!TIP]
> Tipps und Lösung: [Lösungen/tag08_datenplattform/reflexion-1_grain-beurteilen.md](../Lösungen/tag08_datenplattform/reflexion-1_grain-beurteilen.md)
