# Rethink lokaal gebruiken

## Bewezen compatibiliteit

De LG P12SND is gekoppeld als `RAC_056905_WW`, type `401`, firmware `55702`, via ThinQ2 `4.9`. De module gebruikt TCP `443` voor HTTPS-provisioning en TCP `8885` voor MQTT over TLS. Na een herstart van alleen Rethink verbond de module zelfstandig opnieuw en stuurde zij nieuwe apparaatframes.

Home Assistant maakte 31 MQTT-entiteiten aan. In koelbedrijf bevestigden zowel de LG-module als Home Assistant de standen `80%`, `60%`, `40%` en `off` van **Active Energy Control**. `off` heft de limiet op. De regeling werd getest bij weinig koelvraag. De meting bewijst de terugmelding van de geselecteerde limiet. Voor een vergelijking van werkelijk elektrisch vermogen onder belasting is een aparte vermogensmeting nodig.

## Installatie en netwerk

1. Voeg `https://github.com/BartvdPol/rethink` toe aan de Home Assistant App Store en installeer **Rethink – LG ThinQ Local Server**.
2. Vul `hostname`, `mqtt_host`, `mqtt_port`, `mqtt_user` en `mqtt_password` in. Gebruik een eigen account op dezelfde broker als Home Assistant. Hier is dat `192.168.178.52:1883`. Deze brokerverbinding gebruikt lokaal MQTT zonder TLS.
3. Laat de IoT-Wi-Fi Pi-hole op `192.168.178.50` gebruiken. De twee lokale A-records hieronder wijzen naar HAOS. Houd publieke AAAA-antwoorden voor deze namen weg van de module en houd de WAN-blokkade actief.

   | Naam | A-record | Doel |
   | --- | --- | --- |
   | `common.lgthinq.com` | `192.168.178.48` | ThinQ2 HTTPS-provisioning |
   | `rethink.lgthinq.com` | `192.168.178.48` | Geadverteerde HTTPS- en MQTTS-server |

4. Open **Rethink** via Home Assistant Ingress. Zet **Starten bij opstarten** en **Watchdog** aan. Poorten `443` en `8885` zijn voor het lokale netwerk. De beheerpoort `44401` blijft intern. WAN-portforwarding en handmatige hostpoortreserveringen zijn overbodig.

## Lokale provisioning

Op de Windows-laptop staat het geteste offline pakket in WSL onder `~/.local/share/rethink-provisioning/v0.1.6`. Het bevat de vastgelegde bron, het offline uitvoerbestand en de launcher. De launcher controleert de wifiroute, kan via Windows Node of WSL Node uitvoeren en leest het wachtwoord verborgen via standaardinvoer.

