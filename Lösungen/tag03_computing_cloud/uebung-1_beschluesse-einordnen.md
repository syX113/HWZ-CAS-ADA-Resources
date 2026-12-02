# Beschlüsse einordnen

Aufgabe: [tag03_computing_cloud/uebung-1_beschluesse-einordnen.md](../../tag03_computing_cloud/uebung-1_beschluesse-einordnen.md)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Stellen Sie sich je Beschluss vor, er wird in zwei Jahren rückgängig gemacht.
Was müsste dann alles angepasst werden, und wer wäre betroffen? Je mehr Systeme
und Teams betroffen sind, desto grösser die Reichweite.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Ein Beschluss kann wichtig sein, ohne eine Architekturentscheidung zu sein: Eine
fachliche Definition wirkt auf alle Berichte, betrifft aber nicht die Struktur
der Systeme. Für den ADR: Optionen sind die möglichen Arten, die Daten
aufzuteilen. Prüfen Sie jede gegen die drei häufigen Fragen.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

| Nr. | Architekturentscheidung | Reichweite |
|---:|---|---|
| 1 | ja | Enterprise |
| 2 | ja | Enterprise |
| 3 | ja, als Architekturprinzip | Domäne Datenplattform |
| 4 | ja | Solution |
| 5 | nein | entfällt |
| 6 | nein, fachliche Definition | entfällt |

Die Person passt bei Beschluss 1 und Beschluss 6 nicht zur Tragweite. Den
ergänzten ADR 008 zeigt Abschnitt 4 der Begründung.

### Begründung

#### 1. und 2. Einordnung

- Beschluss 1: Alle Systeme, Schnittstellen und Berichte hängen am Key. Ein
  Rückbau betrifft jedes System.
- Beschluss 2: Verträge, Rechtsrahmen und Umzug aller Daten. Wo nur die
  Datenplattform betroffen ist, auch Domäne.
- Beschluss 3: Jeder Ladelauf und jede Korrektur baut darauf auf. Ein Rückbau
  ändert alle Ladeläufe; die Herkunft einer Korrektur wäre nicht mehr belegbar.
- Beschluss 4: Ladeläufe und Queries des Lagerbestands hängen an der Ablage.
  Revisionskosten mittel: 1'782'501 Zeilen neu ablegen, Leser anpassen.
- Beschluss 5: Jederzeit mit wenig Aufwand änderbar.
- Beschluss 6: Ändert keine Struktur, wirkt aber auf jeden Bericht: mit Stornos
  5'039'685.59 CHF Umsatz, ohne 4'299'423.38 CHF. Unterschied 740'262.21 CHF
  oder 14.7 %.

#### 3. Wer hätte entscheiden müssen

- Beschluss 1 hat Enterprise-Reichweite, entschieden hat eine Projektleiterin.
  Er gehört in ein unternehmensweites Gremium (Architekturboard oder
  Geschäftsleitung), zusammen mit den Verantwortlichen von Shop, CRM und
  Altsystem.
- Beschluss 6 legt eine Kennzahl für alle Berichte fest. Das ist Sache der
  fachlich verantwortlichen Stelle, etwa der Leitung Finanzen, nicht eines
  einzelnen Analysten. Wo die Definition technisch verankert wird, folgt in
  Teil 4.

#### 4. ADR 008, ergänzt

```text
Optionen
  A  je Monat: 12 Dateien mit 129'818 bis 154'783 Zeilen
  B  je Lager: 10 Dateien mit 6.2 % bis 13.4 % der Zeilen
  C  je Tag: 357 Dateien mit je 4'993 Zeilen
  D  eine Datei für das ganze Jahr

Entscheidung
  Eine Datei je Monat (Option A).

Konsequenzen
  Stichtag liest 1 von 12 Dateien.
  Teile etwa gleich gross, kein Skew; bis zu 12 Leser parallel.
  Eine Nachlieferung ersetzt genau eine Monatsdatei.
  Verlauf eines Artikels und Bestand eines Lagers lesen alle 12 Dateien.
  Mehr als 12 parallele Leser bringen nichts.
  Verworfen: C erzeugt viele kleine Dateien, der Jahresverlauf braucht
  357 Zugriffe (Small Files). B hat ungleiche Teile, L01 ist gut doppelt
  so gross wie L10, und hilft nur einer der drei Fragen. D lässt keine
  Frage etwas überspringen und erlaubt nur einen Leser.
```

### Typische Denkfehler

- Jeden wichtigen Beschluss für eine Architekturentscheidung halten. Beschluss 6
  ist wichtig, aber eine fachliche Definition.
- Nur die gewählte Option aufschreiben. Ein ADR ohne verworfene Optionen zeigt
  nicht, was abgewogen wurde.
- Konsequenzen nur positiv formulieren. Die Nachteile sind der Teil, den eine
  Nachfolgerin am dringendsten braucht.

</details>
