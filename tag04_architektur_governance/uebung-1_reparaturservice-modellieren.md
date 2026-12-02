# Reparaturservice modellieren

| Format | Richtzeit | Sozialform |
|---|---|---|
| Skizze, ER-Modell in Crow's-Foot-Notation | 25 Minuten | Dreiergruppen, Papier oder Whiteboard |

## Ausgangslage

Der Händler plant einen Änderungs- und Reparaturservice für Bekleidung. Den Bereich gibt es im Kursstand noch nicht. Die künftige Leiterin des Service will vor der Wahl einer Software ein konzeptionelles Modell sehen. Es muss drei Fragen beantworten können:

- **F1:** Wie oft wurde dieses Stück schon bei uns repariert?
- **F2:** Wie lange warten Aufträge auf Material?
- **F3:** War die Garantiefrist bei der Anmeldung eingehalten?

## Material

### Anforderungstext

1. Der Händler bietet einen Änderungs- und Reparaturservice für Bekleidung an. Die Aufträge werden in drei Ateliers bearbeitet.
2. Eine Kundin meldet ein Kleidungsstück an. Erfasst werden das Kleidungsstück, das Lieferdatum und eine Beschreibung des Anliegens. Aus der Anmeldung entsteht ein Auftrag an einem Atelier.
3. Ein Auftrag umfasst mehrere Arbeitsschritte, je Auftrag fortlaufend nummeriert. Jeden Arbeitsschritt führt genau eine Schneiderin oder ein Schneider aus. Die aufgewendete Zeit wird erfasst.
4. Für einen Arbeitsschritt kann Material verwendet werden, etwa Reissverschluss, Knöpfe, Garn. Je Verwendung wird die Menge festgehalten. Material kann als Set geführt werden, das aus anderem Material besteht. Ein Material kann in mehreren Sets enthalten sein.
5. Schneiderinnen und Schneider besitzen Qualifikationen, etwa Lederarbeit. Jeder Arbeitsschritt setzt genau eine Qualifikation voraus.
6. Ein Auftrag läuft auf Garantie oder auf Rechnung. Bei Garantie wird die Bestellung benötigt, mit der das Kleidungsstück gekauft wurde. Die Garantie gilt bis 24 Monate nach der Lieferung.
7. Ein Auftrag durchläuft die Zustände angemeldet, in Arbeit, wartet auf Material, abgeschlossen und storniert. Der Zeitpunkt jedes Wechsels wird festgehalten.

Der Service nimmt auch Kleidung an, die nicht beim Händler gekauft wurde. Kunde und Bestellung gibt es bereits im Verkaufsmodell. Sie erscheinen im Diagramm, werden aber nicht neu modelliert.

### Vorlage für die Begriffe

| Begriff | Definition in einem Satz | mehrdeutig? Auslegungen, betroffene Frage |
|---|---|---|
| Auftrag | | |
| | | |
| | | |

### Zeichen am Linienende

Gelesen vom anderen Entitätstyp her:

```text
--||    genau eins
--o|    keins oder eins
--|<    eins oder mehrere
--o<    keins, eins oder mehrere
```

## Aufgabe

1. Begriffe, 8 Minuten: Schreiben Sie acht Begriffe aus dem Text heraus und definieren Sie jeden in einem Satz. Mindestens zwei Begriffe sind mehrdeutig. Notieren Sie für diese je zwei Auslegungen und welche der Fragen F1 bis F3 nur mit einer davon beantwortbar ist.
2. Modell, 17 Minuten: Zeichnen Sie das Modell in Crow's-Foot-Notation mit Entitätstypen, Beziehungen, Kardinalität und Optionalität.
   - Beziehungen, die eigene Attribute tragen, lösen Sie in einen eigenen Entitätstyp auf.
   - Die rekursive Beziehung erhält Rollennamen.
   - Schwache Entitätstypen markieren Sie und notieren ihren Key.
3. Zeigen Sie zum Schluss für F1 bis F3 je den Weg durch Ihr Modell.

## Ergebnis

- Begriffstabelle mit acht Zeilen, zwei mehrdeutige Begriffe markiert
- ER-Diagramm, schwache Entitätstypen mit Key
- je Frage F1 bis F3 ein Weg durch das Modell

> [!TIP]
> Tipps und Lösung: [Lösungen/tag04_architektur_governance/uebung-1_reparaturservice-modellieren.md](../Lösungen/tag04_architektur_governance/uebung-1_reparaturservice-modellieren.md)
