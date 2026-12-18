# Rethink lokaal gebruiken

## App en MQTT

Werk een bestaande installatie bij via de App Store zodat de Supervisor dezelfde app en `/data` hergebruikt. Maak vooraf een gedeeltelijke appback-up. Daarin staan de MQTT-instellingen en de CA waarmee gekoppelde apparaten de server vertrouwen. Bewaar die back-up afgeschermd.

Stel bij een nieuwe installatie `hostname` in op `rethink.lgthinq.com` en vul `mqtt_host`, `mqtt_port`, `mqtt_user` en `mqtt_password` in. Gebruik dezelfde broker als de MQTT-integratie van Home Assistant, met een eigen account voor Rethink. In deze installatie is dat `192.168.178.52:1883`. MQTT op 1883 tussen app en broker gebruikt geen TLS. Houd die verbinding op het vertrouwde lokale netwerk.

Open **Rethink** via het Home Assistant-zijpaneel. Zet **Starten bij opstarten** en **Watchdog** aan. De watchdog controleert of de beheerinterface antwoordt. Controleer daarnaast na een update in het app-log of `HA mqtt connection established` verschijnt.

## DNS en netwerk

Laat de IoT-Wi-Fi via DHCP Pi-hole gebruiken. In deze installatie is Pi-hole `192.168.178.50`. De lokale A-records voor `common.lgthinq.com` en `rethink.lgthinq.com` wijzen beide naar HAOS op `192.168.178.48`. Controleer beide namen vanaf het IoT-netwerk en controleer bij dual-stack ook dat er geen bruikbaar publiek AAAA-antwoord terugkomt.

