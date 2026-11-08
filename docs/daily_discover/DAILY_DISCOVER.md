# Daily Discover — implementation notes

Status: implemented on branch `feat/design-reference-redesign` (debug builds only). Date of provider review: 2026-11-08.

Daily Discover turns Home into a daily-use hub: festival wishes first, then daily quotes, live weather status
cards and an honest nearby-events section. Everything is generated on the device. There is no app backend,
no login, no uploads and no AI API. WAPCentral is **not** used by this feature (see "WAPCentral" below).

## Architecture

```
lib/features/daily_discover/
  festival_calendar/   festival_calendar.dart   rules: fixed, nth weekday, reviewed lunar dates, evergreen
  festival_wishes/     wishes.dart              bundled bilingual wishes
  daily_quotes/        daily_quotes.dart        bundled quotes + date/visit-based rotation
  status_templates/    design_spec.dart, motifs.dart, design_renderer.dart, design_preview.dart,
                       template_catalog.dart, design_export_service.dart  (on-device PNG 1080x1920)
  weather/             weather_models.dart, weather_repository.dart (WeatherAPI.com + cache + limits),
                       location_service.dart (optional coarse location, Indian city list)
  nearby_events/       events.dart              EventsSource interface (no source configured), own-event model
  content_cache/       content_store.dart       KeyValueStore, ContentCache, RateLimiter, favourites/recent
  daily_discover/      providers, Home feed, screens, editor, routes, ad wrapper
assets/discover/       festivals.json, wishes.json, quotes.json, templates.json
```

* Content is data. Festival dates, wishes, quotes and the 190 designs live in `assets/discover/*.json`.
  Updating content needs no code change; tests validate every asset (dates, bilingual text, contrast, distinctness).
* Providers are replaceable. `WeatherProvider` and `EventsSource` are interfaces wired through Riverpod
  (`weatherProviderProvider`, `eventsSourceProvider`). A future WAPCentral-hosted or licensed source plugs in there.
* Failures are isolated. Each Home section loads independently. Weather or storage errors never affect the
  WhatsApp source cards, tools or other sections. Preference storage failures degrade to "nothing remembered".

## Festival calendar

* 47 occasions: every festival in the brief, plus Lohri, Vasant Panchami, Maha Shivaratri, Gudi Padwa/Ugadi,
  Ram Navami, Mahavir Jayanti, Hanuman Jayanti, Easter, Ambedkar Jayanti, Rath Yatra, Guru Purnima,
  Milad-un-Nabi, Teachers' Day, Gandhi Jayanti, Karva Chauth, Dhanteras, Govardhan Puja, Bhai Dooj,
  Children's Day, Birthday and Anniversary.
* Rules:
  * `fixed`: same date every year.
  * `nthWeekday`: Mother's, Father's and Friendship Day.
  * `lunar`: **reviewed per-year dates only**. A year that has not been reviewed gives no date, and the app shows
    "Next date not yet reviewed". It never extrapolates a date.
  * `evergreen`: Birthday and Anniversary.
* Reviewed for 2026 and 2027. Sources:
  * DoPT central-government holiday lists: 2026 (OM 03.07.2025) and 2027 (OM 16.07.2026).
  * Drik Panchang, cross-checked for every lunar date.
  * Islamic dates for 2027 are flagged tentative because they depend on moon sighting.
* Disagreements and the date chosen:
  * 2027 Holi: Drik gives 22 Mar; the DoPT gazetted holiday is 23 Mar. The app uses 22 Mar and notes 23 Mar.
  * 2027 Makar Sankranti: DoPT 14 Jan. The app adds a note that some panchangs observe 15 Jan.
  * 2026 Govardhan Puja: Drik 10 Nov; the DoPT restricted list says 9 Nov. The app uses 10 Nov.
  * 2026 Bakrid: the observed date of 28 May is used (the original DoPT list had 27 May).
* **Annual task for the owner:** each July, when DoPT publishes the next list, add that year to `dates` for lunar
  festivals and to `coverageYears`. The calendar test fails if a covered year is missing a date.
* Prioritisation (`FestivalCalendar.prioritized`):
  * Today's festivals come first, major festivals before minor.
  * Next come festivals inside their promotion window: 21 days for major festivals, 7 for minor, 30 for Diwali.
  * Score = (major ? 60 : 30) − 2 × days away.
  * Multi-day observances (Navratri, Ramadan, Ganesh Chaturthi, Pongal) stay "on" for their whole span.

## Content and templates

| | Count |
|---|---|
| Occasions | 47 |
| Festival wishes (English + Hindi pairs) | 136 (2–5 per occasion) |
| Daily quote categories | 10 (Good Morning, Good Night, Motivation, Love & Friendship, Life, Attitude, Funny, Positive, Weekend, Special Day) |
| Daily quotes (English + Hindi pairs) | 82 |
| Status designs | 190 total: 153 festival, 25 daily-category, 8 weather, 4 event |
| Procedural motifs | 47 (diya, diya row, rangoli, pookalam, fireworks, lanterns, crescent, domes, tricolour, chakra, kites, sunrise, Pongal pot, rakhi, peacock feather, dandiya, bow & arrow, lotus, marigold toran, Christmas tree, bells, wheat, full moon, Bodhi leaf, sun over water, cake, chai cup, and more) |
| Layouts | 5 (centre stack, top heading, bottom card, framed, left aligned) |

* Per-occasion design counts: Diwali 6; Holi, Eid al-Fitr, Christmas and Birthday 5; most major festivals 4;
  minor occasions 2–3.
