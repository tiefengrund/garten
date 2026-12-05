# Mobilfunkanbindung – Hacienda

Stand: 05.12.2026 · Planungsstand, noch keine HF-Messung

## Ziel und Architektur

Primärer WAN-Uplink über Telekom LTE/5G, zunächst mit GL.iNet Spitz AX (GL-X3000), NordVPN und später separatem Linux-Security-Gateway. Starlink bleibt eine optionale Redundanz. Die lokale Infrastruktur bleibt unabhängig vom WAN. Provisionierung und Konfiguration erfolgen perspektivisch über Ansible; Zugangsdaten gehören nicht ins öffentliche Repository.

## Standort und Streckenmessung

Der betrachtete Sendestandort liegt auf dem Cottaer Spitzberg. Nach eigener Beobachtung besteht eine freie Sichtlinie. Die tatsächliche Funkfeldqualität und die Freiheit der Fresnelzone sind noch zu prüfen.

![Sendemast am Cottaer Spitzberg](images/mobilfunk/sendemast.webp)

![Entfernungs- und Azimutmessung in Google Earth](images/mobilfunk/streckenmessung.webp)

| Parameter | Wert |
|---|---:|
| Horizontale Entfernung (Linienmessung) | 4.277,39 m |
| Ground Length (Linienmessung) | 4.277,76 m |
| Azimut Mast → Hacienda | ca. 145,8° |
| Gegenazimut Hacienda → Mast | ca. 325,8° |
| Pfadmessung (separate Messung) | 4.301,70 m |
| Distanz laut Höhenprofil | 4,33 km |
| Geländehöhe am Profilanfang | 369 m |
| Gelände Minimum / Mittel / Maximum | 259 / 317 / 373 m |
| Höhengewinn / Höhenverlust laut Profil | 151 / −181 m |
| Höhendifferenz der Profilendpunkte | ca. −30 m |
| Maximale Steigung / Gefälle | 33,8 / −31,5 % |
| Mittlere Steigung / Gefälle | 6,5 / −8,2 % |

Die Linien- und Pfadmessungen sind nicht identisch; für die folgenden HF-Berechnungen wird die horizontale Linienentfernung verwendet. Höhenbezug und genaue Antennenpositionen sind nicht verifiziert.

![Geländeprofil der Funkstrecke](images/mobilfunk/hoehenprofil.webp)

## Freiraumdämpfung und Fresnelzone

Berechnungsgrundlage: d = 4.277,39 m, c = 299.792.458 m/s, λ = c/f.

- FSPL = 20 log10(4πd/λ), in dB.
- Erste Fresnelzone: r₁ = √(λ d₁ d₂ / (d₁+d₂)).
- In Streckenmitte: r₁ = √(λd/4).
- Planungsrichtwert: mindestens 60 % des ersten Fresnelradius frei halten.

| Frequenz (MHz) | FSPL (dB) | Fresnelradius Mitte (m) | 60 % (m) |
|---:|---:|---:|---:|
| 700 | 101,97 | 21,40 | 12,84 |
| 800 | 103,13 | 20,02 | 12,01 |
| 900 | 104,16 | 18,87 | 11,32 |
| 1800 | 110,18 | 13,35 | 8,01 |
| 2100 | 111,52 | 12,36 | 7,41 |
| 2600 | 113,37 | 11,10 | 6,66 |
| 3500 | 115,95 | 9,57 | 5,74 |

Die Werte sind theoretische Freiraumwerte, keine Messwerte. Die Tabelle verwendet nominelle Vergleichsfrequenzen; die später erfassten konkreten NR-Frequenzen stehen im Kapitel Standortaufklärung.

## Gelände und Antennenhöhe

Das Profil zeigt eine Senke bei etwa 1,9 km und einen Geländeanstieg bei 2,2–2,6 km. Insbesondere dort ist die Vegetationshöhe zu berücksichtigen. Als erste Modellannahme dienen 40 m Antennenhöhe am Mast und 5 m an der Hacienda; beide sind unvermessen. Bei angenommenen Geländehöhen von 369 und 339 m ergibt sich eine Sichtlinie zwischen 409 und 344 m. Eine belastbare Fresnelprüfung benötigt ein georeferenziertes Höhenprofil, tatsächliche Antennenhöhen, Vegetation und gegebenenfalls Erdkrümmung/Refraktion. Bei effektivem Erdradius 4/3 des realen Erdradius beträgt die Erdkrümmungsüberhöhung in Streckenmitte etwa 0,27 m.

## Funktechnische Standortaufklärung (CellMapper)

