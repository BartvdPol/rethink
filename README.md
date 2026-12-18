# Rethink voor Home Assistant OS

Deze Home Assistant-app draait [Rethink](https://github.com/anszom/rethink) lokaal en publiceert ThinQ2-apparaten via MQTT Discovery. Installeer of update de app via **Instellingen → Apps → App Store → Repositories** met `https://github.com/BartvdPol/rethink`.

De app gebruikt de geïsoleerde Supervisor-netwerkconfiguratie en beheer via Ingress zoals de [officiële Rethink-app](https://github.com/anszom/rethink-ha). De launcher behoudt bestaande MQTT-opties, het bestaande CA-pad en de lokale modus. De upstream-optielader maakt standaard de cloudbridge beschikbaar en gebruikt andere apparaatpoorten.

Zie [de appdocumentatie](rethink/DOCS.md) voor DNS, MQTT, koppelen en verificatie.

## Onderhoud en updates

De app bouwt de getagde upstream v0.1.6 op commit `e1ebe57` met een vastgelegde multiarch Node.js 24-image en npm-lockfile. De Alpine-pakketten komen uit de pakketbron van die Alpine-versie. De lockfilepatch verhelpt bekende kwetsbaarheden in de vastgelegde dependencies. De afzonderlijke certificaatpatch voegt CA-sleutelgebruik toe en begrenst de looptijd van uitgegeven certificaten tot die van hun CA. Beide certificaatcorrecties zijn onafhankelijk van Home Assistant en geschikt voor upstream.

Controleer bij een upstream-release de release-notities, wijzigingen aan LG-drivers en MQTT-identificatie, de patches en de actuele Node 24-image. Pin de gecontroleerde releasecommit. Verwijder een lokale patch zodra upstream de correctie bevat. Bouw de image, draai de upstream-tests en controleer de dependency-audit, strikte TLS en de provisioningroutes. Maak vóór installatie een appback-up. Controleer daarna CA-fingerprint, brokerverbinding en Discovery van hetzelfde bestaande toestel. De GitHub-repository en appslug moeten bij een update gelijk blijven.

De officiële app gebruikt dezelfde drivers en biedt geïsoleerde poortmapping en Ingress. De persoonlijke app bewaart de bestaande app-identiteit, opties en privédata, gebruikt een expliciete externe broker en beperkt de configuratie tot lokale ThinQ2. Controleer bij een eventuele overstap de andere data- en CA-paden, brokeropties, bruginstelling en poorten vóór installatie.

GPL-2.0. Zie [LICENSE](LICENSE).