* Designs are drawn with `dart:ui`. They use no image assets, no network and no third-party artwork. Religious
  figures are deliberately not drawn; festivals are represented by lamps, flowers, moons, kites and similar symbols.
* Distinctness is enforced, not claimed:
  * The catalogue rejects two designs in a group with the same motif and layout.
  * A test also rejects any two designs that are identical apart from their name.
* Legibility is enforced: a test requires at least 3:1 contrast for the greeting and the message against every
  background colour or text panel. This caught and fixed 5 designs during development.
* All copy is original WazApp text in English and Hindi. No third-party quotes were copied.
* Personalisation (editor):
  * Hindi/English toggle.
  * Cycle through the ready-made messages.
  * Edit the greeting and the message.
  * Optional "— Your name" signature.
  * Switch between every design of the occasion.
  * Favourite, Save (to the WazApp library, verified PNG) and Share (system share sheet, which hands off to
    WhatsApp or WhatsApp Business).
* Rotation:
  * The featured quote and the hero design change every day, using a date-seeded order.
  * Each Home visit that day advances one step (a visit counter stored per day), so reopening Home does not
    repeat the same card.
* Favourites (up to 200) and recently viewed (up to 30) are stored on the device as (content, design) pairs.

## Free providers evaluated (2026-11-08)

| Provider | Free limits | Commercial use on free plan | Attribution | Verdict |
|---|---|---|---|---|
| **WeatherAPI.com** (Free) | 100,000 calls/month; 3-day forecast; search included | **Yes** ("free for commercial use"; terms allow "personal or commercial use") | Required: credit WeatherAPI.com by name or logo | **Selected** |
| Open-Meteo | 10k/day | **No**: the free API is non-commercial; apps with ads count as commercial | CC BY 4.0 | Rejected |
| MET Norway | 20 req/s total | Yes (NLOD/CC BY 4.0) | Required | Rejected: terms ask mobile apps to go through a backend proxy; no place search |
| OpenWeatherMap (Free) | 1M/month, 60/min | Not confirmed on the free plan | Unclear | Not used |
| Ticketmaster Discovery | 5,000/day, 5/s | **No**: terms forbid deriving revenue from the API | — | Rejected; also no Indian market or inventory |
| Eventbrite | — | — | — | Public search was shut down in Dec 2019 |
| PredictHQ / Songkick / Meetup / SeatGeek / Bandsintown | — | Paid, partner-only, or artist-only | — | Rejected |
| UTSAV / Incredible India (Govt.) | No API | Written permission required | Source credit | Not used (possible future source with permission) |
| Wikidata | Free, CC0 | Yes | None | Not used: about 15 upcoming Indian events nationally, too sparse |

### WeatherAPI.com terms applied in code

* **Attribution:** "Powered by WeatherAPI.com" appears on the Home weather card and on the Weather screen (as a
  link). It is also printed on every exported weather status image, together with the observation time.
* **Caching:**
  * Data is reused for 30 minutes.
  * Current conditions are never shown more than 60 minutes after fetching (provider limit). Older
    observations are hidden with an explanation.
  * Forecasts are kept at most 24 hours, then discarded.
* **Rate limits:** per device, at most 1 call every 2 minutes and 24 per day.
  * Typical use is 2–4 calls a day.
  * The 100k/month key quota is shared by all users, so it supports roughly 1,000 daily users.
  * The owner must watch the dashboard or upgrade if usage grows.
* **One key per app; key never logged.** Error messages never include the request URL.
* **Key security caveat (owner decision):** the terms ask that keys not be embedded in client-side code "without
  appropriate access controls". A key compiled into an APK can be extracted. Options:
  1. Accept the risk: build-time key, obfuscated release build, usage monitoring, key rotation.
  2. Add a thin proxy later. That would be new infrastructure, so it is not done here.

## Owner setup

1. **Weather (optional):**
   1. Create a free account at weatherapi.com and get a key.
   2. Build with `--dart-define=WEATHERAPI_KEY=<key>`, or add it to the git-ignored `dart_defines.json`.

   Without a key, the Weather section is hidden on Home and the Weather screen says live weather is not available.
   No weather is ever invented.
2. **Ads:** the existing `home_native` placement now sits inside the Daily Discover feed. The new gallery placement
   key `discover_gallery_native` is already served by the current ad configuration (a test ad on the device). The
   owner can disable it per placement. See `AD_PLACEMENT_MAP.md`.
3. **Festival calendar:** add reviewed dates every July (see above).
4. **Events:** nothing to configure. Adding a source later means implementing `EventsSource` for a licensed
   provider and overriding `eventsSourceProvider`.

## Location and privacy

* `ACCESS_COARSE_LOCATION` only; precise location is never requested.
* Asked only when the user taps "Use my approximate location" on the Weather screen. Never asked at launch or
  during onboarding.
* Manual alternatives: city search through the weather service, or 28 major Indian cities offered without
  typing or a key.
* The chosen place is stored on the device. Coordinates are sent only to the weather provider, rounded to about
  100 m.

## WAPCentral

Not integrated in this phase. Daily Discover:

* does not call the WAPCentral dashboard, notifications, promotions or remote content;
* does not modify `lib/integrations/wapcentral/`.

The only touchpoint is reuse of the existing `AdSlot` widget for ads, which is the app's already-approved AdMob
path. Future WAPCentral content (remote festival packs, curated events) can plug in through
`discoverAssetLoaderProvider` (content) and `eventsSourceProvider` (events) without UI changes.
