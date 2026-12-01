# Vorfälle zuordnen

<details>
<summary>Tipp 1</summary>

Der Anbieter verantwortet die Sicherheit der Cloud, der Kunde die Sicherheit
in der Cloud. Fragen Sie je Vorfall: Wer hat die Einstellung oder den
Schreibvorgang ausgelöst, der den Schaden verursacht hat? Bei A und B
entscheidet das Service Model.

</details>

<details>
<summary>Tipp 2</summary>

Daten & Zugriffsrechte und die Konfiguration liegen in jedem Service Model
beim Kunden. Ein Vorfall passt nicht in die Schichten des Modells, weil er
die Rechtsordnung betrifft. Landing-Zone-Festlegungen, die hier helfen:
Policy für erlaubte Regionen, getrennte Subscriptions für Dev und Prod,
Schreibrechte je Zone, Pflicht-Tags, Key Management.

</details>

<details>
<summary>Lösung</summary>

| Nr. | verantwortlich | Schicht | Festlegung der Landing Zone |
|---|---|---|---|
| A | Anbieter | Runtime | Der Anbieter patcht. Die Landing Zone sorgt dafür, dass Sicherheitsmeldungen des Anbieters bei den Verantwortlichen ankommen und bekannt ist, welche Dienste wo laufen (Tags). |
| B | Kunde | Betriebssystem und Runtime auf der eigenen VM | Update-Verwaltung als Pflicht für jede VM, durchgesetzt per Policy; kein öffentlicher Endpoint. Grundsatz: verwaltete Dienste vor eigenen VMs, wo das Team klein ist. |
| C | Kunde | Daten & Zugriffsrechte | Policy «erlaubte Regionen: Schweiz» auf oberster Ebene, an alle Subscriptions vererbt. Prod-Daten nur in der Prod-Subscription, Entwicklerinnen ohne Leserecht darauf. Tests mit anonymisierten Daten. |
| D | Kunde | Daten | Bronze nimmt nur neue Dateien an, Überschreiben ist gesperrt; Versionierung oder Soft Delete im Storage Account; Sicherung. Die Verfügbarkeitszusage des Anbieters schützt nicht vor fehlerhaften Schreibvorgängen. |
| E | Kunde | Konfiguration | Pflicht-Tags für Domäne und Umgebung (Ressourcen ohne Tag werden abgewiesen), eigene Subscription je Umgebung, Budget mit Alarm, eigene Compute-Ressourcen je Domäne. |
| F | geteilt | keine Schicht des Modells: Rechtsordnung | Der US CLOUD Act verpflichtet US-Anbieter unabhängig vom Speicherort. Die Region regelt den Ort (Data Residency), nicht die Kontrolle (Souveränität). Begrenzen kann External Key Management: Schlüssel ausserhalb des Anbieters, herausgegeben würden nur verschlüsselte Daten. Customer-Managed Keys beim Anbieter genügen dafür nicht. |

Zu F: Adressat der Anordnung ist der Anbieter. Der Kunde verantwortet die
Wahl des Anbieters, den Vertrag und die Verschlüsselung. Deshalb geteilt.

Zu C: Die Kopie in die US-Region ist eine Bekanntgabe von Personendaten ins
Ausland. Sie wäre auch dann ein Vorfall, wenn der Speicher gut gesichert
ist.

**Typische Denkfehler**

- «In der Cloud ist der Anbieter verantwortlich.» C, D und E passieren in
  der Cloud, verantwortlich ist der Kunde.
- «Region Schweiz heisst Schutz vor ausländischem Zugriff.» Die Region
  bestimmt den Ort, nicht das anwendbare Recht.
- «Der Anbieter sichert hohe Verfügbarkeit zu, also sind die Daten
  gesichert.» Verfügbarkeit ist keine Sicherung.

</details>
