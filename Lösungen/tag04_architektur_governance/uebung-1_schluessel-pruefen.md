# Schlüssel prüfen

<details>
<summary>Tipp 1</summary>

Ein Schlüssel muss eindeutig und minimal sein. Prüfen Sie beides getrennt. Fragen Sie bei jeder Abweichung: Ist das ein Fehler der Lieferung, oder bildet der Vorschlag einen Sachverhalt nicht ab?

</details>

<details>
<summary>Tipp 2</summary>

Der Raw Layer speichert, was geliefert wurde, Dubletten eingeschlossen. Jede gelieferte Zeile lässt sich dort über die Ladefelder eindeutig benennen: aus welcher Datei und welche Zeile darin. Der Core Layer enthält den bereinigten Stand; dort gilt der fachliche Schlüssel.

</details>

<details>
<summary>Lösung</summary>

| Bestand | Hält? | Raw Layer | Core Layer | Offene Frage, zuständig |
|---|---|---|---|---|
| A CRM | nein, 94'082 Zeilen, 94'043 Nummern | (quelldatei, zeilennummer) | kunde_id nach Entfernen der 39 Dubletten; mit Historie zusätzlich ein Surrogate Key je Version | Warum liefert das CRM Doppelzeilen? CRM-Team |
| B Altsystem | nein, und auch ganze Zeilen sind nicht eindeutig | (quelldatei, zeilennummer) | kein fachlicher Schlüssel ohne Positionsnummer | Sind die 4'989 Kopien Doppelerfassungen oder zwei gleiche Positionen derselben Rechnung? Data Owner des Altsystems |
| C Lager | eindeutig, aber nicht minimal | Vorschlag möglich | Schlüsselkandidat (artikel_id, datum); der Vorschlag ist Superschlüssel | Liegt ein Artikel per Regel in einem Verteilzentrum oder nur heute? Logistik |
| D Web | nein, 1'500 Nummern doppelt | (quelldatei, zeilennummer) | event_id nach Deduplizierung | keine; Nachlieferungen sind bekanntes Verhalten der Quelle |

### Begründungen

**A.** Die 39 Dubletten sind derselbe Kunde zweimal. Im Raw Layer bleiben sie stehen, weil er unverändert aufnimmt, was geliefert wurde. Im Core Layer werden sie entfernt; dann ist kunde_id eindeutig und Business Key. Wer die Historie über die drei Abzüge führt, braucht je Version einen eigenen Schlüssel, weil kunde_id dort mehrfach vorkommt.

**B.** Die Kombination aus Rechnung und Artikel ist auch ohne die Kopien nicht eindeutig: 4'842 Kombinationen kommen weiterhin mehrfach vor. Rechnung 536381 zeigt, warum: derselbe Artikel zweimal, mit Menge 1 und 3. Ob zwei Zeilen zwei Positionen sind oder eine doppelt erfasste, entscheidet der Fachbereich, nicht die Technik. Bis dahin bleiben alle Zeilen erhalten.

**C.** Der Vorschlag ist eindeutig, aber lager_id ist überflüssig, solange jeder Artikel in genau einem Verteilzentrum liegt. Daten zeigen nur den heutigen Zustand. Legt die Logistik fest, dass ein Artikel in mehreren Verteilzentren liegen darf, wird der Vorschlag zum Schlüssel, und BESTAND ist eine n:m-Beziehung zwischen Artikel und Lager. Wer heute (artikel_id, datum) wählt, muss das Modell dann ändern.

**D.** Die 1'500 Kopien sind identisch und je einmal nachgeliefert. Deduplizieren gehört in den Core Layer, nicht in den Raw Layer.

### RELY bei einem verletzten Schlüssel

Mit RELY darf Snowflake annehmen, dass kunde_id eindeutig ist, und zum Beispiel einen Join weglassen. Bei 39 doppelten Nummern hängt das Ergebnis dann davon ab, ob der Optimierer den Join weglässt oder nicht. Es gibt keine Fehlermeldung. Ein deklarierter, aber verletzter Schlüssel ist riskanter als keiner. Eindeutigkeit wird deshalb in der Verarbeitungsstrecke geprüft, auch wenn ein Schlüssel deklariert ist.

### Typische Denkfehler

- Den Schlüssel nur aus den Daten ablesen (C). Die Daten zeigen den heutigen Stand. Ob lager_id zum Schlüssel gehört, hängt von der Regel der Logistik ab.
- Dubletten im Raw Layer löschen. Dann lässt sich später nicht mehr zeigen, was die Quelle geliefert hat.
- Bei B einen Schlüssel aus allen Spalten bilden. Auch der ist wegen der 4'989 Kopien nicht eindeutig.

</details>
