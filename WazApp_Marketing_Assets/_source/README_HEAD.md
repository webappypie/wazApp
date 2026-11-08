# WazApp Marketing Assets

Brand kit, store creatives, website/SEO images, social templates and promo videos for **WazApp — Save. Style. Share.**
(`com.webappypie.wazapp` / `com.webappypie.wazapp.ios`). Prepared November 2026. **Nothing has been published or uploaded.**

## Folder map

| Folder | Contents |
|---|---|
| `branding/` | New status-ring logo mark, horizontal/stacked lockups (light & dark), tagline lockups, splash screens, SVG sources |
| `app_icon/` | Play (512) and App Store (1024) icons, 6 icon variations, Android adaptive layers, icon board, SVG sources |
| `store_screenshots/` | Google Play set (8 × 1080×1920), App Store 6.9" concept set (8 × 1320×2868), 20 feature-showcase images, 21 raw app screens @3x |
| `cover_graphics/` | Google Play feature graphic 1024×500, main cover 1600×900, Facebook page cover |
| `seo_images/` | 8 topic images 1200×800 + `ALT_TEXT.md` (alt text, meta title/description) |
| `website_assets/` | Hero (1920×1080 and 3840×2160), Open Graph 1200×630, promo/ad banners, favicons |
| `social_media/` | 6 feed posts 1080×1350, 2 squares 1080×1080, 2 stories 1080×1920 |
| `reels/` | 9:16 videos (15 s, 44 s, 60 s) + `.en.srt` captions + 3 covers |
| `youtube/` | 16:9 videos (44 s, 60 s) + captions, 2 thumbnails 1280×720, channel banner 2560×1440 |
| `brand_guidelines/` | `WazApp_Brand_Guidelines.pdf` (10 pages) + page PNGs + screen inventory sheet |
| `captions_and_hashtags/` | `PUBLISHING_COPY.md` — titles, captions, CTAs, hashtags, SEO descriptions, store copy |
| `canva_designs/` | Why no Canva designs were made (connector not authorised) and how to import later |
| `_source/` | Editable sources and build scripts (see "Rebuilding") |

## Specs used (verified 9 Nov 2026)
- **Google Play** (Play Console Help, "Add preview assets"): icon 512×512 32-bit PNG ≤1 MB; feature graphic 1024×500 JPEG/24-bit PNG, no alpha; screenshots JPEG/24-bit PNG, 320–3840 px, long side ≤2× short side; for promotion, ≥4 portrait screenshots at ≥1080×1920 (9:16). → 8 screenshots at 1080×1920, alpha stripped.
- **App Store** (App Store Connect "Screenshot specifications"/"App preview specifications"): 6.9" iPhone 1320×2868 portrait, up to 10; app previews 886×1920, 15–30 s, H.264. → 8 concept screenshots at 1320×2868; icon 1024×1024 without alpha.
- **Social**: Reels/Shorts/Stories 1080×1920 (key text inside the central 1080×1350 grid crop and clear of the bottom caption area); feed 1080×1350 and 1080×1080; YouTube 1920×1080, thumbnail 1280×720, channel banner 2560×1440 (safe area 1546×423); Open Graph 1200×630.

## Honesty notes — where the creatives deliberately differ from the brief
The creatives show only what the current build does (checked against `docs/audit/FEATURE_MATRIX.md`, `KNOWN_LIMITATIONS.md` and `UI_UX_SPEC.md`):
1. **No contact-wise status browsing.** WhatsApp's status folder has no sender data, so the app groups statuses **by day** ("Today · 5 statuses"). Screens 3–4 and all copy say "sorted by day"; no contact names are shown.
2. **Weather** needs a WeatherAPI.com key that isn't configured yet; every weather card is labelled **"Sample"/"Sample data"**, and the in-app credit "Powered by WeatherAPI.com" is kept.
3. **Nearby Events** has no verified listing source. The screen shows the real "No verified event listings yet" note and the **own-event status maker** with a fictional event.
4. **Premium / Remove Ads** has no billing product yet: shown as **"coming soon"**, no price, purchase button disabled.
5. **Video editor is Android-only**; it is labelled "Android" and left out of the App Store set. The iOS set also omits WhatsApp status saving (iOS imports from Photos/Files).
6. **Private Folder** is described as hidden + device-lock protected, **never "encrypted"**.
7. Notifications on screen 18 are labelled as sample notifications.
8. **No App Store app-preview video** was made: Apple expects previews to be captured from the app itself, and the iOS build has never been run (no Xcode). The 9:16 reels are for social media, not for the App Store preview slot.
9. Every asset that names WhatsApp carries: *"WazApp is an independent app and is not affiliated with WhatsApp or Meta."* No WhatsApp/Meta logos are used; the source badges are generic chat/briefcase glyphs.

## New logo — please review
The app's previous in-code logo (a white speech bubble with a tail on a green tile) was close to WhatsApp's trade dress. This package introduces an original **status-ring mark** (five ring segments, a save arrow into a tray, and a sparkle in the open segment), and the app now uses it: `WazLogo` / `WazMarkPainter` in `lib/core/widgets/waz_components.dart`, the animated splash, the Android adaptive launcher icon (`res/drawable/ic_launcher_foreground.xml` + `ic_launcher_background.xml`) and the iOS `AppIcon` set. Trademark/name clearance for "WazApp" remains an open owner/legal item (KNOWN_LIMITATIONS B6).

## Sample content & rights
- All sample photos/thumbnails are **original flat vector illustrations drawn in code** (`_source/lib/art.js`). No stock photos, no real people, no real chats.
- Names (e.g. "Aarav's Birthday Party"), weather, notifications and file sizes are fictional.
- Fonts: Sora, Plus Jakarta Sans, Hind, Rozha One, Pacifico, Kalam, Poppins, Tiro Devanagari Hindi — all SIL OFL (licences in `_source/fonts/`).
- **Music & sound effects are original**, synthesised by `_source/music.py` (no samples or loops), mixed to −14 LUFS. You may still prefer a professionally produced licensed track; swap it in with `mux.py`.
- **No voice-over**: the videos use animated on-screen captions instead (plus `.srt` files for accessibility). A human or licensed TTS voice-over can be added later.

## Rebuilding / editing
Requirements: Node 18+, Python 3 with Pillow, numpy and `imageio-ffmpeg`, Google Chrome.
```
cd _source
npm --prefix tools install            # puppeteer-core (uses your installed Chrome)
node build_manifest.js && node render.js manifest.json && python -I finalize.py   # all stills + guidelines PDF
node export_svg.js                    # vector logos / icons
node make_video.js render main v ../_work/main_v.mp4    # cuts: c15 | main | long, formats: v | h
python -I music.py c15 main long && python -I mux.py   # soundtrack + final MP4s + SRT
python -I build_readme.py             # this README
```
Edit copy and layouts in `_source/lib/` (`screens.js` = app screens, `store.js` = store screenshots, `marketing.js` = brand/web/social, `video.js` = video timeline). Preview any still with `node render.js <id>`.
