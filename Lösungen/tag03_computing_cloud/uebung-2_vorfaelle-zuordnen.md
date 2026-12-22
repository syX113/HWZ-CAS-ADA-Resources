# Vorfälle zuordnen

Aufgabe: [tag03_computing_cloud/uebung-2_vorfaelle-zuordnen.md](../../tag03_computing_cloud/uebung-2_vorfaelle-zuordnen.md)

<details>
<summary><strong>Tipp 1</strong></summary>

Der Anbieter sichert die Cloud, der Kunde sichert, was er darin betreibt. Fragen
Sie bei jedem Vorfall: Wer hat die Einstellung gesetzt oder den Schreibvorgang
ausgelöst, der den Schaden verursacht hat? Bei B und C kommt es auf das Service
Model an.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Daten & Zugriffsrechte und die Konfiguration liegen in jedem Service Model beim
Kunden. Ein Vorfall passt in keinen Layer des Modells, weil er die Rechtsordnung
betrifft.

Bei den Festlegungen der Landing Zone helfen etwa eine Policy für erlaubte
Regionen, getrennte Subscriptions für Dev und Prod, Schreibrechte je Zone,
Pflicht-Tags und Key Management.

</details>

<details>
<summary><strong>Lösung</strong></summary>

| Nr. | verantwortlich | Layer | Festlegung der Landing Zone |
|---|---|---|---|
| A | Kunde | Daten & Zugriffsrechte | Policy «erlaubte Regionen: Schweiz» |
| B | Anbieter | Runtime | Sicherheitsmeldungen erreichen die Verantwortlichen; Tags |
| C | Kunde | Runtime, auf der eigenen VM | Update-Verwaltung per Policy |
| D | geteilt | kein Layer des Modells, Rechtsordnung | External Key Management |
| E | Kunde | Daten & Zugriffsrechte | Bronze nur anfügen, Versionierung, Backup |
| F | Kunde | Konfiguration | Pflicht-Tags, Budget mit Alarm |

### A: Kopie in eine US-Region

Die Policy «erlaubte Regionen: Schweiz» wird auf oberster Ebene gesetzt und an
alle Subscriptions vererbt. Dazu kommt die Trennung der Environments: Produktive
Daten liegen nur in der Prod-Subscription, Entwicklerinnen haben darauf kein
Leserecht, und getestet wird mit anonymisierten Daten. Die Kopie ist eine
Bekanntgabe von Personendaten ins Ausland, auch wenn der Storage Account gut
gesichert ist.

### B und C: Dieselbe Lücke, zwei Service Models

Beim Managed Service patcht der Anbieter. Die Landing Zone sorgt dafür, dass seine
Sicherheitsmeldungen bei den Verantwortlichen ankommen und dass bekannt ist, wo
welche Services laufen (Tags).

Auf der eigenen VM verantwortet der Kunde Betriebssystem und Runtime. Die
Update-Verwaltung ist deshalb für jede VM Pflicht und wird per Policy
durchgesetzt, und die VM hat keinen öffentlichen Endpoint. Einem kleinen Team ist
mit Managed Services besser gedient als mit eigenen VMs.

### D: Herausgabe an eine US-Behörde

Der US CLOUD Act verpflichtet US-Anbieter unabhängig vom Speicherort. Mit der
Region legt der Kunde nur den Ort fest (Data Residency); welches Recht gilt, ist
eine Frage der Souveränität. Den Schaden begrenzt External Key Management: Liegen
die Keys ausserhalb des Anbieters, kann er nur verschlüsselte Daten herausgeben.
Customer-Managed Keys beim Anbieter genügen dafür nicht.

Die Anordnung richtet sich an den Anbieter. Der Kunde verantwortet, welchen
Anbieter er wählt, was im Vertrag steht und wie er verschlüsselt. Deshalb geteilt.

### E: Überschriebene Novemberdatei

Bronze nimmt nur neue Dateien an, Überschreiben ist gesperrt. Dazu kommen
Versionierung oder Soft Delete im Storage Account und ein Backup. Auf die
Verfügbarkeitszusage des Anbieters kann sich der Kunde hier nicht berufen, sie
deckt fehlerhafte Schreibvorgänge nicht ab.

### F: Rechnung ohne Absender

Pflicht-Tags für Domäne und Environment zeigen, wer die Kosten verursacht;
Ressourcen ohne Tag werden abgewiesen. Dabei helfen auch eine eigene Subscription
je Environment und eigene Compute-Ressourcen je Domäne. Ein Budget mit Alarm hätte
den Anstieg schon im Lauf des Monats gemeldet.

</details>
