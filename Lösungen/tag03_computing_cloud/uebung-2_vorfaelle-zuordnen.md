# Vorfälle zuordnen

Aufgabe: [tag03_computing_cloud/uebung-2_vorfaelle-zuordnen.md](../../tag03_computing_cloud/uebung-2_vorfaelle-zuordnen.md)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Der Anbieter sichert die Cloud, der Kunde sichert, was er darin betreibt. Fragen
Sie bei jedem Vorfall: Wer hat die Einstellung oder den Schreibvorgang
ausgelöst, der den Schaden verursacht hat? Bei B und C entscheidet das Service
Model.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Daten & Zugriffsrechte und die Konfiguration liegen in jedem Service Model beim
Kunden. Ein Vorfall passt in keinen Layer des Modells, weil er die Rechtsordnung
betrifft. Hilfreiche Festlegungen der Landing Zone sind etwa eine Policy für
erlaubte Regionen, getrennte Subscriptions für Dev und Prod, Schreibrechte je
Zone, Pflicht-Tags und Key Management.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

| Nr. | verantwortlich | Layer | Festlegung der Landing Zone |
|---|---|---|---|
| A | Kunde | Daten & Zugriffsrechte | Policy «erlaubte Regionen: Schweiz» |
| B | Anbieter | Runtime | Sicherheitsmeldungen erreichen die Verantwortlichen; Tags |
| C | Kunde | Runtime, auf der eigenen VM | Update-Verwaltung per Policy |
| D | geteilt | kein Layer des Modells, Rechtsordnung | External Key Management |
| E | Kunde | Daten & Zugriffsrechte | Bronze nur anfügen, Versionierung, Backup |
| F | Kunde | Konfiguration | Pflicht-Tags, Budget mit Alarm |

### Begründung

- **A**: Die Policy «erlaubte Regionen: Schweiz» gilt auf oberster Ebene und
  wird an alle Subscriptions vererbt. Produktive Daten liegen nur in der
  Prod-Subscription, Entwicklerinnen haben darauf kein Leserecht, getestet wird
  mit anonymisierten Daten. Die Kopie in die US-Region ist eine Bekanntgabe von
  Personendaten ins Ausland. Sie wäre auch dann ein Vorfall, wenn der Storage
  Account gut gesichert ist.
- **B**: Der Anbieter patcht. Die Landing Zone sorgt dafür, dass seine
  Sicherheitsmeldungen bei den Verantwortlichen ankommen und dass bekannt ist,
  welche Services wo laufen (Tags).
- **C**: Dieselbe Lücke im selben Layer wie B, aber auf einer eigenen VM. Bei
  IaaS verantwortet der Kunde Betriebssystem und Runtime. Die Update-Verwaltung
  ist für jede VM Pflicht und wird per Policy durchgesetzt; die VM hat keinen
  öffentlichen Endpoint. Für ein kleines Team gilt: Managed Services vor eigenen
  VMs.
- **D**: Der US CLOUD Act verpflichtet US-Anbieter unabhängig vom Speicherort.
  Die Region regelt den Ort (Data Residency), nicht die Kontrolle
  (Souveränität). Begrenzen lässt sich der Schaden mit External Key Management:
  Die Keys liegen ausserhalb des Anbieters, herausgegeben würden nur
  verschlüsselte Daten. Customer-Managed Keys beim Anbieter genügen dafür nicht.
  Die Anordnung richtet sich an den Anbieter, der Kunde verantwortet die Wahl
  des Anbieters, den Vertrag und die Verschlüsselung. Deshalb geteilt.
- **E**: Bronze nimmt nur neue Dateien an, Überschreiben ist gesperrt. Dazu
  Versionierung oder Soft Delete im Storage Account und ein Backup. Die
  Verfügbarkeitszusage des Anbieters schützt nicht vor fehlerhaften
  Schreibvorgängen des Kunden.
- **F**: Pflicht-Tags für Domäne und Environment; Ressourcen ohne Tag werden
  abgewiesen. Dazu eine eigene Subscription je Environment, ein Budget mit Alarm
  und eigene Compute-Ressourcen je Domäne.

### Typische Denkfehler

- «In der Cloud ist der Anbieter verantwortlich.» A, E und F geschehen in der
  Cloud, verantwortlich ist der Kunde.
- «Region Schweiz heisst Schutz vor ausländischem Zugriff.» Die Region bestimmt
  den Ort, nicht das anwendbare Recht.
- «Der Anbieter sichert hohe Verfügbarkeit zu, also sind die Daten gesichert.»
  Verfügbarkeit ist kein Backup.

</details>
