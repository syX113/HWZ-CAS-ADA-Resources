# Vorlage: Data Contract je Dimension

Der Vertrag hält fest, worauf sich andere Teams verlassen dürfen: Grain,
Schlüssel, Attribute mit Historisierung, Platzhalter, Zusagen und Version. Die
fünf Governance-Angaben im Kommentar der Tabelle sind die Kurzfassung des
Vertrags und müssen mit ihm übereinstimmen.

Ablage: `vertraege/<objekt>.yml` im Workspace des Teams.

```yaml
# Data Contract im Kursformat, eine vereinfachte Teilmenge von ODCS
object: mart.dim_...                 # Schema und Tabelle
contract_version: "1.0"              # erste Stelle brechend, zweite verträglich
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
YAML und ist herstellerunabhängig. Die Kursfelder lassen sich ihm zuordnen:

| Kursfeld | ODCS |
|---|---|
| `owner` | `team` mit `members` |
| `classification`, `source_lineage` | eigene Angaben in `customProperties` |
| `contract_version` | `version` |
| `freshness_slo`, `commitments` | `slaProperties` (Aktualität als `latency`) |
| `grain`, `attributes`, `keys` | `schema` mit `properties` |
| `assertions` | `quality` am Schema-Objekt |

## Versionsregeln

ODCS schreibt keine Zählweise vor. Der Kurs folgt der Logik von Semantic
Versioning:

| Änderung | Beispiel | neue Version |
|---|---|---|
| verträglich | Attribut kommt hinzu, Wertebereich wird weiter | 1.0 wird 1.1 |
| brechend | Attribut fällt weg, Typ ändert sich, Grain ändert sich, Schlüsselformat ändert sich | 1.x wird 2.0 |

Eine brechende Änderung wird angekündigt und läuft eine Frist lang parallel
zur alten Fassung. Ohne Frist ist die Versionsnummer eine Zahl ohne Folge.
