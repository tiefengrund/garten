# Hacienda – Zielarchitektur

**Status:** Entwurf / Sollarchitektur. Hardware, Adressierung und Softwareauswahl sind Vorschläge. Die vorhandenen Vagrant- und Ansible-Dateien wurden noch nicht inhaltlich geprüft.

## 1. Architekturziele

Sicherheit, Wartbarkeit und Verfügbarkeit sind gleichwertig. Die Infrastruktur soll unabhängig von externen Cloud-Diensten lokal nutzbar bleiben. Sicherheitsmaßnahmen müssen überprüfbar und reproduzierbar sein. Eine vollständige Zero-Trust-Architektur ist ausdrücklich nicht vorgesehen.

## 2. Physische Topologie

```mermaid
flowchart TD
    NET(("Internet"));
    NET --- NR["Telekom 5G NR SA"];
    NET -.- SL["Starlink - optional"];

    NR --- ANT["4x4 MIMO Antennen"];
    ANT --- MODEM["GL-X3000"];

    SIM1["Telekom Nano-SIM"] --- MODEM;
    SIM2["Reserve Nano-SIM"] -.- MODEM;

    MODEM -->|Ethernet| GW;
    SL -.->|Ethernet / Bypass| GW;

    subgraph B9 ["Gebäude 9 - Technikraum"]
        GW["x86 Linux Security Gateway"];
        GW --> CORE["Managed Core Switch"];
        CORE --> AP1["WLAN AP"];
        CORE --> SRV["Lokaler Server"];
        CORE --> OT1["Gebäudesteuerung"];

        UPS1["USV"];
        UPS1 -.-> GW;
        UPS1 -.-> CORE;
        UPS1 -.-> SRV;
        UPS1 -.-> MODEM;
    end

    CORE -->|Glasfaser 802.1Q| SW2;

    subgraph B8 ["Gebäude 8 - Werkstatt"]
        SW2["Managed Switch"];
        SW2 --> AP2["WLAN AP"];
        SW2 --> OT2["Gebäudesteuerung"];
        SW2 --> CAM["Kameras"];

        UPS2["USV"];
        UPS2 -.-> SW2;
    end
```

Starlink als primärer Uplink ist eine Annahme. LTE kann zunächst allein betrieben werden. Glasfaser trennt die Gebäude galvanisch auf der Datenebene; elektrische Schutzmaßnahmen bleiben separat erforderlich. Mobilfunkrouter und Starlink sind als nicht vertrauenswürdige WAN-Komponenten zu behandeln.

## 3. Logische Topologie

```mermaid
flowchart TD
    WAN1[WAN 1 Starlink] --> GW
    WAN2[WAN 2 Mobilfunk] --> GW
    GW[Gateway: nftables / Routing / VPN]
    GW --> TRUNK[802.1Q Trunk]
    TRUNK --> V10[VLAN 10 Clients]
    TRUNK --> V20[VLAN 20 Infrastruktur]
    TRUNK --> V30[VLAN 30 OT]
    TRUNK --> V40[VLAN 40 Kameras]
    TRUNK --> V50[VLAN 50 Gäste]
    TRUNK --> V60[VLAN 60 Quarantäne optional]
    TRUNK --> V90[VLAN 90 Security]
    TRUNK --> V99[VLAN 99 Management]
    V20 --> DNS[DNS / NTP / DHCP]
    V90 --> GVM[Greenbone]
    V90 --> MON[Monitoring / Logging]
    V99 --> ANS[Ansible Controller]
    V30 --> PLC[Pumpen / Beleuchtung]
    V40 --> NVR[Lokaler NVR]
```

