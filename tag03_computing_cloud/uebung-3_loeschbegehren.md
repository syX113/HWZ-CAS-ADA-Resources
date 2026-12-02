# Löschbegehren umsetzen

Zu zweit, 10 Minuten, danach 5 Minuten im Plenum.

## Ausgangslage

Kunde K099502 verlangt, dass seine Personendaten gelöscht werden. Die
Datenschutzberaterin will vom Datenteam wissen, wo seine Daten überall liegen,
wie die Löschung technisch abläuft und ab wann sie dem Kunden die Löschung
bestätigen kann. Aufbewahrungspflichten für Buchungsbelege lassen Sie in dieser
Aufgabe beiseite.

## Unterlagen

### Fundstellen in Bronze

Bronze enthält die Dateien so, wie sie geliefert wurden.

| Quelle | Dateien | Zeilen des Kunden | Zeilen gesamt | Grösse KB |
|---|---:|---:|---:|---:|
| CRM-Abzüge, gzip | 3 | 3 | 262'878 | 6'698 |
| Bestellung, Tagesdateien | 4 | 4 | 685 | 39 |
| Bestellposition, Tagesdateien | 4 | 7 | 970 | 35 |
| Retouren | 1 | 1 | 8'581 | 499 |
| Web-Events, Micro-Batches, gzip | 5 | 67 | 62'909 | 2'724 |
| Total | 17 | 82 | 336'023 | 9'995 |

Zeilen gesamt und Grösse gelten für die Dateien, in denen der Kunde vorkommt. 1
KB = 1'000 Byte. Objekte im Object Storage werden immer als Ganzes geschrieben.

### Variante A

Ein Skript liest jede betroffene Datei in Bronze und Silver, entfernt die Zeilen
des Kunden und schreibt die Datei unter demselben Namen zurück. Im Object
Storage ist die Versionierung eingeschaltet.

### Variante B

Silver wird als Tabelle in einem Table Format geführt, mit Parquet-Dateien und
Transaction Log. Gelöscht wird dort mit einem `DELETE` auf der Tabelle. Bronze
behandelt das Team getrennt davon (Frage 3).

## Aufgabe

1. Variante A hat zwei Probleme. Was sieht eine Query, die läuft, während das
   Skript arbeitet? Und was bleibt nach dem Skript im Object Storage zurück?
2. Bringen Sie die Schritte von Variante B für Silver in eine sinnvolle
   Reihenfolge. Ein Schritt ist technisch nicht möglich. Streichen Sie ihn und
   begründen Sie, warum.
   - (a) alte Dateien nach Ablauf der Aufbewahrungsfrist physisch entfernen
     (`VACUUM`)
   - (b) die betroffenen Parquet-Dateien über Log und Statistiken bestimmen
   - (c) die Zeilen des Kunden in der Parquet-Datei an Ort und Stelle
     überschreiben
   - (d) die betroffenen Dateien ohne die Zeilen des Kunden neu schreiben
   - (e) im Transaction Log eine neue Version eintragen, die auf die neuen
     Dateien zeigt
   - (f) der Datenschutzberaterin bestätigen, dass die Daten in Silver gelöscht
     sind
3. Das Datenteam hat als Prinzip beschlossen: «Gelieferte Dateien werden nie
   verändert.» Wie lösen Sie den Widerspruch zum Löschbegehren in Bronze?

> [!TIP]
> Tipps und Lösung: [Lösungen/tag03_computing_cloud/uebung-3_loeschbegehren.md](../Lösungen/tag03_computing_cloud/uebung-3_loeschbegehren.md)
