# ADR-Entwürfe vergleichen

Aufgabe: [tag03_computing_cloud/uebung-4_adr-entwuerfe-vergleichen.md](../../tag03_computing_cloud/uebung-4_adr-entwuerfe-vergleichen.md)

<details>
<summary><strong>Tipp 1</strong></summary>

Ein ADR soll in zwei Jahren erklären, warum so entschieden wurde. Fragen Sie bei
jedem Teil: Könnte die Nachfolgerin prüfen, ob die Gründe noch gelten? Lesen Sie
bei Entwurf A die Konsequenzen und überlegen Sie, zu welcher Option sie passen.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

CSV kennt keine Spalten, die einzeln gelesen werden können, keine Row Groups,
keine Statistiken und keine Transaktionen. Zu Entwurf B: Was folgt aus 358.9 MB
für die Frage, ob es 20 Rechner braucht?

</details>

<details>
<summary><strong>Lösung</strong></summary>

### 1. Welcher Entwurf ist nützlicher?

Entwurf A, sobald seine Entscheidung korrigiert ist.

| Teil | Entwurf A | Entwurf B |
|---|---|---|
| Kontext | Mengen, Lesemuster, Korrekturen, Löschbegehren und Teamgrösse; alles prüfbar | «modern» ist kein prüfbarer Grund; Mengen und Anforderungen fehlen |
| Optionen | vier echte Optionen | nur eine, also keine Wahl |
| Entscheidung | widerspricht den eigenen Konsequenzen | begründet mit Parallelität, die niemand braucht |
| Konsequenzen | beschreiben eine andere Option | «keine», obwohl jede Entscheidung welche hat |

Wächst das Team oder fallen die Löschbegehren weg, sieht die Nachfolgerin bei
Entwurf A sofort, welcher Grund nicht mehr gilt. Entwurf B gibt ihr dafür nichts in
die Hand, auch wenn er am Ende das passende Format wählt.

### 2. Der Widerspruch in Entwurf A

Entschieden wird für CSV mit gzip, die Konsequenzen beschreiben aber Option 3. CSV
wird immer ganz gelesen, hat keine Row Groups und keine Statistiken, und gzip ist
nicht splittbar. Wer in CSV eine Zeile löschen will, schreibt die ganze Datei neu,
ohne Transaktion.

### 3. Die Begründung von Entwurf B

Dass Parquet splittbar ist, erlaubt paralleles Lesen. Einen Cluster begründet das
noch nicht: Alle Lieferungen 2025 zusammen sind entpackt 358.9 MB gross und passen
in das Memory einer Maschine. Für ein Team von zwei Personen brächten 20 Rechner
nur Koordination und Betrieb. Reicht die Maschine einmal nicht mehr, ist eine
grössere der nächste Schritt (Scale-up).

Die guten Gründe für Parquet mit Table Format stehen im Kontext von Entwurf A:
spaltenweises Lesen, Statistiken, Korrekturen und Löschbegehren.

### 4. Entscheidung und Konsequenzen von Entwurf A, neu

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

Achten Sie darauf, dass auch der Aufwand in den Konsequenzen steht. Aufbewahrung,
`VACUUM` und die Wahl der Werkzeuge beschäftigen später den Betrieb.

</details>