| VLAN | Zone | Vorgeschlagenes IPv4-Netz |
|---|---|---|
| 10 | Private Clients | 10.77.10.0/24 |
| 20 | Infrastruktur | 10.77.20.0/24 |
| 30 | OT | 10.77.30.0/24 |
| 40 | Kameras | 10.77.40.0/24 |
| 50 | Gäste | 10.77.50.0/24 |
| 60 | Quarantäne, optional | 10.77.60.0/24 |
| 90 | Security | 10.77.90.0/24 |
| 99 | Management | 10.77.99.0/24 |

Gateway jeweils `.1`. Adressbereiche vor Umsetzung auf Überschneidungen mit VPN und WAN-Netzen prüfen. IPv6 entweder gleichwertig filtern und tunneln oder bewusst deaktivieren. VLANs allein sind keine Firewall; Kommunikation innerhalb einer Zone wird durch den Router nicht grundsätzlich gefiltert.

## 4. Kommunikationsmatrix

Grundregel: Stateful Firewall, Default-Deny für neue zonenübergreifende Verbindungen. Rückverkehr nur für erlaubte Verbindungen.

| Quelle | Ziel | Freigabe |
|---|---|---|
| WAN | LAN / Management | Keine neuen eingehenden Verbindungen |
| Clients | Internet | Ausschließlich VPN |
| Gäste | Internet | Ausschließlich VPN |
| Gäste | Interne Netze | Keine, außer definierten Basisdiensten |
| OT | Internet / Clients | Keine standardmäßig |
| Kameras | Internet | Keine standardmäßig |
| NVR | Kameras | Nur erforderliche Protokolle |
| Clients | OT | Nur definierte lokale Bedienoberfläche |
| Management | Verwaltete Hosts | SSH / HTTPS nach Bedarf |
| Greenbone | Freigegebene Scan-Ziele | Zeitlich und zielbezogen begrenzt |
| Hosts | Lokale DNS / NTP / Logging | Explizit erlaubte Dienste |
| Infrastruktur | Internet | Definierte Updates und Feed-Zugriffe über VPN |

DHCP-Broadcasts benötigen lokale Server oder Relay. DNS und NTP werden gezielt freigegeben. Keine pauschale Freigabe des Security-VLANs.

## 5. WAN, VPN und Ausfallverhalten

```mermaid
flowchart TD
    A[Healthcheck beider WANs] --> B{Starlink erreichbar?}
    B -->|Ja| C[Starlink auswählen]
    B -->|Nein| D{Mobilfunk erreichbar?}
    D -->|Ja| E[Mobilfunk auswählen]
    D -->|Nein| F[Offlinebetrieb]
    C --> G[VPN aufbauen oder wiederherstellen]
    E --> G
    G --> H{Tunnel und Routing geprüft?}
    H -->|Ja| I[Internetverkehr freigeben]
    H -->|Nein| J[Kill Switch: Internet sperren]
    F --> K[Lokale Dienste bleiben verfügbar]
    J --> K
    I --> A
```

Healthchecks prüfen Erreichbarkeit jenseits des lokalen Modems. Hysterese verhindert häufige WAN-Wechsel. Der Kill Switch muss auch während Boot, Neustart und Failover gelten. Nur notwendiger VPN-Aufbau und explizite WAN-Kontrolldienste dürfen den Tunnel umgehen. DNS- und IPv6-Leaks sind separat zu testen.

NordVPN schützt den Abschnitt Gateway bis VPN-Anbieter, nicht automatisch die gesamte Ende-zu-Ende-Kommunikation. Ein separater Fernwartungstunnel zu einem eigenen VPS ist optional und benötigt eigene Firewall- und Routingregeln; keine öffentlichen Managementports.

## 6. Kryptografie und Crypto-Agility

| Bereich | Ziel |
|---|---|
| Internet-VPN | NordLynx mit PQC, sofern Gatewaybetrieb nachweislich unterstützt |
| SSH | Hybrid-KEX, z.B. mlkem768x25519-sha256 |
| HTTPS | TLS 1.3, hybrid X25519MLKEM768 sofern unterstützt |
| Datenträger | LUKS2 mit AES-256 |
| Backups | Authentifizierte Verschlüsselung und getrennte Schlüssel |
| WLAN | WPA3-SAE und PMF, soweit Endgeräte kompatibel |
| Signaturen | ML-DSA / SLH-DSA beobachten, Migration nach Unterstützung |