Stand der Auswertung: 05.12.2026. Grundlage sind vier bereitgestellte CellMapper-Screenshots; keine unabhängige Betreiberbestätigung oder eigene Funkmessung.

| Parameter | Wert |
|---|---|
| Betreiber (MCC/MNC 262/01) | Deutsche Telekom |
| Region | 32200 |
| gNB ID | 83008972 |
| Typ | Macro / NR |
| System Subtype | SA (alle sechs erfassten Zellen) |
| Bänder | n1, n28 |
| First Seen | 20.07.2023 |
| Last Seen | 08.09.2026 |
| Last Generated | 08.09.2026, 17:22 |
| Standort | Cottaer Spitzberg, Dohma, Sachsen |

### Frequenzen und Funkstreckenberechnung

Frequenzangaben laut CellMapper; FSPL und Fresnelradius neu berechnet für 4.277,39 m. Die Kanalbandbreiten sind unbekannt.

| Band | Duplex | NR-ARFCN | UL (MHz) | DL (MHz) | Duplexabstand (MHz) |
|---|---|---:|---:|---:|---:|
| n1 | FDD | 431070 | 1965,35 | 2155,35 | 190 |
| n28 | FDD | 154570 | 717,85 | 772,85 | 55 |

| Band / Richtung | FSPL (dB) | Fresnelradius Mitte (m) | 60 % (m) |
|---|---:|---:|---:|
| n1 UL | 110.94 | 12.77 | 7.66 |
| n1 DL | 111.74 | 12.20 | 7.32 |
| n28 UL | 102.19 | 21.13 | 12.68 |
| n28 DL | 102.83 | 20.37 | 12.22 |

Der Freiraumdämpfungsvorteil von n28 gegenüber n1 beträgt im Downlink rund 8,9 dB. Daraus allein folgt keine Empfangsleistungs- oder Durchsatzprognose.

### Funkzellendaten

| Cell | Cell Identifier | PCI | Band | Richtung | Max. RSRP (dBm) | Max. SS RSRQ (dB) | Max. SS SNR (dB) | First Seen | Last Seen |
|---:|---:|---:|---|---|---:|---:|---:|---|---|
| 0 | 21250296832 | 940 | n1 | NE 35° | -93 | -11 | 21 | 20.07.2023 | 08.09.2026 |
| 1 | 21250296833 | 941 | n1 | NW 311° | -82 | -11 | 20 | 04.08.2023 | 08.08.2025 |
| 2 | 21250296834 | 939 | n1 | S 186° | -98 | -7 | 12 | 04.08.2023 | 08.08.2025 |
| 3 | 21250296835 | 699 | n28 | NE 50° | -100 | -11 | 25 | 16.03.2024 | 08.09.2026 |
| 4 | 21250296836 | 700 | n28 | S 178° | -100 | – | – | 22.03.2026 | 22.03.2026 |
| 5 | 21250296837 | 701 | n28 | NW 310° | -90 | -10 | 32 | 31.01.2024 | 17.09.2025 |

Fehlende Werte sind nicht im Screenshot angegeben. Maximalwerte stammen aus Nutzermessungen, nicht vom Grundstück, und müssen nicht gleichzeitig gemessen worden sein.

### Sektorbezug zur Hacienda

Azimut Mast → Hacienda: ca. 145,8°; Gegenazimut: ca. 325,8°. Wahrscheinliche Kandidaten: Cell 2 (n1, PCI 939, Winkelabweichung 40,2°) und Cell 4 (n28, PCI 700, Winkelabweichung 32,2°). CellMapper-Richtungen sind Schätzungen, keine verifizierten Antennenazimute. Sektorbreite, Downtilt und tatsächliche Abdeckung bleiben offen.

```mermaid
flowchart TD
    M[Telekom gNB 83008972] --> NE[NE: n1 35° / n28 50°]
    M --> NW[NW: n1 311° / n28 310°]
    M --> S[S: n1 186° / n28 178°]
    S -. wahrscheinliche Versorgung .-> H[Hacienda: 145,8° / 4,28 km]
```

### Konsequenzen für die Inbetriebnahme

GL-X3000 unterstützt n1 und n28. Automatische Bandwahl und getrennte Bandtests durchführen; PCI und Cell-ID kontrollieren (Band-Locking allein erzwingt keine bestimmte Zelle). SA-Verfügbarkeit mit Tarif, SIM und Firmware prüfen. Carrier Aggregation nur bei Unterstützung durch Netz und Modem testen. n78 ist in den vorliegenden Daten nicht belegt; das schließt einen späteren Ausbau nicht aus.

### Originalnachweise

![CellMapper: Basisstation und Cell 0](images/mobilfunk/cellmapper-station-cell0.webp)