1. Houd op de **AKB76044811** voor de P12SND.NS0 **Aan/Uit circa drie seconden** ingedrukt. Verbind de Windows-wifi met het tijdelijke LG-netwerk. Gebruik bij een afwijkende afstandsbediening de bijbehorende LG-handleiding. [LG-productblad](https://cms.intermetal.bg/storage/uploads/2025/03/14/67d3e6ab00090RAC---P12SND---PDB.pdf#page=33)
2. Voer in WSL `~/.local/share/rethink-provisioning/v0.1.6/pair.sh` uit. Vul de gewone IoT-SSID in en typ het wachtwoord bij de verborgen prompt. Als de gateway afwijkt, geef het IPv4-gatewayadres van de wifi-adapter mee.
3. Keer terug naar het gewone netwerk en controleer of het toestel in Rethink en Home Assistant verschijnt. Bij een fout vóór `getDeviceInfo` controleer je de tijdelijke wifi en gateway. Na `releaseDev` controleer je DHCP, Pi-hole, HTTPS op `443` en MQTT over TLS op `8885`. Bij `unknown_ca` controleer je welke CA de module ophaalt en bewaart. Een fabrieksreset of het uitschakelen van TLS-validatie hoort niet bij deze procedure.

Op een andere laptop is de [upstream-provisioningtool](https://github.com/anszom/rethink/blob/e1ebe57ee8e66b4444800fa752e3192f5832b930/rethink-setup.ts) beschikbaar. Haal commit `e1ebe57ee8e66b4444800fa752e3192f5832b930` en de lockfile-dependencies op met `npm ci --ignore-scripts` vóór de wissel naar het LG-netwerk. De upstream CLI gebruikt procesargumenten en kan apparaatdetails in de uitvoer tonen. Gebruik het lokale offline pakket als verborgen wachtwoordinvoer en gefilterde uitvoer nodig zijn.

## Certificaten, back-up en herstel

De lokale RSA-4096 CA gebruikt SHA-256, kritieke `CA:TRUE` en `Key Usage` met `keyCertSign` en `cRLSign`, plus een subject- en authority-key-ID. Rethink levert afzonderlijke RSA-2048 TLS-servercertificaten met DNS-SAN en `serverAuth`. Het toestel haalt de trust anchor op via HTTPS. Uitgegeven certificaten verlopen uiterlijk op de einddatum van de CA, hier **15 december 2036**. Deze installatie heeft geen automatische verloopmelding. De app-watchdog controleert de lokale beheerinterface. Controleer de einddatum bij app-onderhoud en plan een vervanging ruim voor die datum, zodat er tijd is om de nieuwe trust anchor met het toestel te verifiëren.

Maak vóór een update een afgeschermde back-up van de app en houd ook de Home Assistant-back-up actueel. De Supervisor bewaart bij een update met dezelfde repo en appslug `/data/ca.cert`, `/data/ca.key` en `/data/options.json`. De launcher bouwt `/data/config.json` opnieuw uit die opties. Rethink bouwt zijn lijst van verbonden apparaten opnieuw op uit de ThinQ2-apparaat-ID. Home Assistant bewaart zijn apparaat- en entiteitsregister afzonderlijk. Houd de MQTT-prefixen en apparaat-ID stabiel om de bestaande entiteiten te behouden.

Controleer na een update de CA-fingerprint, `HA mqtt connection established` in de app-log en de beschikbaarheid van het bestaande LG-apparaat. Herstel bij een mislukte update de vorige compatibele appversie en dezelfde persistente data. Voor lokaal herstel van de gekoppelde installatie bestaat de afgeschermde kopie `post-pairing-1.0.14.tar`. Gebruik voor een reeds gekoppeld toestel de CA die het toestel vertrouwt. De pre-migratiekopie bevat de vorige CA. Bewaar alle back-ups afgeschermd omdat ze de private key en MQTT-instellingen bevatten.

## Home Assistant en ProtoART

Gebruik de bestaande ProtoART-bediening voor basisfuncties. Rethink biedt aanvullende functies via het apparaat **LG Air Conditioner**. In Home Assistant wordt `select.lg_air_conditioner_active_energy_control` beschikbaar zodra de airco aan staat in koelmodus. De gewone ProtoART-schakelaar voor energiebesparing biedt een binaire instelling. Laat een automatisering de energiebesparing via één bedienpad aansturen, zeker zolang de interactie tussen beide energiefuncties niet is gemeten. [ProtoART MQTT-referentie](https://protoart.net/knowledgebase/lg_cnremo_ata_wifi_http_api_mqtt_topics/)

| Domein | Entiteiten, met prefix `lg_air_conditioner` | Vergelijking |
| --- | --- | --- |
| `climate` | `lg_air_conditioner` | Overlap voor aan/uit, modus, setpoint, fan en swing. |
| `button` | `reset_filter_usage` | Aanvullend filterbeheer. |
| `number` | `sleep_timer`, `turn_off_timer`, `turn_on_timer` | Aanvullende timers op het toestel. |
| `select` | `active_energy_control`, `auto_dry_fan` | Aanvullende vermogensstanden en Auto Dry-ventilatorsnelheid. |
| `sensor` | `auto_dry_remaining`, `capacity_nominal`, `eev_opening`, `fan_rpm`, `filter_life_time`, `filter_usage_last_reset`, `filter_used_time`, `odu_air_temperature`, `odu_hex_temperature`, `pipe_gas_temperature`, `pipe_liquid_temperature`, `power` | Aanvullende LG-metingen. Nominaal vermogen verschilt van de actuele ProtoART-capaciteit. De leidingtemperaturen komen uit verschillende benoemde meetpunten. |
| `sensor` | `error_code`, `humidity` | Overlap. De luchtvochtigheid kan uit een andere sensor komen. |
| `switch` | `auto_dry` | Overlap. |
| `switch` | `ai_air`, `beep`, `goodsleep`, `goodsleep_adjusts_operation`, `goodsleep_adjusts_temperature`, `jet_cool`, `low_heating`, `soft_air`, `window_detection` | Aanvullende functies volgens Discovery. Verschillende schakelaars zijn alleen beschikbaar in een toepasselijke modus. |
