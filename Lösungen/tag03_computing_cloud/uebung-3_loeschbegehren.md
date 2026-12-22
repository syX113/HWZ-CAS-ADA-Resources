# Löschbegehren umsetzen

Aufgabe: [tag03_computing_cloud/uebung-3_loeschbegehren.md](../../tag03_computing_cloud/uebung-3_loeschbegehren.md)

<details>
<summary><strong>Tipp 1</strong></summary>

Ein Objekt im Object Storage lässt sich nicht teilweise ändern.
«Zurückschreiben» heisst, ein neues Objekt abzulegen. Was geschieht mit dem
alten, wenn die Versionierung eingeschaltet ist? Und was sieht ein Leser,
solange erst ein Teil der 17 Dateien neu geschrieben ist?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Ein Table Format ändert nie eine Datei. Es schreibt neue Dateien und hält im
Transaction Log fest, welche Dateien zu welcher Version gehören. Alte Versionen
bleiben für Time Travel erhalten, bis sie ausdrücklich entfernt werden.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### 1. Die zwei Probleme von Variante A

Eine Query, die während des Skripts läuft, sieht einen Mischstand: Einige Dateien
sind schon ohne den Kunden, andere enthalten ihn noch. Für 17 Dateien gibt es
keinen gemeinsamen Wechsel auf einen Schlag, und bricht das Skript ab, bleibt der
Mischstand bestehen.

Nach dem Skript sind die Daten des Kunden immer noch da. Mit eingeschalteter
Versionierung bleibt jede alte Objektversion erhalten, gelöscht ist der Kunde erst,
wenn auch diese Versionen entfernt sind.

Aufwendig ist die Variante ausserdem. Um 82 Zeilen zu entfernen, schreibt das
Skript 17 Dateien mit zusammen 336'023 Zeilen neu, rund 10 MB. Gepackte Dateien
muss es dafür ganz entpacken und neu packen.

### 2. Reihenfolge in Variante B: b, d, e, a, f

1. **b**: Log und Statistiken zeigen, welche Dateien den Kunden enthalten können.
   Nur diese werden angefasst.
2. **d**: Diese Dateien werden ohne die Zeilen des Kunden neu geschrieben. Die
   alten bleiben vorerst liegen.
3. **e**: Der Commit im Log macht die neue Version für alle Leser auf einen Schlag
   gültig. Bricht der Lauf vorher ab, sehen alle weiterhin die alte Version.
4. **a**: Bis hier sind die Daten über Time Travel noch abrufbar. Erst wenn
   `VACUUM` die alten Dateien nach Ablauf der Frist entfernt hat, ist der Kunde in
   Silver gelöscht.
5. **f**: Jetzt stimmt die Bestätigung an die Datenschutzberaterin. Das Datenteam
   hält fest, wann welche Version gelöscht wurde.

Gestrichen wird c. In einer Parquet-Datei liegen die Daten spaltenweise kodiert und
komprimiert, und der Footer verweist auf feste Positionen; eine einzelne Zeile
lässt sich darin nicht überschreiben. Auch der Object Storage lässt nicht zu, ein
Objekt teilweise zu ändern.

Dem Kunden bestätigt die Datenschutzberaterin die Löschung erst, wenn auch Bronze,
Gold, Exporte und Backups bereinigt sind. Dort liegen dieselben Personendaten.

### 3. Prinzip und Löschbegehren

Die gesetzliche Pflicht geht dem eigenen Architekturprinzip vor. Das Prinzip
erhält deshalb eine Ausnahme, festgehalten als ADR: Gelieferte Dateien werden nur
neu geschrieben, um eine Löschpflicht zu erfüllen. Protokolliert wird jede solche
Änderung mit Person, Zeitpunkt, Datei, betroffenen Zeilen und Prüfsumme vorher und
nachher.

Daneben hilft es, Bronze nur so lange aufzubewahren wie nötig. Für grosse Bestände
gibt es eine Alternative: Personendaten werden je Kunde verschlüsselt abgelegt, und
bei einem Löschbegehren wird der Key vernichtet.

</details>
