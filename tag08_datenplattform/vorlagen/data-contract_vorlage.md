# Vorlage: Data Contract je Dimension

Der Data Contract hält fest, worauf sich andere Teams verlassen dürfen: Grain,
Keys, Attribute mit Historisierung, Platzhalter, Zusagen und Version. Die
fünf Governance-Angaben im Kommentar der Tabelle sind die Kurzfassung des
Data Contracts und müssen mit ihm übereinstimmen.

Ablage: `vertraege/<objekt>.yml` im Workspace des Teams.

```yaml
# Data Contract im Kursformat, an ODCS angelehnt, aber kein ODCS-Dokument
object: mart.dim_...                 # Schema und Tabelle
contract_version: "1.0"              # erste Stelle: Breaking Change, zweite: Non-breaking Change
status: aktiv                        # Entwurf, aktiv, abgekündigt

# die fünf Governance-Angaben, ausführlich
owner: Team ...                      # Team und Ansprechperson
classification: ...                  # öffentlich, intern, vertraulich, streng vertraulich
source_lineage: [core.... ]          # Objekte, aus denen die Tabelle entsteht
freshness_slo: ...                   # z. B. verfügbar bis 07.00 des Folgetags

grain: eine Zeile je ...
keys:
  surrogate: ..._sid                 # NUMBER aus mart.seq_..., stabil über Ladeläufe
  business: ..._id                   # Format, z. B. A und fünf Ziffern
placeholders:
  - {sid: -1, business: "UNBEKANNT", meaning: unbekannt}
validity:                            # nur bei Type 2
  from: gueltig_ab
  to: gueltig_bis                    # halboffen, offenes Ende 9999-12-31
attributes:
  - {name: ..., type: VARCHAR, scd: 1, description: ...}
  - {name: ..., type: NUMBER(10, 2), scd: 2, description: ...}
assertions:                          # Prüfungen, die vor jeder Übergabe 0 ergeben
  - Surrogate Key eindeutig
  - ...
control_value: ... Sätze, davon ... aktuell
commitments:                         # Zusagen, messbar
  freshness: ...
  completeness: ...
change_policy:
  compatible: ...                    # zweite Stelle steigt
  breaking: ...                      # erste Stelle steigt, Ankündigung und Parallelbetrieb
  notice_period: ...
```

## Bezug zum Standard

Der Open Data Contract Standard (ODCS) von Bitol beschreibt Data Contracts in
YAML und ist herstellerunabhängig. Eine Datei im Kursformat ist selbst kein
ODCS-Dokument: ODCS 3.2.0 verlangt `apiVersion`, `kind`, `id` und `version`
und lässt auf oberster Ebene keine anderen Felder zu. Die Kursfelder lassen
sich ihm aber zuordnen:

| Kursfeld | ODCS |
|---|---|
| `owner` | `team` mit `members` |
| `classification`, `source_lineage` | eigene Angaben in `customProperties` |
| `contract_version` | `version` |
| `freshness_slo`, `commitments` | `slaProperties` (Freshness als `latency`) |
| `grain`, `attributes`, `keys` | `schema` mit `properties` |
| `assertions` | `quality` am Schema-Objekt |

## Versionsregeln

ODCS schreibt keine Zählweise vor. Der Kurs folgt der Logik von Semantic
Versioning:

| Änderung | Beispiel | neue Version |
|---|---|---|
| Non-breaking Change | Attribut kommt hinzu, Wertebereich wird weiter | 1.0 wird 1.1 |
| Breaking Change | Attribut fällt weg, Typ ändert sich, Grain ändert sich, Key-Format ändert sich | 1.x wird 2.0 |

Ein Breaking Change wird angekündigt und läuft eine Frist lang parallel
zur alten Fassung. In dieser Frist passen alle, die die Dimension verwenden,
ihre Queries an.