![CellMapper: Cell 1 und 2](images/mobilfunk/cellmapper-cell1-2.webp)

![CellMapper: Cell 3 und 4](images/mobilfunk/cellmapper-cell3-4.webp)

![CellMapper: Cell 5](images/mobilfunk/cellmapper-cell5.webp)

## Hardware und Betrieb

Planungskandidat GL-X3000: LTE/5G, vier Mobilfunkantennen (4×4 MIMO, bandabhängig), zwei WLAN-Antennen (2×2 MIMO), OpenWrt-basierte Firmware, Dual-SIM, Multi-WAN, 2,5-Gbit-WAN, WireGuard. Die konkrete NordVPN-Konfiguration und ein etwaiger PQC-Support sind zu verifizieren. Zunächst mit Serienantennen messen; bei Bedarf externe gerichtete 4×4-MIMO-Antenne (z. B. Poynting XPOL-24) prüfen. Kabeldämpfung, Polarisation, Blitzschutz und Potentialausgleich berücksichtigen.

Bisherige Planungswerte (Herstellerangaben hier nicht erneut verifiziert): Leistungsaufnahme unter 14 W, Versorgung 9–36 V DC, Netzteil 12 V / 2,5 A; Leerlauf geschätzt 5–8 W. Bei 10 W Dauerlast: 87,6 kWh/Jahr bzw. 30,66 EUR/Jahr bei 0,35 EUR/kWh. Eine geeignete DC-USV ist optional.

Telekom PlusKarte Data: 14,95 EUR/Monat, ggf. 24 Monate je 5 EUR Rabatt (9,95 EUR/Monat). Hauptvertrag mit unbegrenztem Volumen; Übertragung auf Zusatzkarte und Rabatt vor Bestellung bestätigen. Hardwarebudget: Router ca. 400 EUR, optionale Antenne ca. 250 EUR (Schätzwerte).

## Messplan

| Messgröße | Orientierungswert für sehr guten Empfang |
|---|---|
| RSRP | ≥ −80 dBm |
| RSRQ | ≥ −10 dB |
| SINR | ≥ 20 dB |
| CQI | 13–15 |
| MIMO-Rank | möglichst 4, sofern unterstützt |

Richtwerte sind keine Abnahmekriterien und hängen von Funkstandard und Band ab. Zusätzlich PCI, Cell-ID, EARFCN/NR-ARFCN, Band, Kanalbandbreite, Carrier Aggregation, SA/NSA, Uplink/Downlink, RTT, Jitter, Paketverlust und VPN-Durchsatz erfassen. Messungen zu verschiedenen Tageszeiten und an verschiedenen Antennenpositionen durchführen. Optional Messwerte in Grafana visualisieren.

## Offene Punkte und Linkbudget

- [x] Telekom anhand CellMapper (262/01) identifiziert; n1 und n28 erfasst.
- [ ] Betreiber und aktuelle Funkzellen durch Modem-Messungen bzw. weitere Standortdaten bestätigen.
- [ ] Frequenzbänder, Sektorazimut, Downtilt und Antennenhöhe ermitteln.
- [ ] Geländedaten und Vegetation prüfen.
- [ ] Empfang mit Serienantennen messen; externe Antenne nur bei Bedarf beschaffen.
- [ ] NordVPN, Failover und Wiederanlauf testen.

Ein vollständiges Linkbudget ist noch nicht möglich. Grundgleichung: P_RX = EIRP_TX − FSPL − L_zusätzlich + G_RX − L_RX, alle Größen in dB bzw. dBm. EIRP, tatsächlicher Antennengewinn, Kabelverluste, Sektorcharakteristik und Zusatzdämpfung fehlen. Uplink separat betrachten. Gesamt-EIRP darf nicht ungeprüft als Referenzsignal-EIRP für eine RSRP-Prognose verwendet werden.

## Quellen und Veröffentlichung

Grundlage: drei vom Eigentümer bereitgestellte Google-Earth-Screenshots vom 05.12.2026 und eigene Freiraumberechnung. Ergänzt durch vier bereitgestellte CellMapper-Screenshots. Keine unabhängige externe Standortrecherche durchgeführt. Auch für die CellMapper-Abbildungen sind die Nutzungsrechte vor Veröffentlichung zu prüfen. Die Originalbilder enthalten Standortinformationen und Google-Earth-/Airbus-Bildmaterial. Vor Veröffentlichung in einem öffentlichen GitHub-Repository Standortdaten und Nutzungsrechte prüfen; gegebenenfalls nur privat ablegen oder durch freigegebene, anonymisierte Darstellungen ersetzen.
