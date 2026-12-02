# Vorfälle zuordnen

Aufgabe: [tag03_computing_cloud/uebung-2_vorfaelle-zuordnen.md](../../tag03_computing_cloud/uebung-2_vorfaelle-zuordnen.md)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Der Anbieter verantwortet die Sicherheit der Cloud, der Kunde die Sicherheit in
der Cloud. Fragen Sie je Vorfall: Wer hat die Einstellung oder den
Schreibvorgang ausgelöst, der den Schaden verursacht hat? Bei A und B
entscheidet das Service Model.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Daten & Zugriffsrechte und die Konfiguration liegen in jedem Service Model beim
Kunden. Ein Vorfall passt in keinen Layer des Modells, weil er die Rechtsordnung
betrifft. Festlegungen der Landing Zone, die hier helfen: Policy für erlaubte
Regionen, getrennte Subscriptions für Dev und Prod, Schreibrechte je Zone,
Pflicht-Tags, Key Management.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

| Nr. | verantwortlich | Layer | Festlegung der Landing Zone |
|---|---|---|---|
| A | Anbieter | Runtime | Sicherheitsmeldungen erreichen die Verantwortlichen; Tags |
| B | Kunde | Runtime, auf der eigenen VM | Update-Verwaltung per Policy |
| C | Kunde | Daten & Zugriffsrechte | Policy «erlaubte Regionen: Schweiz» |
| D | Kunde | Daten | Bronze nur anfügen, Versionierung, Backup |
| E | Kunde | Konfiguration | Pflicht-Tags, Budget mit Alarm |
| F | geteilt | kein Layer des Modells: Rechtsordnung | External Key Management |

### Begründung

- **A**: Der Anbieter patcht. Die Landing Zone sorgt dafür, dass
  Sicherheitsmeldungen des Anbieters bei den Verantwortlichen ankommen und
  bekannt ist, welche Services wo laufen (Tags).
- **B**: Dieselbe Lücke im selben Layer wie A, aber auf einer eigenen VM: Bei
  IaaS verantwortet der Kunde Betriebssystem und Runtime. Update-Verwaltung als
  Pflicht für jede VM, durchgesetzt per Policy; kein öffentlicher Endpoint.
  Grundsatz: Managed Services vor eigenen VMs, wo das Team klein ist.
- **C**: Policy «erlaubte Regionen: Schweiz» auf oberster Ebene, an alle
  Subscriptions vererbt. Prod-Daten nur in der Prod-Subscription,
  Entwicklerinnen ohne Leserecht darauf. Tests mit anonymisierten Daten. Die
  Kopie in die US-Region ist eine Bekanntgabe von Personendaten ins Ausland. Sie
  wäre auch dann ein Vorfall, wenn der Storage Account gut gesichert ist.
- **D**: Bronze nimmt nur neue Dateien an, Überschreiben ist gesperrt;
  Versionierung oder Soft Delete im Storage Account; Backup. Die
  Verfügbarkeitszusage des Anbieters schützt nicht vor fehlerhaften
  Schreibvorgängen.
- **E**: Pflicht-Tags für Domäne und Environment, Ressourcen ohne Tag werden
  abgewiesen; eigene Subscription je Environment, Budget mit Alarm, eigene
  Compute-Ressourcen je Domäne.
- **F**: Der US CLOUD Act verpflichtet US-Anbieter unabhängig vom Speicherort.
  Die Region regelt den Ort (Data Residency), nicht die Kontrolle
  (Souveränität). Begrenzen kann External Key Management: Die Keys liegen
  ausserhalb des Anbieters, herausgegeben würden nur verschlüsselte Daten.
  Customer-Managed Keys beim Anbieter genügen dafür nicht. Adressat der
  Anordnung ist der Anbieter. Der Kunde verantwortet die Wahl des Anbieters, den
  Vertrag und die Verschlüsselung. Deshalb geteilt.

### Typische Denkfehler

- «In der Cloud ist der Anbieter verantwortlich.» C, D und E passieren in der
  Cloud, verantwortlich ist der Kunde.
- «Region Schweiz heisst Schutz vor ausländischem Zugriff.» Die Region bestimmt
  den Ort, nicht das anwendbare Recht.
- «Der Anbieter sichert hohe Verfügbarkeit zu, also sind die Daten gesichert.»
  Verfügbarkeit ist kein Backup.

</details>
