# Rethink voor Home Assistant OS

Deze Home Assistant-app draait [Rethink](https://github.com/anszom/rethink) lokaal en publiceert ThinQ2-apparaten via MQTT Discovery. Installeer of update de app via **Instellingen → Apps → App Store → Repositories** met `https://github.com/BartvdPol/rethink`.

De app gebruikt de geïsoleerde Supervisor-netwerkconfiguratie en beheer via Ingress zoals de [officiële Rethink-app](https://github.com/anszom/rethink-ha). De launcher behoudt bestaande MQTT-opties, het bestaande CA-pad en de lokale modus. De upstream-optielader maakt standaard de cloudbridge beschikbaar en gebruikt andere apparaatpoorten.

Zie [de appdocumentatie](rethink/DOCS.md) voor DNS, MQTT, koppelen en verificatie. De build gebruikt upstream v0.1.6 op commit `e1ebe57`, Node.js 24 en een vastgelegd lockfilepatch met beveiligingsupdates. Bij een upstream-update moet de patch opnieuw tegen de nieuwe lockfile worden beoordeeld.

GPL-2.0. Zie [LICENSE](LICENSE).