De Wi-Fi-module heeft voor deze ThinQ2-configuratie lokaal TCP 443 (provisioning op `common.lgthinq.com`) en TCP 8885 (apparaat-MQTT over TLS op `rethink.lgthinq.com`) naar HAOS nodig. De HTTPS-route adverteert expliciet 8885. De native upstream-app gebruikt standaard 8883, die op deze HAOS-host al bezet is. [Upstream meldt](https://github.com/anszom/rethink/issues/266) dat sommige RAC-firmware een afwijkende poort negeert. Controleer dus na provisioning op welk poortnummer de eigen module werkelijk probeert te verbinden. ThinQ2 gebruikt voor deze koppeling geen multicast-discovery. ThinQ1 en Whisen kunnen een andere hostnaam of andere apparaatpoorten vereisen. Voeg pas een DNS-record of poort toe als de netwerkobservatie en het vastgestelde protocol daar aanleiding toe geven. Houd WAN-toegang voor de module geblokkeerd en beperk toegang tot deze poorten tot vertrouwde clients en de noodzakelijke IoT-apparaten. Publiceer deze poorten niet op internet. Het beheer loopt via Home Assistant Ingress op de interne containerpoort 44401. De ThinQ1-listeners en onversleutelde apparaat-MQTT zijn uitgeschakeld. Voor deze poortconfiguratie zijn geen tijdelijke hostpoortreserveringen nodig. De Docker-publicatie kan ook via IPv6 luisteren. Controleer de WAN-firewall en eventuele vrijgaven afzonderlijk. Houd DNS-overrides beperkt tot de exacte namen en, waar mogelijk, tot het IoT-netwerk.

Nieuwe Rethink-CA's bevatten de kritieke X.509-extensie `Key Usage` voor het ondertekenen van certificaten en intrekkingslijsten. Een bestaande CA en private key worden hergebruikt. Uitgegeven server- en apparaatcertificaten verlopen uiterlijk op de einddatum van de CA. Een oude CA zonder deze extensie kan bij strikte OpenSSL-clients worden geweigerd. Opnieuw uitgeven met dezelfde private key verandert nog steeds het certificaat en de fingerprint en vraagt om een geplande migratie van de trust anchor.

## LG P12SND koppelen

1. Controleer eerst of de bestaande ProtoART-entiteiten beschikbaar blijven. Laat ProtoART en de bijbehorende MQTT-instellingen actief. Controleer of de originele LG-module bereikbaar is voor lokale Wi-Fi-provisioning.
2. Haal de upstream-tool op een laptop met Wi-Fi en Node.js 20 of hoger op, terwijl de laptop nog internet heeft.

   ```bash
   git clone https://github.com/anszom/rethink.git
   cd rethink
   git checkout --detach e1ebe57ee8e66b4444800fa752e3192f5832b930
   npm ci --ignore-scripts
   ```

3. Zet de LG-module in Wi-Fi-koppelmodus met de afstandsbediening. Voor de P12SND.NS0 met afstandsbediening AKB76044811 vermeldt [LG’s technische productblad](https://cms.intermetal.bg/storage/uploads/2025/03/14/67d3e6ab00090RAC---P12SND---PDB.pdf#page=33) circa drie seconden op de aan-uitknop. Kijk of de Wi-Fi-indicator knippert of er een tijdelijk LG-netwerk verschijnt. De exacte SSID hangt af van de module. Gebruik de handleiding van jouw afstandsbediening als die afwijkt. Verbind de laptop met het tijdelijke LG-netwerk en gebruik het gatewayadres dat de laptop daarop krijgt. Meestal is dit `192.168.120.254`. Herstel de verbinding met het gewone netwerk na het koppelen. De tool werkt via de tijdelijke LG-Wi-Fi en vereist geen LG-app, account of werkende internetverbinding tijdens de provisioning. Begin met de bestaande WAN-blokkade. Een fabrieksreset is geen onderdeel van deze stappen.
4. Voer lokaal in Bash het volgende uit. Het Wi-Fi-wachtwoord staat tijdens de uitvoering in de procesargumenten. Gebruik hiervoor een vertrouwde laptop.

   ```bash
   read -rp 'Gateway LG: ' LG_GATEWAY
   read -rp 'IoT-SSID: ' LG_SSID
   read -rsp 'IoT-wachtwoord: ' LG_WIFI_PASSWORD
   printf '\n'
   ./node_modules/.bin/tsx rethink-setup.ts "$LG_GATEWAY" "$LG_SSID" "$LG_WIFI_PASSWORD"
   unset LG_WIFI_PASSWORD
   ```

5. Noteer bij ThinQ2 uit de lokale tool alleen `protocolVer`, `deviceType`, module- of firmwareversie en de laatst geslaagde stap. Deel geen onbewerkte uitvoer. De tool kan apparaat-ID's en cryptografische gegevens tonen. Na `releaseDev` moet de module zich aanmelden op het IoT-netwerk en in Rethink verschijnen. Een succesregel van het script alleen is onvoldoende. Bij een time-out vóór `setDeviceInfo` controleer je de tijdelijke Wi-Fi en de gateway. Na succesvolle `releaseDev` controleer je in deze volgorde DHCP, de Pi-hole-querylog voor de LG-module, TLS op 443 en apparaat-MQTT op de werkelijk gebruikte poort. De tool probeert meerdere protocollen en de succesregel alleen identificeert de gebruikte protocolvariant niet. Herhaal de provisioning pas nadat de foutfase bekend is.
6. Open het Rethink-paneel en noteer de gerapporteerde model-ID en beschikbare entiteiten. Controleer eerst alleen status en temperatuur. Test daarna één afzonderlijk commando via Rethink en controleer of ProtoART dezelfde wijziging terugmeldt. Laat bestaande automatiseringen vooralsnog hun huidige ProtoART-entiteiten gebruiken. Controleer de firewalllogs voor de LG-module tijdens koppeling en normaal bedrijf.

## Active Energy Control

Upstream ondersteunt Active Energy Control bij airco's die de bijbehorende capability melden. Rethink biedt dan in koelbedrijf een select-entiteit met `off`, `80%`, `60%` en `40%`. `off` schakelt de begrenzing uit. De driver biedt geen afzonderlijk commando voor 100%. Bij sommige apparaten voegt hij AI Plus aan dezelfde select-entiteit toe. De MQTT Discovery-configuratie bepaalt de exacte entiteit, status- en commandotopics. Discovery wordt opnieuw gepubliceerd na brokerreconnect en wanneer Home Assistant meldt dat het online is. Status en beschikbaarheid worden retained gepubliceerd. Gebruik Home Assistant om te bedienen en stuur geen retained commando's. De P12SND-productdocumentatie beschrijft energieregeling, maar de exacte ThinQ-model-ID, firmware-capabilities en beschikbare Rethink-entiteiten moeten op dit toestel nog worden vastgesteld. Test pas na succesvolle koppeling met de airco aan in koelbedrijf. Controleer de terugmelding in Rethink en op het toestel en zet de instelling na de proef terug.

[ProtoART documenteert](https://protoart.net/knowledgebase/lg_cnremo_ata_wifi_http_api_mqtt_topics/) een binaire MQTT-instelling voor energiebesparing. Rethink kan daarnaast de afzonderlijke vermogenslimieten aanbieden wanneer de LG-module die capability bevestigt.

De upstream-driver kan afhankelijk van de capabilities ook AI Air, Soft Air, raamdetectie, jaloezieën, filters, timers, vermogen en energie aanbieden. Het geplande energiebudget van LG (AI kW Manager) is een afzonderlijke functie. Verifieer welke functies het toestel werkelijk meldt voordat je ze in automatiseringen gebruikt.

### Acceptatie op het toestel

Bewaar vooraf de huidige modus, aan-uitstatus, ventilatorsnelheid, temperatuur en eventuele energie-instelling. Bedien basisfuncties vooralsnog via ProtoART en voeg Rethink alleen toe voor bevestigde extra functies. Gebruik tijdens de test één bedienpad tegelijk. Controleer na elk commando de fysieke reactie en de terugmelding van beide integraties. Test verbinding en beschikbaarheid na een Rethink-herstart vóór de originele instellingen worden hersteld. De driver kan een eerder gekozen limiet bij terugkeer in koeling opnieuw sturen zolang Rethink die keuze onthoudt. Controleer gedrag na een procesherstart afzonderlijk.

Test de energielimieten alleen wanneer de select-entiteit daadwerkelijk verschijnt en koelen actief is. Vergelijk elke instelling met de indicatie of terugmelding van het toestel. Een bevestigde MQTT-status bewijst welk niveau de module terugmeldt. Voor de werkelijke begrenzing van het elektrische ingangsvermogen is een geschikte bestaande vermogensmeting onder vergelijkbare omstandigheden nodig. Test geen onbekende protocolcommando's. Controleer tegen het einde van deze test ook de FRITZ!Box-blokkade en queries van de module op eventuele aanvullende bestemmingen.
