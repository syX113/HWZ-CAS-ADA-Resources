# Beschlüsse einordnen

Aufgabe: [tag03_computing_cloud/uebung-1_beschluesse-einordnen.md](../../tag03_computing_cloud/uebung-1_beschluesse-einordnen.md)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Stellen Sie sich vor, ein Beschluss wird in zwei Jahren rückgängig gemacht. Was
müsste dann alles angepasst werden, und wer wäre betroffen? Je mehr Systeme und
Teams betroffen sind, desto grösser ist die Reichweite.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Ein Beschluss kann wichtig sein und trotzdem keine Architekturentscheidung. Eine
fachliche Definition wirkt auf alle Berichte, legt aber keine Struktur fest. Für
den ADR sind die Optionen die möglichen Arten, den Bestand auf Dateien
aufzuteilen. Prüfen Sie jede an den drei häufigen Fragen der Logistik.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

| Nr. | Architekturentscheidung | Reichweite | richtige Stelle |
|---:|---|---|---|
| 1 | ja | Solution | ja |
| 2 | nein | | ja |
| 3 | ja | Enterprise | ja |
| 4 | ja | Enterprise | nein, Geschäftsleitung oder Architekturboard |
| 5 | ja, als Architekturprinzip | Domäne Datenplattform | ja |
| 6 | nein, fachliche Definition | | nein, Leitung Finanzen |

Den ergänzten ADR 008 zeigt Abschnitt 4 der Begründung.

### Begründung

#### 1. und 2. Architekturentscheidung und Reichweite

- Beschluss 1: Ladeläufe und Queries des Lagerbestands hängen an der Ablage. Wer
  sie ändert, muss 1'782'501 Zeilen neu ablegen und alle Leser anpassen.
  Betroffen ist nur die Datenplattform als System, deshalb Solution.
- Beschluss 2: Farben lassen sich jederzeit mit wenig Aufwand ändern; keine
  Struktur ist betroffen.
- Beschluss 3: Gilt für alle Systeme mit Kundendaten und bestimmt Verträge,
  Anbieter und Standort der Daten. Ein Rückbau hiesse Umzug und neue Verträge.
  Enterprise.
- Beschluss 4: Alle Systeme, Schnittstellen und Berichte hängen am Key. Ein
  Rückbau betrifft jedes System. Enterprise.
- Beschluss 5: Eine Regel für alle Ladeläufe der Plattform, also ein
  Architekturprinzip. Ein Rückbau ändert jeden Ladelauf, und die Herkunft einer
  Korrektur liesse sich nicht mehr belegen. Domäne Datenplattform.
- Beschluss 6: Legt fest, was eine Kennzahl bedeutet, aber keine Struktur. Er
  wirkt trotzdem auf jeden Bericht: Mit Stornos beträgt der Umsatz 2025
  5'039'685.59 CHF, ohne 4'299'423.38 CHF. Der Unterschied beträgt 740'262.21
  CHF oder 14.7 %.

#### 3. Wer hätte entscheiden müssen

- Beschluss 4 hat Enterprise-Reichweite, entschieden hat die Projektleiterin des
  Webshops. Er gehört vor ein unternehmensweites Gremium, etwa das
  Architekturboard oder die Geschäftsleitung, zusammen mit den Verantwortlichen
  von Shop, CRM und Altsystem.
- Beschluss 6 legt eine Kennzahl für alle Berichte fest. Das ist Sache der
  fachlich verantwortlichen Stelle, etwa der Leitung Finanzen, nicht eines
  einzelnen Analysten. Wo eine solche Definition technisch festgehalten wird,
  zeigt Teil 4.

Die übrigen Stellen passen: Die Geschäftsleitung entscheidet für das ganze
Unternehmen, die Leiterin Datenplattform für ihre Domäne, das Datenteam für sein
System.

#### 4. ADR 008, ergänzt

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

### Typische Denkfehler

- Jeden wichtigen Beschluss für eine Architekturentscheidung halten. Beschluss 6
  ist wichtig, aber eine fachliche Definition.
- Die Reichweite nach der Person bestimmen, die entschieden hat. Entscheidend
  ist, was der Beschluss betrifft. Erst danach zeigt sich, ob die Stelle passt.
- Nur die gewählte Option aufschreiben. Ein ADR ohne verworfene Optionen zeigt
  nicht, was abgewogen wurde.
- Konsequenzen nur positiv formulieren. Die Nachteile braucht eine Nachfolgerin
  am dringendsten.

</details>
