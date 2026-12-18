# Rethink lokaal gebruiken

## App en MQTT

Werk een bestaande installatie bij via de App Store zodat de Supervisor dezelfde app en `/data` hergebruikt. Maak vooraf een gedeeltelijke appback-up. Daarin staan de MQTT-instellingen en de CA waarmee gekoppelde apparaten de server vertrouwen. Bewaar die back-up afgeschermd.

Stel bij een nieuwe installatie `hostname` in op `rethink.lgthinq.com` en vul `mqtt_host`, `mqtt_port`, `mqtt_user` en `mqtt_password` in. Gebruik dezelfde broker als de MQTT-integratie van Home Assistant, met een eigen account voor Rethink. In deze installatie is dat `192.168.178.52:1883`. MQTT op 1883 tussen app en broker gebruikt geen TLS. Houd die verbinding op het vertrouwde lokale netwerk.

Open **Rethink** via het Home Assistant-zijpaneel. Zet **Starten bij opstarten** en **Watchdog** aan. De watchdog controleert of de beheerinterface antwoordt. Controleer daarnaast na een update in het app-log of `HA mqtt connection established` verschijnt.

## DNS en netwerk

Laat de IoT-Wi-Fi via DHCP Pi-hole gebruiken. In deze installatie is Pi-hole `192.168.178.50`. De lokale A-records voor `common.lgthinq.com` en `rethink.lgthinq.com` wijzen beide naar HAOS op `192.168.178.48`. Controleer beide namen vanaf het IoT-netwerk en controleer bij dual-stack ook dat er geen bruikbaar publiek AAAA-antwoord terugkomt.

De Wi-Fi-module heeft lokaal TCP 443 (provisioning) en TCP 8885 (apparaat-MQTT over TLS) naar HAOS nodig. Houd WAN-toegang voor de module geblokkeerd en beperk toegang tot deze poorten tot vertrouwde clients en de noodzakelijke IoT-apparaten. Publiceer deze poorten niet op internet. Het beheer loopt via Home Assistant Ingress op de interne containerpoort 44401. De ThinQ1-listeners en onversleutelde apparaat-MQTT zijn uitgeschakeld. Voor deze poortconfiguratie zijn geen tijdelijke hostpoortreserveringen nodig.

## LG P12SND koppelen

1. Controleer eerst of de bestaande ProtoART-entiteiten beschikbaar blijven. Laat ProtoART en de bijbehorende MQTT-instellingen actief. Controleer of de originele LG-module bereikbaar is voor lokale Wi-Fi-provisioning.
2. Haal de upstream-tool op een laptop met Wi-Fi en Node.js 20 of hoger op, terwijl de laptop nog internet heeft.

   ```bash
   git clone https://github.com/anszom/rethink.git
   cd rethink
   git checkout --detach e1ebe57ee8e66b4444800fa752e3192f5832b930
   npm ci --ignore-scripts
   ```

3. Zet de LG-module in Wi-Fi-koppelmodus met de afstandsbediening. Voor de P12SND.NS0 noemt LG circa drie seconden op de aan-uitknop. Gebruik de handleiding van jouw afstandsbediening als die afwijkt. Verbind de laptop met het tijdelijke LG-netwerk en gebruik het gatewayadres dat de laptop daarop krijgt. Meestal is dit `192.168.120.254`. Herstel de verbinding met het gewone netwerk na het koppelen. Een fabrieksreset is geen onderdeel van deze stappen.
4. Voer lokaal in Bash het volgende uit. Het Wi-Fi-wachtwoord staat tijdens de uitvoering in de procesargumenten. Gebruik hiervoor een vertrouwde laptop.

   ```bash
   read -rp 'Gateway LG: ' LG_GATEWAY
   read -rp 'IoT-SSID: ' LG_SSID
   read -rsp 'IoT-wachtwoord: ' LG_WIFI_PASSWORD
   printf '\n'
   ./node_modules/.bin/tsx rethink-setup.ts "$LG_GATEWAY" "$LG_SSID" "$LG_WIFI_PASSWORD"
   unset LG_WIFI_PASSWORD
   ```

5. Open het Rethink-paneel en noteer de gerapporteerde model-ID en beschikbare entiteiten. Controleer eerst alleen status en temperatuur. Test daarna één afzonderlijk commando via Rethink en controleer of ProtoART dezelfde wijziging terugmeldt. Laat bestaande automatiseringen vooralsnog hun huidige ProtoART-entiteiten gebruiken. Controleer de firewalllogs voor de LG-module tijdens koppeling en normaal bedrijf.

## Active Energy Control

Upstream ondersteunt Active Energy Control bij airco's die de bijbehorende capability melden. Rethink biedt dan in koelbedrijf een selectie met uit, 80%, 60% en 40%. De P12SND-productdocumentatie beschrijft energieregeling, maar de exacte ThinQ-model-ID, firmware-capabilities en beschikbare Rethink-entiteiten moeten op dit toestel nog worden vastgesteld. Test pas na succesvolle koppeling met de airco aan in koelbedrijf. Controleer de terugmelding in Rethink en op het toestel en zet de instelling na de proef terug.

[ProtoART documenteert](https://protoart.net/knowledgebase/lg_cnremo_ata_wifi_http_api_mqtt_topics/) een binaire MQTT-instelling voor energiebesparing. Rethink kan daarnaast de afzonderlijke vermogenslimieten aanbieden wanneer de LG-module die capability bevestigt.

De upstream-driver kan afhankelijk van de capabilities ook AI Air, Soft Air, raamdetectie, jaloezieën, filters, timers, vermogen en energie aanbieden. Het geplande energiebudget van LG (AI kW Manager) is een afzonderlijke functie. Verifieer welke functies het toestel werkelijk meldt voordat je ze in automatiseringen gebruikt.