ML-KEM (FIPS 203) dient der Schlüsselkapselung, ML-DSA (FIPS 204) und SLH-DSA (FIPS 205) digitalen Signaturen. Hybrider Schlüsselaustausch ersetzt keine quantenresistente Authentifizierung. Standard-WireGuard und eine gewöhnliche NordVPN-WireGuard-Konfiguration sind nicht automatisch PQC-fähig. Ein sicher vorab ausgetauschter WireGuard-PSK bietet zusätzlichen symmetrischen Schutz, ist aber kein PQC-Schlüsselaustausch.

NordLynx-PQC für weitergeleiteten Verkehr, eSIM-Adapterkompatibilität und IP-Passthrough sind offene Abnahmepunkte. Keine proprietäre oder experimentelle Kryptografie selbst implementieren.

## 7. Security und Observability

```mermaid
flowchart LR
    HOST[Linux Hosts] -->|Syslog / Audit| LOG[Lokale Logsammlung]
    GW[Gateway] -->|Firewall / Suricata Events| LOG
    HOST -->|Metriken| PROM[Prometheus]
    GW -->|WAN / VPN Metriken| PROM
    PROM --> GRAF[Grafana]
    LOG --> REVIEW[Security Auswertung]
    GVM[Greenbone] -->|Autorisierte Scans| TARGET[Freigegebene Ziele]
    GVM --> REPORT[Findings]
    REPORT --> FIX[Ansible Remediation]
    FIX --> TARGET
    FIX --> GVM
```

Greenbone läuft getrennt vom Gateway. Scan-Zugangsdaten werden geschützt, Scan-Ziele explizit definiert. OT und Embedded-Geräte zunächst nur schonend und in Wartungsfenstern scannen. Suricata zunächst als IDS betreiben, IPS erst nach Validierung. Verschlüsselter Verkehr begrenzt die Sichtbarkeit des IDS. Monitoring darf nicht zur Voraussetzung für Routing oder Gebäudebetrieb werden.

## 8. IaC und Testumgebung

```mermaid
flowchart TD
    CFG[vagrant-hosts.yml / custom-vagrant-hosts.yml] --> VG[Vagrant]
    GROUP[vagrant-groups.yml] --> INV[scripts/inventory.py]
    CFG --> INV
    VG --> VM[Virtuelle Testsysteme]
    INV --> ANS[ansible/site.yml]
    VAR[group_vars / host_vars] --> ANS
    ANS --> VM
    VM --> BATS[BATS Integrationstests]
    BATS --> PASS{Tests bestanden?}
    PASS -->|Nein| FIX[Konfiguration korrigieren]
    FIX --> ANS
    PASS -->|Ja| APPROVE[Freigabe]
    APPROVE --> PROD[Physische Zielsysteme]
```

Die Verbindungen zwischen den vorhandenen Dateien stellen die beabsichtigte Integration dar; tatsächliche Schnittstellen müssen geprüft werden.

| Virtueller Host | Aufgabe | vCPU / RAM |
|---|---|---|
| gateway01 | Routing / Firewall / VPN | 2 / 2 GB |
| infra01 | DNS / DHCP / NTP | 2 / 2 GB |
| security01 | Greenbone | 4 / 8 GB |
| monitoring01 | Monitoring / Logs | 2 / 4 GB |
| client01 | Client-Test | 1 / 1 GB |
| iot01 | OT-Test | 1 / 1 GB |
| guest01 | Gast-Test | 1 / 1 GB |

Richtwerte: 13 vCPU und 19 GB RAM insgesamt, zuzüglich Host-Overhead. WANs virtuell simulieren. Vagrant-Managementnetz darf Isolationstests nicht umgehen; Testverkehr muss explizit über die vorgesehenen Interfaces laufen.

