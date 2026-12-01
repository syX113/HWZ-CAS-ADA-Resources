# ADR-Entwürfe vergleichen

<details>
<summary>Tipp 1</summary>

Ein ADR soll in zwei Jahren erklären, warum so entschieden wurde. Fragen
Sie bei jedem Teil: Könnte die Nachfolgerin prüfen, ob die Gründe noch
gelten? Bei Entwurf B: Lesen Sie die Konsequenzen und fragen Sie, zu welcher
Option sie passen.

</details>

<details>
<summary>Tipp 2</summary>

CSV kennt keine Spalten, die einzeln gelesen werden können, keine Row
Groups, keine Statistiken und keine Transaktionen. Zu Entwurf A: Was folgt
aus 358.9 MB für die Frage, ob es 20 Rechner braucht?

</details>

<details>
<summary>Lösung</summary>

**1. Nützlicher ist Entwurf B, nach Korrektur der Entscheidung**

| Teil | Entwurf A | Entwurf B |
|---|---|---|
| Kontext | «modern» ist kein prüfbarer Grund; keine Mengen, keine Anforderungen | Mengen, Lesemuster, Korrekturen, Löschbegehren, Teamgrösse: prüfbar |
| Optionen | nur eine, also keine Wahl | vier echte Optionen |
| Entscheidung | begründet mit Parallelität, die niemand braucht | widerspricht den eigenen Konsequenzen |
| Konsequenzen | «keine»; jede Entscheidung hat welche | beschreiben eine andere Option |

Eine Nachfolgerin kann bei B prüfen, ob der Kontext noch gilt, etwa wenn
das Team wächst oder die Löschbegehren wegfallen. Bei A kann sie das nicht.

**2. Widerspruch in Entwurf B**

Die Entscheidung lautet CSV mit gzip, die Konsequenzen beschreiben Option 3.
CSV wird immer ganz gelesen, hat keine Row Groups und keine Statistiken,
gzip ist nicht splittbar. Eine Zeile zu löschen heisst bei CSV, die ganze
Datei neu zu schreiben, ohne Transaktion.

**3. Begründung von Entwurf A**

Splittbarkeit erlaubt paralleles Lesen, begründet aber keinen Cluster. Alle
Lieferungen 2025 sind entpackt 358.9 MB gross und passen in den
Arbeitsspeicher einer Maschine. Bei zwei Personen ist Hochskalieren die
erste Antwort; 20 Rechner brächten Koordination und Betrieb ohne Nutzen.
Die guten Gründe für Parquet mit Table Format stehen im Kontext von B:
spaltenweises Lesen, Statistiken, Korrekturen und Löschbegehren.

**4. Neue Entscheidung und Konsequenzen für Entwurf B**

```
Entscheidung  Option 3: Parquet mit Table Format (Delta Lake).

Konsequenzen  Abfragen lesen nur benötigte Spalten und überspringen Row
              Groups anhand der Statistiken.
              Korrekturen und Löschbegehren als Transaktion je Tabelle;
              Leser sehen nie einen Zwischenstand.
              Time Travel macht frühere Stände nachvollziehbar.
              Aufbewahrung und VACUUM sind festzulegen, sonst bleiben
              gelöschte Kundendaten in alten Dateien.
              Jedes Werkzeug muss das Table Format lesen können.
              Kleine Dateien regelmässig zusammenfassen.
              Originale bleiben in Bronze als CSV und JSON Lines.
              Bindung an einen Anbieter gering, weil das Format offen ist.
              Option 4 hätte eine Bindung auf der Datenebene erzeugt.
```

**Typische Denkfehler**

- Den kürzeren Entwurf für den klareren halten. Kürze ohne Kontext ist
  nicht prüfbar.
- Entwurf A für gut halten, weil er das passende Format wählt. Seine
  Begründung trägt nicht.
- Konsequenzen nur als Vorteile schreiben. Aufbewahrung, VACUUM und
  Werkzeugwahl sind die Punkte, an denen der Betrieb später hängt.

</details>
