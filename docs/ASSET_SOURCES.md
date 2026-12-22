# FilaLog – Quellen der Sprachflaggen und der Google-Grafik

Stand: 17.12.2026, Schritt 10.4.6 – Grafikquellen und Google-Anmeldung.

## Sprachflaggen

Die bisher vorhandenen PNGs wurden durch unveränderte Downloads von Flagcdn
(Flagpedia) ersetzt. Die historischen Dateien waren nicht eindeutig auf eine
Quelle zurückführbar. Flagpedia bezeichnet die angebotenen Flaggenbilder als
Public Domain und gestattet kommerzielle sowie nichtkommerzielle Verwendung.
Quelle der Nutzungsangaben: https://flagpedia.net/download

| Projektdatei | Original-URL | Abmessungen | SHA-256 |
|---|---|---|---|
| `assets/flags/de.png` | https://flagcdn.com/w160/de.png | 160 × 96 | `ef579f50dd92e3a70b89407c6e1858383cd7a58d7c9e07fccd8afb923b1867ff` |
| `assets/flags/en.png` | https://flagcdn.com/w160/gb.png | 160 × 80 | `62bc061bdc7296b2f47a3e3227fd423a66e6384c43608297775ab31984f75aae` |

Die Grafiken werden lokal mit der App ausgeliefert; es werden keine externen
Flaggenabrufe durch die App eingeführt. Die natürliche Bildproportion bleibt
unverändert. Die bisherige Benennung `en.png` wird beibehalten, damit keine
bestehenden Asset-Referenzen geändert werden müssen.

## Google-Anmeldung

Die bisherige 800 × 800 PNG-Datei hatte keinen transparenten Hintergrund (das
Schachbrettmuster war Teil der Bildpixel). Ihre ursprüngliche Quelle konnte nicht
verifiziert werden. Sie wird durch die unveränderte PNG-Grafik ersetzt, die auf
der offiziellen Google-Identity-Branding-Seite als Google-G-Symbol verlinkt ist.

- Datei: `assets/images/google/google_logo.png`
- Original: https://developers.google.com/static/identity/images/g-logo.png
- Richtlinien: https://developers.google.com/identity/branding-guidelines
- Abmessungen: 200 × 204 PNG mit Alphakanal
- SHA-256: `d1ce9c2af0b10a7333abc99bc706f9a6a199e5b65bf3e3009624f076b8638e6a`

Das Google-Logo ist eine Markenressource, nicht als gemeinfreies Bild behandelt.
Die Herkunft ist dokumentiert. Login und Registrierung verwenden jetzt einen
lokal gerenderten, deutsch/englisch beschrifteten Google-Button mit unverändertem
farbigem G, weißem Hintergrund, Rand und Google Sans Medium. Die Bilder werden
nicht zur Laufzeit von Google nachgeladen. Die Gestaltung orientiert sich an den
oben genannten aktuellen Markenrichtlinien; sie ist praktisch zu überprüfen.
Beide Schaltflächen führen über dieselbe bestehende Google/Firebase-Authentifizierung
(Web-Popup bzw. Android-Anmeldung) zum AuthGate. Die Registrierungsseite hatte
vorher einen leeren Callback. Ein paralleler Anmelde-/Registrierungsvorgang wird
über AuthLoadingService verhindert. Trial-, Premium- und Datenbanklogik bleiben
unverändert. Reale Anmeldungen sind noch nicht durch dieses Paket bestätigt.

## Google Sans Medium

- Font-Projekt: https://github.com/googlefonts/googlesans
- Original-Release: https://github.com/googlefonts/googlesans/releases/tag/v14.000
- Originaldatei im Release-Archiv: `build/GoogleSans/android/static/GoogleSans-Medium.ttf`
- Projektdatei: `assets/fonts/GoogleSans-Medium.ttf` (339312 Bytes)
- SHA-256: `654567c75cc0eac0567ed0e5e6f8c1ea88f2ffd397a10889e88857bd9c2e0e23`
- Lizenz: SIL Open Font License 1.1; der zum Copyright der Schrift passende
  Original-Lizenzhinweis stammt aus dem offiziellen Google-Fonts-Repository:
  https://raw.githubusercontent.com/google/fonts/main/ofl/googlesans/OFL.txt
- Mitgelieferter Lizenzhinweis: `assets/fonts/GoogleSans-OFL.txt`
- SHA-256: `2b75ef20f13d83a7514aee452c4782c20cdc9ff2dee17600f44d37a06d4fb958`
- Der Font selbst enthält den Copyright-Hinweis 2025 The Google Sans Project
  Authors. Die OFL-Datei des Upstream-Release-Tags verwendet zusätzlich einen
  älteren Copyright-Hinweis (2022 The Google Sans Flex Project Authors).
  Die zum Font passende OFL-Datei wird unverändert ausgeliefert.
- Die Font-Lizenz wird beim Öffnen des Flutter-Lizenzdialogs über die
  Bildnachweis-Seite einmal registriert. Keine Font-Netzwerkanfragen zur Laufzeit.

Die Rechtehinweise und die Quellen sind in den Bildnachweisen DE/EN sichtbar.
Alle Downloads erfolgten am 17.12.2026 direkt von den genannten Quell-URLs.