Vorgesehene Ansible-Rollen: baseline, hardening, networking, nftables, multiwan, vpn, dns, dhcp, ntp, greenbone, suricata, monitoring, logging, backup. Rollen erst bei Bedarf implementieren. Secrets mit Ansible Vault oder SOPS schützen, Schlüssel separat verwahren.

## 9. Abnahmetests

| Test | Erwartung |
|---|---|
| Gast zu Management | Keine Verbindung |
| OT zu Internet | Keine Verbindung |
| Kamera zu Internet | Keine Verbindung |
| Management zu autorisiertem Host | SSH möglich |
| WAN zu Management | Keine Verbindung |
| VPN-Ausfall / Boot / Restart | Kein ungewollter WAN-Verkehr |
| DNS und IPv6 | Keine Leaks |
| Starlink-Ausfall | Mobilfunk-Failover mit VPN |
| Beide WANs ausgefallen | Lokale Dienste verfügbar |
| PQC | Tatsächlich ausgehandeltes Verfahren nachweisbar |
| Greenbone | Nur definierte Ziele erreichbar |
| Zweiter Ansible-Lauf | Keine unbeabsichtigten Änderungen |
| Restore | Wiederherstellung auf frischem System möglich |

Negative Netzwerktests benötigen positive Kontrolltests, damit ein ausgefallener Zielhost nicht fälschlich als erfolgreiche Isolation gilt.

## 10. Betrieb und Wiederherstellung

| Intervall | Tätigkeit |
|---|---|
| Kontinuierlich | WAN / VPN / Systemzustand überwachen |
| Täglich | Feed-Updates, Backups, Sicherheitsmeldungen |
| Wöchentlich | Greenbone, Drift-Prüfung, Patch-Bewertung |
| Monatlich | Firewall-Audit und Failover-Test |
| Quartalsweise | Restore-Test |
| Halbjährlich | Kryptografie und Architektur überprüfen |

Kritische Updates nicht bis zum nächsten Regeltermin aufschieben. Backup-Kopien offline halten. Konfiguration, Daten und Wiederherstellungsschlüssel sichern. Bei Gateway-Ausfall bleibt ein Single Point of Failure für Internet und Inter-VLAN-Routing bestehen; lokale manuelle Gebäudefunktionen müssen unabhängig bleiben.

```mermaid
flowchart TD
    FAIL[Systemausfall] --> LOCAL[Lokale Bedienung sicherstellen]
    LOCAL --> HW[Ersatzhardware oder VM bereitstellen]
    HW --> BASE[Vertrauenswürdiges Basisimage]
    BASE --> GIT[Geprüften Git Stand laden]
    GIT --> SEC[Secrets aus separater Sicherung]
    SEC --> DEP[Ansible Provisionierung]
    DEP --> DATA[Daten wiederherstellen]
    DATA --> TEST[BATS und Funktionsprüfung]
    TEST --> LIVE[Kontrollierte Inbetriebnahme]
```

## 11. Offene Entscheidungen

- Konkrete Gateway-Hardware und Betriebssystemversion.
- Mobilfunkanbieter, eSIM-Verfahren, Empfang und Antenne.
- Starlink-Tarif, Hardware und Bypass-Unterstützung.
- Nachweis der NordLynx-PQC-Funktion als Gateway.
- Tatsächliche Vagrant-Provider- und Inventory-Schnittstellen.
- Standort der Technik, Glasfaserwege, USV und Strombedarf.
- Adressplan, konkrete OT-Protokolle, Backup-Ziele und Wiederherstellungszeiten.
- Ob optionale Quarantänezone, Fernwartung und IPS überhaupt benötigt werden.

Keine zusätzliche Komponente ohne begründeten Nutzen. Architekturentscheidungen und Abweichungen werden in Git dokumentiert.
