# Rethink voor Home Assistant OS

Deze Home Assistant-app draait [Rethink](https://github.com/anszom/rethink) lokaal en publiceert ThinQ2-apparaten via MQTT Discovery. Installeer of update de app via **Instellingen → Apps → App Store → Repositories** met `https://github.com/BartvdPol/rethink`.

De app gebruikt de geïsoleerde Supervisor-netwerkconfiguratie en beheer via Ingress zoals de [officiële Rethink-app](https://github.com/anszom/rethink-ha). De launcher behoudt bestaande MQTT-opties, het bestaande CA-pad en de lokale modus. De upstream-optielader maakt standaard de cloudbridge beschikbaar en gebruikt andere apparaatpoorten.

Zie [de appdocumentatie](rethink/DOCS.md) voor DNS, MQTT, koppelen en verificatie.

## Onderhoud en updates

De app bouwt de getagde upstream v0.1.6 op commit `e1ebe57` met een vastgelegde multiarch Node.js 24-image en npm-lockfile. De Alpine-pakketten komen uit de pakketbron van die Alpine-versie. De twee patches bevatten beveiligingsupdates voor npm-afhankelijkheden en expliciet sleutelgebruik voor nieuw gegenereerde CA's. De CA-patch is ook toepasbaar in upstream.

Controleer bij een upstream-release eerst de release-notities, bestaande MQTT-entiteiten, de patches en de actuele Node 24-image. Werk vervolgens commit, lockfilepatch en waar nodig de Node-image bij. Bouw en test vóór een Supervisor-update met een appback-up. Verwijder patches zodra upstream dezelfde correcties bevat.

De officiële app gebruikt dezelfde drivers en biedt geïsoleerde poortmapping en Ingress. De persoonlijke app bewaart de bestaande app-identiteit, opties en privédata, gebruikt een expliciete externe broker en beperkt de configuratie tot lokale ThinQ2. Controleer bij een eventuele overstap de andere data- en CA-paden, brokeropties, bruginstelling en poorten vóór installatie.

GPL-2.0. Zie [LICENSE](LICENSE).
