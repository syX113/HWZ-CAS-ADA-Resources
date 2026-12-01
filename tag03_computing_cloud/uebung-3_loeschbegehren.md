# Löschbegehren umsetzen

Fall mit Entscheidung, Reihenfolge · 15 Minuten (10 zu zweit, 5 Auswertung)

## Situation

Kunde K099502 verlangt, dass seine Personendaten gelöscht werden. Die
Datenschutzberaterin fragt das Datenteam, wo seine Daten überall liegen und
wie die Löschung technisch abläuft. Aufbewahrungspflichten für
Buchungsbelege bleiben in dieser Aufgabe ausgeklammert.

## Fundstellen in Bronze (Dateien wie geliefert)

| Quelle | Dateien | Zeilen des Kunden | Zeilen in diesen Dateien | Grösse der Dateien |
|---|---:|---:|---:|---:|
| CRM-Abzüge, gzip | 3 | 3 | 262'878 | 6'698 KB |
| Bestellung, Tagesdateien | 4 | 4 | 685 | 39 KB |
| Bestellposition, Tagesdateien | 4 | 7 | 970 | 35 KB |
| Retouren | 1 | 1 | 8'581 | 499 KB |
| Web-Ereignisse, Mikro-Batches, gzip | 5 | 67 | 62'909 | 2'724 KB |
| Total | 17 | 82 | 336'023 | 9'995 KB |

1 KB = 1'000 Byte. Objekte im Object Storage werden immer als Ganzes
geschrieben.

## Zwei Vorschläge

**Variante A:** Ein Skript liest jede betroffene Datei in Bronze und Silber,
entfernt die Zeilen des Kunden und schreibt die Datei unter demselben Namen
zurück. Im Object Storage ist die Versionierung eingeschaltet.

**Variante B:** Silber wird als Tabelle in einem Table Format geführt
(Parquet-Dateien und Transaction Log). Die Löschung läuft dort als Befehl
`DELETE` auf der Tabelle. Bronze wird gesondert behandelt.

## Ihre Aufgabe

1. Variante A: Was sieht eine Abfrage, die läuft, während das Skript
   arbeitet? Was bleibt nach dem Skript im Object Storage zurück?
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
   - (f) die Löschung in Bronze, in Gold und in Sicherungen nachziehen und
     protokollieren
3. Das Datenteam hat als Prinzip beschlossen: «Gelieferte Dateien werden nie
   verändert.» Wie lösen Sie den Widerspruch zum Löschbegehren?

## Ergebnis

Zwei bis drei Sätze zu Variante A, die geordnete Schrittfolge mit dem
gestrichenen Schritt, ein Vorschlag zum Widerspruch.
