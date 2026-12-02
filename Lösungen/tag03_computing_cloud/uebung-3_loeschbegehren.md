# Löschbegehren umsetzen

Aufgabe: [tag03_computing_cloud/uebung-3_loeschbegehren.md](../../tag03_computing_cloud/uebung-3_loeschbegehren.md)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Ein Objekt im Object Storage lässt sich nicht teilweise ändern.
«Zurückschreiben» heisst, ein neues Objekt abzulegen. Was geschieht mit dem
alten, wenn die Versionierung eingeschaltet ist? Und was sieht ein Leser,
solange erst ein Teil der 17 Dateien neu geschrieben ist?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Ein Table Format ändert nie eine Datei. Es schreibt neue Dateien und hält im
Transaction Log fest, welche Dateien zu welcher Version gehören. Alte Versionen
bleiben für Time Travel erhalten, bis sie ausdrücklich entfernt werden.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

- Variante A: Eine Query während des Skripts sieht einen Mischstand aus alten
  und neuen Dateien. Nach dem Skript liegen die alten Objektversionen mit den
  Daten des Kunden weiterhin im Object Storage.
- Variante B: Reihenfolge b, d, e, a, f. Gestrichen wird c, weil sich eine
  Parquet-Datei nicht an Ort und Stelle ändern lässt. Bestätigen kann das
  Datenteam die Löschung in Silver erst nach `VACUUM`, nicht schon nach dem
  Commit. Dem Kunden bestätigt die Datenschutzberaterin die Löschung erst, wenn
  auch Bronze, Gold und die Backups bereinigt sind.
- Widerspruch: Die gesetzliche Pflicht geht vor. Das Prinzip erhält eine
  dokumentierte Ausnahme, festgehalten als ADR, und jede solche Änderung wird
  protokolliert.

### Begründung

#### 1. Variante A

- Um 82 Zeilen zu entfernen, schreibt das Skript 17 Dateien mit zusammen 336'023
  Zeilen neu, rund 10 MB, grösstenteils gepackt. Gepackte Dateien müssen dafür
  ganz entpackt und neu gepackt werden.
- Eine Query während des Skripts sieht einen Mischstand: einige Dateien schon
  ohne den Kunden, andere noch mit ihm. Über 17 Dateien gibt es keinen
  gemeinsamen Wechsel auf einen Schlag. Bricht das Skript ab, bleibt der
  Mischstand bestehen.
- Mit Versionierung bleibt jede alte Objektversion erhalten, also auch die Daten
  des Kunden. Gelöscht ist erst, wenn auch diese Versionen entfernt sind.

#### 2. Variante B

1. **b**: Log und Statistiken zeigen, welche Dateien den Kunden enthalten
   können. Nur diese werden angefasst.
2. **d**: Neue Dateien ohne die Zeilen des Kunden schreiben. Die alten bleiben
   vorerst liegen.
3. **e**: Ein Commit im Log macht die neue Version für alle Leser auf einen
   Schlag gültig. Bricht der Lauf vorher ab, sehen alle weiterhin die alte
   Version.
4. **a**: Über Time Travel sind die Daten noch abrufbar, bis die alten Dateien
   nach Ablauf der Frist mit `VACUUM` entfernt sind. Erst danach ist die
   Löschung in Silver vollständig.
5. **f**: Erst jetzt stimmt die Bestätigung an die Datenschutzberaterin. Das
   Datenteam hält fest, wann welche Version gelöscht wurde.

Gestrichen wird c. Parquet-Dateien werden nie an Ort und Stelle geändert: Die
Daten liegen spaltenweise kodiert und komprimiert, und der Footer verweist auf
feste Positionen. Zudem lässt der Object Storage nicht zu, ein Objekt teilweise
zu ändern.

#### 3. Widerspruch zum Prinzip

Hier stossen das eigene Architekturprinzip und eine gesetzliche Pflicht
zusammen. Die Pflicht geht vor. Die Lösung ist eine dokumentierte Ausnahme,
festgehalten als ADR:

- Das Prinzip erhält eine Ausnahme: Gelieferte Dateien werden nur neu
  geschrieben, um eine Löschpflicht zu erfüllen.
- Jede solche Änderung wird protokolliert: wer, wann, welche Datei, welche
  Zeilen, Prüfsumme vorher und nachher.
- Ergänzend: Bronze nur so lange aufbewahren wie nötig. Für grosse Bestände gibt
  es eine Alternative: Personendaten je Kunde verschlüsselt ablegen und beim
  Löschbegehren den Key vernichten.

### Typische Denkfehler

- Nur in Silver löschen. Bronze, Gold, Exporte und Backups enthalten dieselben
  Personendaten.
- Die Löschung nach dem Commit bestätigen. Solange alte Dateien und
  Objektversionen existieren, sind die Daten noch da.
- Annehmen, eine Zeile lasse sich in einer Datei einfach überschreiben.

</details>
