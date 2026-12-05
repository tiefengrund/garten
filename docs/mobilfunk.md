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

Die Werte sind theoretische Freiraumwerte, keine Messwerte. Die Frequenzen sind Kandidaten, keine bestätigten Bänder des Standorts.

## Gelände und Antennenhöhe

Das Profil zeigt eine Senke bei etwa 1,9 km und einen Geländeanstieg bei 2,2–2,6 km. Insbesondere dort ist die Vegetationshöhe zu berücksichtigen. Als erste Modellannahme dienen 40 m Antennenhöhe am Mast und 5 m an der Hacienda; beide sind unvermessen. Bei angenommenen Geländehöhen von 369 und 339 m ergibt sich eine Sichtlinie zwischen 409 und 344 m. Eine belastbare Fresnelprüfung benötigt ein georeferenziertes Höhenprofil, tatsächliche Antennenhöhen, Vegetation und gegebenenfalls Erdkrümmung/Refraktion. Bei effektivem Erdradius 4/3 des realen Erdradius beträgt die Erdkrümmungsüberhöhung in Streckenmitte etwa 0,27 m.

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

- [ ] Telekom als Betreiber am Standort bestätigen (EMF-Datenbank, CellMapper und Modem-Messungen).
- [ ] Frequenzbänder, Sektorazimut, Downtilt und Antennenhöhe ermitteln.
- [ ] Geländedaten und Vegetation prüfen.
- [ ] Empfang mit Serienantennen messen; externe Antenne nur bei Bedarf beschaffen.
- [ ] NordVPN, Failover und Wiederanlauf testen.

Ein vollständiges Linkbudget ist noch nicht möglich. Grundgleichung: P_RX = EIRP_TX − FSPL − L_zusätzlich + G_RX − L_RX, alle Größen in dB bzw. dBm. EIRP, tatsächlicher Antennengewinn, Kabelverluste, Sektorcharakteristik und Zusatzdämpfung fehlen. Uplink separat betrachten. Gesamt-EIRP darf nicht ungeprüft als Referenzsignal-EIRP für eine RSRP-Prognose verwendet werden.

## Quellen und Veröffentlichung

Grundlage: drei vom Eigentümer bereitgestellte Google-Earth-Screenshots vom 05.12.2026 und eigene Freiraumberechnung. Keine externe Standortrecherche durchgeführt. Die Originalbilder enthalten Standortinformationen und Google-Earth-/Airbus-Bildmaterial. Vor Veröffentlichung in einem öffentlichen GitHub-Repository Standortdaten und Nutzungsrechte prüfen; gegebenenfalls nur privat ablegen oder durch freigegebene, anonymisierte Darstellungen ersetzen.
