# Keys prüfen

Aufgabe: [tag04_architektur_governance/uebung-1_keys-pruefen.md](../../tag04_architektur_governance/uebung-1_keys-pruefen.md)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Ein Key muss eindeutig und minimal sein. Prüfen Sie beides getrennt. Fragen Sie bei jeder Abweichung: Ist das ein Fehler der Lieferung, oder bildet der Vorschlag einen Sachverhalt nicht ab?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Der Raw Layer speichert, was geliefert wurde, Dubletten eingeschlossen. Jede gelieferte Zeile lässt sich dort über die Ladefelder eindeutig benennen: aus welcher Datei und welche Zeile darin. Der Core Layer enthält den bereinigten Stand; dort gilt der Business Key.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

| Bestand | hält? | Key im Raw Layer | Key im Core Layer |
|---|---|---|---|
| A CRM | nein | (quelldatei, zeilennummer) | kunde_id nach Entfernen der 39 Dubletten |
| B Altsystem | nein | (quelldatei, zeilennummer) | keiner ohne Positionsnummer |
| C Lager | eindeutig, nicht minimal | Vorschlag möglich | Candidate Key (artikel_id, datum) |
| D Web | nein | (quelldatei, zeilennummer) | event_id nach Deduplizierung |

Offene Fragen und zuständige Stellen:

- **A:** Warum liefert das CRM Doppelzeilen? Zuständig ist das CRM-Team.
- **B:** Sind die 4'989 Kopien Doppelerfassungen oder zwei gleiche Positionen derselben Rechnung? Zuständig ist der Data Owner des Altsystems.
- **C:** Liegt ein Artikel per Regel in einem Verteilzentrum oder nur heute? Zuständig ist die Logistik.
- **D:** keine; Nachlieferungen sind bekanntes Verhalten der Quelle.

### Begründung

#### A: CRM

94'082 Zeilen, aber nur 94'043 Nummern. Die 39 Dubletten sind derselbe Kunde zweimal. Im Raw Layer bleiben sie stehen, weil er unverändert aufnimmt, was geliefert wurde. Im Core Layer werden sie entfernt; dann ist kunde_id eindeutig und Business Key. Wer die Historie über die drei Abzüge führt, braucht je Version zusätzlich einen Surrogate Key, weil kunde_id dort mehrfach vorkommt.

#### B: Altsystem

Auch ganze Zeilen sind nicht eindeutig: 4'989 Zeilen sind vollständige Kopien. Die Kombination aus Rechnung und Artikel ist auch ohne die Kopien nicht eindeutig: 4'842 Kombinationen kommen weiterhin mehrfach vor. Rechnung 536381 zeigt, warum: derselbe Artikel zweimal, mit Menge 1 und 3. Ob zwei Zeilen zwei Positionen sind oder eine doppelt erfasste, entscheidet der Fachbereich, nicht die Technik. Bis dahin bleiben alle Zeilen erhalten.

#### C: Lager

Der Vorschlag ist eindeutig, aber lager_id ist überflüssig, solange jeder Artikel in genau einem Verteilzentrum liegt. Der Vorschlag ist damit ein Super Key, Candidate Key ist (artikel_id, datum). Daten zeigen nur den heutigen Zustand. Legt die Logistik fest, dass ein Artikel in mehreren Verteilzentren liegen darf, wird der Vorschlag zum Key, und BESTAND ist eine n:m-Beziehung zwischen Artikel und Lager. Wer heute (artikel_id, datum) wählt, muss das Modell dann ändern.

Heute, jeder Artikel in genau einem Verteilzentrum:

```mermaid
erDiagram
    ARTIKEL ||--o{ BESTAND : "hat"
    LAGER ||..o{ BESTAND : "führt"
    BESTAND {
        text artikel_id PK, FK
        date datum PK
        text lager_id FK
        int bestand
    }
```

Wenn ein Artikel in mehreren Verteilzentren liegen darf:

```mermaid
erDiagram
    ARTIKEL ||--o{ BESTAND : "hat"
    LAGER ||--o{ BESTAND : "führt"
    BESTAND {
        text artikel_id PK, FK
        text lager_id PK, FK
        date datum PK
        int bestand
    }
```

#### D: Web-Events

Die 1'500 Kopien sind identisch und je einmal nachgeliefert. Deduplizieren gehört in den Core Layer, nicht in den Raw Layer.

#### RELY bei einem verletzten Key

Mit RELY darf Snowflake annehmen, dass kunde_id eindeutig ist, und zum Beispiel einen Join weglassen. Bei 39 doppelten Nummern hängt das Ergebnis dann davon ab, ob der Optimizer den Join weglässt oder nicht. Es gibt keine Fehlermeldung. Ein deklarierter, aber verletzter Key ist riskanter als keiner. Eindeutigkeit wird deshalb in der Pipeline geprüft, auch wenn ein Key deklariert ist.

### Typische Denkfehler

- Den Key nur aus den Daten ablesen (C). Die Daten zeigen den heutigen Stand. Ob lager_id zum Key gehört, hängt von der Regel der Logistik ab.
- Dubletten im Raw Layer löschen. Dann lässt sich später nicht mehr zeigen, was die Quelle geliefert hat.
- Bei B einen Key aus allen Spalten bilden. Auch der ist wegen der 4'989 Kopien nicht eindeutig.

</details>
