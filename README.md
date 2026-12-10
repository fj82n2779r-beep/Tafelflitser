# Tafelflitser

Tafels oefenen voor kinderen (basisschool, tafels 1 t/m 10). Flutter, eerst iOS.
Talen: nl, en, de, fr, es (volgt de iPhone, wisselen in Instellingen).
Geen server, geen account, geen reclame, geen gegevensverzameling.

## Spelvormen
- **Rustig oefenen**: zonder tijd; een foute som komt ongeveer drie sommen later terug (max. 3 keer).
- **Meerkeuze**: kies uit 4 antwoorden.
- **Flitsen**: instelbare tijd (1-10 sec). Optie *antwoord laten zien* (na de tijd of bij een fout)
  en optie *zelf intikken* (uit = kijken en hardop zeggen, de app gaat vanzelf door).

Sterren per tafel op basis van de laatste 20 antwoorden. Rondes van 10, 20 of 30 sommen.
Sticker per tafel bij 3 sterren (stickerboek). Kinderprofielen met eigen dierenhoofdje, kleur,
tafels, sterren, stickers en instellingen. Mascotte: de Flitsuil (met flitsbril).

## Gratis en betaald
- Gratis: tafels 1, 2, 5 en 10 en één kind.
- Eenmalige aankoop (niet-verbruiksartikel) `nl.tafelflitser.app.alletafels`: tafels 3, 4, 6, 7, 8, 9 en tot 30 kinderen.
- Voor de aankoop een ouder-controle (getal in woorden intikken), zoals Apple eist voor kinder-apps.
- "Aankoop herstellen" in Instellingen en op het aankoopscherm.

## Code
- `lib/logic.dart` spelregels (puur Dart, goed getest)
- `lib/state.dart` kinderen, instellingen, sterren en stickers op het toestel
- `lib/art.dart` tekeningen (Flitsuil, dierenhoofdjes, stickers) als SVG
- `lib/store.dart` App Store-aankoop (in_app_purchase)
- `lib/l10n.dart` vertalingen
- `lib/screens/` schermen, `lib/widgets.dart`, `lib/theme.dart`
- `test/` tests (draaien in Codemagic bij elke build)
- Lettertype Fredoka (SIL Open Font License) wordt tijdens de build opgehaald (codemagic.yaml).
- Builds starten alleen handmatig in Codemagic.

## Eenmalig instellen
1. **Apple Developer** > Identifiers > + > App ID `nl.tafelflitser.app` (In-App Purchase staat standaard aan).
2. **App Store Connect** > Apps > + > Nieuwe app: naam, taal Nederlands, bundel-ID `nl.tafelflitser.app`,
   SKU bijv. `tafelflitser`. Apple ID van de app invullen in `codemagic.yaml` (APP_STORE_APPLE_ID).
3. **App Store Connect** > app > Monetisatie > In-app-aankopen > + > *Niet-verbruiksartikel*,
   product-ID `nl.tafelflitser.app.alletafels`, prijs kiezen, naam/omschrijving per taal.
4. **Overeenkomsten** (Business): de overeenkomst voor betaalde apps moet actief zijn (bank- en belastinggegevens).
5. **Codemagic**: app toevoegen vanaf deze repository; App Store-profiel voor `nl.tafelflitser.app`
   onder Code signing identities (zelfde manier als bij PlateMetry).

## Store-teksten per taal (voorstel)
| Taal | Naam | Ondertitel |
|---|---|---|
| nl | Tafelflitser | Tafels oefenen met sterren |
| en | Times Table Flash | Learn times tables 1–10 |
| de | Einmaleins-Blitz | Das kleine 1×1 üben |
| fr | Tables Éclair | Apprendre les tables de 1 à 10 |
| es | Tablas Rápidas | Aprende las tablas del 1 al 10 |

Categorie: Onderwijs. Leeftijd: 4+. Privacy: "Geen gegevens verzameld".
