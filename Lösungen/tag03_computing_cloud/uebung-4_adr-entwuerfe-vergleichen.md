# ADR-Entwürfe vergleichen

Aufgabe: [tag03_computing_cloud/uebung-4_adr-entwuerfe-vergleichen.md](../../tag03_computing_cloud/uebung-4_adr-entwuerfe-vergleichen.md)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Ein ADR soll in zwei Jahren erklären, warum so entschieden wurde. Fragen Sie bei
jedem Teil: Könnte die Nachfolgerin prüfen, ob die Gründe noch gelten? Bei
Entwurf A: Lesen Sie die Konsequenzen und fragen Sie, zu welcher Option sie
passen.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

CSV kennt keine Spalten, die einzeln gelesen werden können, keine Row Groups,
keine Statistiken und keine Transaktionen. Zu Entwurf B: Was folgt aus 358.9 MB
für die Frage, ob es 20 Rechner braucht?

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

- Nützlicher ist Entwurf A, sobald die Entscheidung korrigiert ist. Sein Kontext
  lässt sich prüfen, und seine Optionen sind echt.
- Entwurf A entscheidet sich für CSV mit gzip, beschreibt in den Konsequenzen
  aber Option 3.
- Entwurf B begründet Parquet mit Parallelität, die bei 358.9 MB niemand
  braucht.
- Neue Entscheidung für A: Option 3, Parquet mit Table Format, mit Vor- und
  Nachteilen in den Konsequenzen.

### Begründung

#### 1. Vergleich an den vier Teilen eines ADR

| Teil | Entwurf A | Entwurf B |
|---|---|---|
| Kontext | Mengen, Lesemuster, Korrekturen, Löschbegehren, Teamgrösse: prüfbar | «modern» ist kein prüfbarer Grund; keine Mengen, keine Anforderungen |
| Optionen | vier echte Optionen | nur eine, also keine Wahl |
| Entscheidung | widerspricht den eigenen Konsequenzen | begründet mit Parallelität, die niemand braucht |
| Konsequenzen | beschreiben eine andere Option | «keine»; jede Entscheidung hat welche |

Bei Entwurf A kann eine Nachfolgerin prüfen, ob der Kontext noch gilt, etwa wenn
das Team wächst oder die Löschbegehren wegfallen. Bei Entwurf B kann sie das
nicht.

#### 2. Widerspruch in Entwurf A

Die Entscheidung lautet CSV mit gzip, die Konsequenzen beschreiben Option 3. CSV
wird immer ganz gelesen, hat keine Row Groups und keine Statistiken, und gzip
ist nicht splittbar. Eine Zeile zu löschen heisst bei CSV, die ganze Datei neu
zu schreiben, ohne Transaktion.

#### 3. Begründung von Entwurf B

Splittbarkeit erlaubt paralleles Lesen, begründet aber keinen Cluster. Alle
Lieferungen 2025 sind entpackt 358.9 MB gross und passen in das Memory einer
Maschine. Bei zwei Personen ist Scale-up die erste Antwort; 20 Rechner brächten
Koordination und Betrieb ohne Nutzen. Die guten Gründe für Parquet mit Table
Format stehen im Kontext von Entwurf A: spaltenweises Lesen, Statistiken,
Korrekturen und Löschbegehren.

#### 4. Neue Entscheidung und Konsequenzen für Entwurf A

```text
Entscheidung  Option 3: Parquet mit Table Format (Delta Lake).

Konsequenzen  Queries lesen nur benötigte Spalten und überspringen Row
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
              Option 4 hätte eine Bindung auf der Ebene der Daten erzeugt.
```

### Typische Denkfehler

- Den kürzeren Entwurf für den klareren halten. Ohne Kontext lässt sich ein
  kurzer Entwurf nicht prüfen.
- Entwurf B für gut halten, weil er das passende Format wählt. Seine Begründung
  stimmt nicht.
- Konsequenzen nur als Vorteile schreiben. Aufbewahrung, VACUUM und Werkzeugwahl
  sind die Punkte, an denen später der Betrieb hängt.

</details>
