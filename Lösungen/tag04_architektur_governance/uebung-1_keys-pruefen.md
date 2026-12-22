# Keys prüfen

Aufgabe: [tag04_architektur_governance/uebung-1_keys-pruefen.md](../../tag04_architektur_governance/uebung-1_keys-pruefen.md)

<details>
<summary><strong>Tipp 1</strong></summary>

Ein Key muss eindeutig und minimal sein. Prüfen Sie beides getrennt. Wenn ein Vorschlag nicht eindeutig ist, kann das an der Lieferung liegen oder daran, dass die gewählten Spalten den Sachverhalt nicht abbilden.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Der Raw Layer speichert, was geliefert wurde, Dubletten eingeschlossen. Im Core Layer steht der bereinigte Stand, dort gilt der Business Key. Überlegen Sie bei den Vorschlägen, die heute halten, welche Regel dahintersteht und ob sie auch morgen gilt.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Nur der Vorschlag für B hält. C ist eindeutig, enthält aber eine Spalte zu viel. A und D sind nicht eindeutig.

| Bestand | eindeutig | minimal | Key im Raw Layer | Key im Core Layer |
|---|---|---|---|---|
| A CRM | nein | | (quelldatei, zeilennummer) | kunde_id, sobald die 39 Dubletten entfernt sind |
| B Preishistorie | ja | ja | (artikel_id, gueltig_ab) | (artikel_id, gueltig_ab) |
| C Lager | ja | nein | wie vorgeschlagen möglich | (artikel_id, datum) |
| D Altsystem | nein | | (quelldatei, zeilennummer) | keiner, solange eine Positionsnummer fehlt |

### A: CRM

Der Abzug hat 94'082 Zeilen, aber nur 94'043 Kundennummern. 39 Kunden stehen doppelt darin. Im Raw Layer bleiben die Dubletten stehen, weil er die Lieferung unverändert speichert; (quelldatei, zeilennummer) identifiziert dort jede Zeile. Wer sie löscht, kann später nicht mehr zeigen, was das CRM geliefert hat.

Im Core Layer sind die Dubletten entfernt, und kunde_id ist der Business Key. Führt das Team die Historie über alle drei Abzüge, kommt kunde_id wieder mehrfach vor; dann braucht jede Version zusätzlich einen Surrogate Key. Offen ist, warum das CRM überhaupt Doppelzeilen liefert. Das klärt das CRM-Team.

### B: Preishistorie

Zu 49'429 Zeilen gibt es 49'429 verschiedene Paare, der Vorschlag ist also eindeutig. Weglassen lässt sich keine der beiden Spalten: 16'014 Artikel haben mehrere Preisstände, und `gueltig_ab` hat allein nur 361 verschiedene Werte. Der Vorschlag ist damit ein Candidate Key und taugt als Primary Key.

Er setzt voraus, dass je Artikel und Tag höchstens ein Preis beginnt. Korrigiert das PIM einen Preis am selben Tag noch einmal, braucht der Key einen Zeitpunkt statt eines Datums oder eine Versionsnummer. Ob das vorkommt, weiss der Data Steward für die Artikeldaten. Das Team fragt ihn, bevor es RELY setzt.

### C: Lager

Heute liegt jeder Artikel in genau einem Verteilzentrum, deshalb ist lager_id überflüssig. Der Vorschlag ist ein Super Key, Candidate Key ist (artikel_id, datum).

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

Ob das so bleibt, steht nicht in den Daten. Darf ein Artikel künftig in mehreren Verteilzentren liegen, wird der Vorschlag zum Key, und BESTAND verbindet Artikel und Lager als n:m-Beziehung. Wer jetzt (artikel_id, datum) wählt, muss das Modell dann ändern. Die Frage geht deshalb an die Logistik.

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

### D: Altsystem

Hier hilft auch ein Key aus allen Spalten nicht, denn 4'989 Zeilen sind vollständige Kopien. Lässt man die Kopien weg, kommen immer noch 4'842 Kombinationen von Rechnung und Artikel mehrfach vor. Rechnung 536381 zeigt so einen Fall: derselbe Artikel einmal mit Menge 1 und einmal mit Menge 3.

Ob zwei gleiche Zeilen zwei Positionen sind oder eine doppelt erfasste, kann nur der Data Owner des Altsystems sagen. Bis dahin bleiben alle Zeilen erhalten und werden über (quelldatei, zeilennummer) identifiziert.

### RELY auf einem verletzten Key

Mit RELY nimmt Snowflake an, dass kunde_id eindeutig ist, und darf zum Beispiel einen Join weglassen. Bei 39 doppelten Nummern hängt das Resultat dann davon ab, ob der Optimizer das tut. Eine Fehlermeldung erscheint nicht. Die Eindeutigkeit wird deshalb in der Pipeline geprüft, auch wenn ein Key deklariert ist.

</details>
