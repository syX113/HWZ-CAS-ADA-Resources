# Beschlüsse einordnen

Aufgabe: [tag03_computing_cloud/uebung-1_beschluesse-einordnen.md](../../tag03_computing_cloud/uebung-1_beschluesse-einordnen.md)

<details>
<summary><strong>Tipp 1</strong></summary>

Stellen Sie sich vor, ein Beschluss wird in zwei Jahren rückgängig gemacht. Was
müsste dann alles angepasst werden, und wer wäre betroffen? Je mehr Systeme und
Teams betroffen sind, desto grösser ist die Reichweite.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Ein Beschluss kann wichtig sein und trotzdem keine Architekturentscheidung. Eine
fachliche Definition etwa wirkt auf alle Berichte, legt aber keine Struktur fest.

Für den ADR sind die Optionen die möglichen Arten, den Bestand auf Dateien
aufzuteilen. Prüfen Sie jede an den drei häufigen Fragen der Logistik.

</details>

<details>
<summary><strong>Lösung</strong></summary>

| Nr. | Architekturentscheidung | Reichweite | richtige Stelle |
|---:|---|---|---|
| 1 | ja | Solution | ja |
| 2 | nein | | ja |
| 3 | ja | Enterprise | ja |
| 4 | ja | Enterprise | nein, Geschäftsleitung oder Architekturboard |
| 5 | ja, als Architekturprinzip | Domäne Datenplattform | ja |
| 6 | nein, fachliche Definition | | nein, Leitung Finanzen |

### Architekturentscheidung und Reichweite

- Beschluss 1: Ladeläufe und Queries des Lagerbestands hängen an der Ablage. Wer
  sie ändert, muss 1'782'501 Zeilen neu ablegen und alle Leser anpassen.
  Betroffen ist aber nur die Datenplattform als System, deshalb Solution.
- Beschluss 2: Farben lassen sich jederzeit mit wenig Aufwand ändern, und keine
  Struktur hängt daran.
- Beschluss 3: Er gilt für alle Systeme mit Kundendaten und bestimmt Verträge,
  Anbieter und Standort der Daten. Ihn rückgängig zu machen, hiesse umziehen und
  neu verhandeln.
- Beschluss 4: Alle Systeme, Schnittstellen und Berichte hängen am Key.
- Beschluss 5: Die Regel gilt für alle Ladeläufe der Plattform. Fällt sie weg,
  ändert sich jeder Ladelauf, und woher eine Korrektur stammt, lässt sich nicht
  mehr belegen.
- Beschluss 6: Hier geht es darum, was eine Kennzahl bedeutet. Das ist wichtig,
  denn es wirkt auf jeden Bericht: Mit Stornos beträgt der Umsatz 2025
  5'039'685.59 CHF, ohne 4'299'423.38 CHF, ein Unterschied von 740'262.21 CHF
  oder 14.7 %. Eine Struktur legt der Beschluss trotzdem nicht fest.

### Wer hätte entscheiden müssen

Beschluss 4 betrifft das ganze Unternehmen, entschieden hat die Projektleiterin
des Webshops. Er gehört vor ein unternehmensweites Gremium, etwa das
Architekturboard oder die Geschäftsleitung, zusammen mit den Verantwortlichen von
Shop, CRM und Altsystem.

Beschluss 6 legt eine Kennzahl für alle Berichte fest. Das kann kein einzelner
Analyst, das ist Sache der fachlich verantwortlichen Stelle, etwa der Leitung
Finanzen. Wo eine solche Definition technisch festgehalten wird, zeigt Teil 4.

Bei den übrigen passt die Stelle zur Reichweite: Die Geschäftsleitung entscheidet
für das Unternehmen, die Leiterin Datenplattform für ihre Domäne, das Datenteam
für sein System.

### ADR 008, ergänzt

```text
Optionen
  A  eine Datei für das ganze Jahr
  B  je Monat: 12 Dateien mit 129'818 bis 154'783 Zeilen
  C  je Lager: 10 Dateien mit 6.2 % bis 13.4 % der Zeilen
  D  je Tag: 357 Dateien mit je 4'993 Zeilen

Entscheidung
  Eine Datei je Monat (Option B).

Konsequenzen
  Ein Stichtag liest 1 von 12 Dateien.
  Teile etwa gleich gross, kein Skew; bis zu 12 Leser parallel.
  Eine Nachlieferung ersetzt genau eine Monatsdatei.
  Verlauf eines Artikels und Bestand eines Lagers lesen alle 12 Dateien.
  Mehr als 12 parallele Leser bringen nichts.
  Verworfen: A lässt keine Frage etwas überspringen und erlaubt nur
  einen Leser. C hat ungleiche Teile, L01 ist gut doppelt so gross wie
  L10, und hilft nur einer der drei Fragen. D erzeugt viele kleine
  Dateien, der Jahresverlauf braucht 357 Zugriffe (Small Files).
```

Zu den Konsequenzen gehören auch die Nachteile der gewählten Option. Wer die
Ablage später übernimmt, will wissen, was damals abgewogen wurde und weshalb B
gewählt wurde.

</details>
