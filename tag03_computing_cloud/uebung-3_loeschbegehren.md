# Löschbegehren umsetzen

| Format | Richtzeit | Sozialform |
|---|---|---|
| Fall mit Entscheidung, Reihenfolge | 15 Minuten (10 zu zweit, 5 Auswertung) | zu zweit |

## Ausgangslage

Kunde K099502 verlangt, dass seine Personendaten gelöscht werden. Die
Datenschutzberaterin fragt das Datenteam, wo seine Daten überall liegen und wie
die Löschung technisch abläuft. Aufbewahrungspflichten für Buchungsbelege
bleiben in dieser Aufgabe ausgeklammert.

## Material

### Fundstellen in Bronze

Bronze enthält die Dateien wie geliefert.

| Quelle | Dateien | Zeilen des Kunden | Zeilen gesamt | Grösse KB |
|---|---:|---:|---:|---:|
| CRM-Abzüge, gzip | 3 | 3 | 262'878 | 6'698 |
| Bestellung, Tagesdateien | 4 | 4 | 685 | 39 |
| Bestellposition, Tagesdateien | 4 | 7 | 970 | 35 |
| Retouren | 1 | 1 | 8'581 | 499 |
| Web-Events, Micro-Batches, gzip | 5 | 67 | 62'909 | 2'724 |
| Total | 17 | 82 | 336'023 | 9'995 |

Zeilen gesamt und Grösse gelten für die Dateien, in denen der Kunde vorkommt.
1 KB = 1'000 Byte. Objekte im Object Storage werden immer als Ganzes
geschrieben.

### Variante A

Ein Skript liest jede betroffene Datei in Bronze und Silver, entfernt die Zeilen
des Kunden und schreibt die Datei unter demselben Namen zurück. Im Object
Storage ist die Versionierung eingeschaltet.

### Variante B

Silver wird als Tabelle in einem Table Format geführt, mit Parquet-Dateien und
Transaction Log. Die Löschung läuft dort als Befehl `DELETE` auf der Tabelle.
Bronze wird gesondert behandelt.

## Aufgabe

1. Variante A: Was sieht eine Query, die läuft, während das Skript arbeitet? Was
   bleibt nach dem Skript im Object Storage zurück?
2. Variante B: Bringen Sie die Schritte in eine sinnvolle Reihenfolge. Ein
   Schritt ist technisch nicht möglich. Streichen Sie ihn und begründen Sie.
   - (a) alte Dateien nach Ablauf der Aufbewahrungsfrist physisch entfernen
     (`VACUUM`)
   - (b) die betroffenen Parquet-Dateien bestimmen, über Log und Statistiken
   - (c) die Zeile des Kunden in der Parquet-Datei an Ort und Stelle
     überschreiben
   - (d) die betroffenen Dateien ohne die Zeilen des Kunden neu schreiben
   - (e) im Transaction Log eine neue Version eintragen, die auf die neuen
     Dateien zeigt
   - (f) die Löschung in Bronze, in Gold und in Backups nachziehen und
     protokollieren
3. Das Datenteam hat als Prinzip beschlossen: «Gelieferte Dateien werden nie
   verändert.» Wie lösen Sie den Widerspruch zum Löschbegehren?

## Ergebnis

Zwei bis drei Sätze zu Variante A, die geordnete Schrittfolge mit dem
gestrichenen Schritt, ein Vorschlag zum Widerspruch.

> [!TIP]
> Tipps und Lösung: [Lösungen/tag03_computing_cloud/uebung-3_loeschbegehren.md](../Lösungen/tag03_computing_cloud/uebung-3_loeschbegehren.md)
