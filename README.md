# Hacienda – Garten Infrastructure

Infrastructure as Code für eine autonome, gehärtete und reproduzierbare Standortinfrastruktur. Der Garten bleibt Rückzugsort – kein zweites Rechenzentrum.

## Ziele

- Dual-WAN: Starlink und LTE/5G mit eSIM und automatischem Failover.
- Zentraler Internetzugang über NordVPN; Post-Quanten-Schutz nach technischer Validierung.
- Klassische Netzwerksegmentierung, Default-Deny zwischen Sicherheitszonen.
- Lokale Gebäudetechnik ohne Cloud-Zwang; manuelle Bedienbarkeit bleibt erhalten.
- Reproduzierbare Provisionierung mit Ansible, Vagrant und BATS.
- Regelmäßige Schwachstellenprüfung mit Greenbone, kontrollierte Updates und Wiederherstellungstests.
- KISS: keine vollständige Zero-Trust-Architektur, kein Kubernetes, kein Service Mesh.

## Projektstatus

**Planungsphase.** Vorhanden ist das Repository-Grundgerüst. Die nachfolgende Architektur beschreibt den Sollzustand, nicht bereits implementierte Funktionen.

## Repository

```text
garten/
├── LICENSE
├── README.md
├── Vagrantfile
├── ansible/
│   ├── group_vars/all.yml
│   └── site.yml
├── custom-vagrant-hosts.yml
├── docs/architecture.md
├── scripts/inventory.py
├── test/runbats.sh
├── vagrant-groups.yml
└── vagrant-hosts.yml
```

## Entwicklungsworkflow

```mermaid
flowchart LR
    A[Git Änderung] --> B[Lint und Syntaxprüfung]
    B --> C[Vagrant Testumgebung]
    C --> D[Ansible Provisionierung]
    D --> E[BATS Integrationstests]
    E --> F[Idempotenzprüfung]
    F --> G[Manuelle Freigabe]
    G --> H[Physische Infrastruktur]
    H --> I[Greenbone und Monitoring]
    I --> A
```

## Einstieg

Voraussetzungen: Git, Python 3, Vagrant mit geeignetem Provider, Ansible und BATS. Provider, Python-Abhängigkeiten und konkrete Inventory-Schnittstelle sind noch zu prüfen.

```bash
vagrant validate
vagrant status
vagrant up
ansible-playbook --syntax-check ansible/site.yml
```

Die Aufrufparameter von `scripts/inventory.py` und `test/runbats.sh` werden nach Prüfung der vorhandenen Implementierung dokumentiert. Vor einem Deployment müssen Inventory, Zugangsdaten und Zielumgebung verifiziert werden.

## Roadmap

- [ ] Vagrant-Netze und dynamisches Inventory validieren
- [ ] Linux-Baseline und SSH-Hardening
- [ ] VLANs, Routing, nftables und Isolationstests
- [ ] Dual-WAN, VPN und Kill Switch
- [ ] Lokale DNS-, DHCP- und NTP-Dienste
- [ ] Hybride PQC-Verfahren validieren
- [ ] Greenbone und Suricata integrieren
- [ ] Monitoring, Logging und Backup
- [ ] Wiederherstellung und Hardwaredeployment testen

## Betriebsregeln

Git ist die maßgebliche Konfigurationsquelle. Manuelle Notfalländerungen werden dokumentiert und anschließend in Ansible übernommen. Secrets gehören nicht im Klartext ins Repository. Produktionsänderungen erfolgen nach Tests und Freigabe mit Rückfalloption. Firewalländerungen benötigen einen lokalen oder unabhängigen administrativen Zugang.

## Dokumentation

[Zielarchitektur](docs/architecture.md) – Topologie, Sicherheitszonen, Datenflüsse, Kryptografie, Teststrategie und Betrieb.

## Lizenz

Siehe [LICENSE](LICENSE).
