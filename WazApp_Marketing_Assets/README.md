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

## Asset inventory (172 files)

| File | Dimensions | Format | Platform / use | Source & editability |
|---|---|---|---|---|
| `app_icon/wazapp_icon_system_board_1920x1080.png` | 1920×1080 | PNG RGB | Brand board | Re-export from `_source` (HTML/SVG template) |
| `app_icon/android_adaptive/ic_launcher_background_432.png` | 432×432 | PNG RGB | Android adaptive icon layer | Re-export from `_source` (HTML/SVG template) |
| `app_icon/android_adaptive/ic_launcher_foreground_432.png` | 432×432 | PNG RGBA (transparent) | Android adaptive icon layer | Re-export from `_source` (HTML/SVG template) |
| `app_icon/android_adaptive/ic_launcher_monochrome_432.png` | 432×432 | PNG RGBA (transparent) | Android adaptive icon layer | Re-export from `_source` (HTML/SVG template) |
| `app_icon/store/app_store_icon_1024.png` | 1024×1024 | PNG RGB | App Store icon (no alpha) | Re-export from `_source` (HTML/SVG template) |
| `app_icon/store/google_play_icon_512.png` | 512×512 | PNG RGBA (transparent) | Google Play icon (32-bit PNG, ≤1 MB) | Re-export from `_source` (HTML/SVG template) |
| `app_icon/svg/wazapp_icon_dark.svg` | vector | SVG | Vector source | Editable vector (Illustrator, Figma, Inkscape, Canva upload) |
| `app_icon/svg/wazapp_icon_dark_rounded.svg` | vector | SVG | Vector source | Editable vector (Illustrator, Figma, Inkscape, Canva upload) |
| `app_icon/svg/wazapp_icon_gold.svg` | vector | SVG | Vector source | Editable vector (Illustrator, Figma, Inkscape, Canva upload) |
| `app_icon/svg/wazapp_icon_gold_rounded.svg` | vector | SVG | Vector source | Editable vector (Illustrator, Figma, Inkscape, Canva upload) |
| `app_icon/svg/wazapp_icon_light.svg` | vector | SVG | Vector source | Editable vector (Illustrator, Figma, Inkscape, Canva upload) |
| `app_icon/svg/wazapp_icon_light_rounded.svg` | vector | SVG | Vector source | Editable vector (Illustrator, Figma, Inkscape, Canva upload) |
| `app_icon/svg/wazapp_icon_mono.svg` | vector | SVG | Vector source | Editable vector (Illustrator, Figma, Inkscape, Canva upload) |
| `app_icon/svg/wazapp_icon_mono_rounded.svg` | vector | SVG | Vector source | Editable vector (Illustrator, Figma, Inkscape, Canva upload) |
| `app_icon/svg/wazapp_icon_primary.svg` | vector | SVG | Vector source | Editable vector (Illustrator, Figma, Inkscape, Canva upload) |
| `app_icon/svg/wazapp_icon_primary_rounded.svg` | vector | SVG | Vector source | Editable vector (Illustrator, Figma, Inkscape, Canva upload) |
| `app_icon/svg/wazapp_icon_teal.svg` | vector | SVG | Vector source | Editable vector (Illustrator, Figma, Inkscape, Canva upload) |
| `app_icon/svg/wazapp_icon_teal_rounded.svg` | vector | SVG | Vector source | Editable vector (Illustrator, Figma, Inkscape, Canva upload) |
| `app_icon/variations/wazapp_icon_dark_1024.png` | 1024×1024 | PNG RGB | Alternative icon | Re-export from `_source` (HTML/SVG template) |
| `app_icon/variations/wazapp_icon_dark_rounded_1024.png` | 1024×1024 | PNG RGBA (transparent) | Alternative icon | Re-export from `_source` (HTML/SVG template) |
| `app_icon/variations/wazapp_icon_gold_1024.png` | 1024×1024 | PNG RGB | Alternative icon | Re-export from `_source` (HTML/SVG template) |
| `app_icon/variations/wazapp_icon_gold_rounded_1024.png` | 1024×1024 | PNG RGBA (transparent) | Alternative icon | Re-export from `_source` (HTML/SVG template) |
| `app_icon/variations/wazapp_icon_light_1024.png` | 1024×1024 | PNG RGB | Alternative icon | Re-export from `_source` (HTML/SVG template) |
| `app_icon/variations/wazapp_icon_light_rounded_1024.png` | 1024×1024 | PNG RGBA (transparent) | Alternative icon | Re-export from `_source` (HTML/SVG template) |
| `app_icon/variations/wazapp_icon_mono_1024.png` | 1024×1024 | PNG RGB | Alternative icon | Re-export from `_source` (HTML/SVG template) |
| `app_icon/variations/wazapp_icon_mono_rounded_1024.png` | 1024×1024 | PNG RGBA (transparent) | Alternative icon | Re-export from `_source` (HTML/SVG template) |
| `app_icon/variations/wazapp_icon_primary_1024.png` | 1024×1024 | PNG RGB | Alternative icon | Re-export from `_source` (HTML/SVG template) |
| `app_icon/variations/wazapp_icon_primary_rounded_1024.png` | 1024×1024 | PNG RGBA (transparent) | Alternative icon | Re-export from `_source` (HTML/SVG template) |
| `app_icon/variations/wazapp_icon_teal_1024.png` | 1024×1024 | PNG RGB | Alternative icon | Re-export from `_source` (HTML/SVG template) |
| `app_icon/variations/wazapp_icon_teal_rounded_1024.png` | 1024×1024 | PNG RGBA (transparent) | Alternative icon | Re-export from `_source` (HTML/SVG template) |
| `brand_guidelines/WazApp_Brand_Guidelines.pdf` | 1920×1080 pages | PDF | Brand guidelines | Pages: `brand_guidelines/pages/*.png`; source `_source/lib/marketing.js` |
| `brand_guidelines/wazapp_screen_inventory_sheet.png` | 2940×2700 | PNG RGB | Brand guidelines | Re-export from `_source` (HTML/SVG template) |
| `brand_guidelines/pages/01_cover.png` | 1920×1080 | PNG RGB | Brand guidelines | Re-export from `_source` (HTML/SVG template) |
| `brand_guidelines/pages/02_story.png` | 1920×1080 | PNG RGB | Brand guidelines | Re-export from `_source` (HTML/SVG template) |
| `brand_guidelines/pages/03_logo.png` | 1920×1080 | PNG RGB | Brand guidelines | Re-export from `_source` (HTML/SVG template) |
| `brand_guidelines/pages/04_clearspace.png` | 1920×1080 | PNG RGB | Brand guidelines | Re-export from `_source` (HTML/SVG template) |
| `brand_guidelines/pages/05_dont.png` | 1920×1080 | PNG RGB | Brand guidelines | Re-export from `_source` (HTML/SVG template) |
| `brand_guidelines/pages/06_colour.png` | 1920×1080 | PNG RGB | Brand guidelines | Re-export from `_source` (HTML/SVG template) |
| `brand_guidelines/pages/07_type.png` | 1920×1080 | PNG RGB | Brand guidelines | Re-export from `_source` (HTML/SVG template) |
| `brand_guidelines/pages/08_ui.png` | 1920×1080 | PNG RGB | Brand guidelines | Re-export from `_source` (HTML/SVG template) |
| `brand_guidelines/pages/09_icon.png` | 1920×1080 | PNG RGB | Brand guidelines | Re-export from `_source` (HTML/SVG template) |
| `brand_guidelines/pages/10_voice.png` | 1920×1080 | PNG RGB | Brand guidelines | Re-export from `_source` (HTML/SVG template) |
| `branding/logo/wazapp_logo_horizontal_dark.png` | 1800×520 | PNG RGBA (transparent) | Logo (transparent PNG) | Re-export from `_source` (HTML/SVG template) |
| `branding/logo/wazapp_logo_horizontal_light.png` | 1800×520 | PNG RGBA (transparent) | Logo (transparent PNG) | Re-export from `_source` (HTML/SVG template) |
| `branding/logo/wazapp_logo_horizontal_tagline_dark.png` | 1800×600 | PNG RGBA (transparent) | Logo (transparent PNG) | Re-export from `_source` (HTML/SVG template) |
| `branding/logo/wazapp_logo_horizontal_tagline_light.png` | 1800×600 | PNG RGBA (transparent) | Logo (transparent PNG) | Re-export from `_source` (HTML/SVG template) |
| `branding/logo/wazapp_logo_mark_1024.png` | 1024×1024 | PNG RGBA (transparent) | Logo (transparent PNG) | Re-export from `_source` (HTML/SVG template) |
| `branding/logo/wazapp_logo_mark_mono_dark_1024.png` | 1024×1024 | PNG RGBA (transparent) | Logo (transparent PNG) | Re-export from `_source` (HTML/SVG template) |
| `branding/logo/wazapp_logo_mark_white_1024.png` | 1024×1024 | PNG RGBA (transparent) | Logo (transparent PNG) | Re-export from `_source` (HTML/SVG template) |
| `branding/logo/wazapp_logo_stacked_dark.png` | 1200×1200 | PNG RGBA (transparent) | Logo (transparent PNG) | Re-export from `_source` (HTML/SVG template) |
| `branding/logo/wazapp_logo_stacked_light.png` | 1200×1200 | PNG RGBA (transparent) | Logo (transparent PNG) | Re-export from `_source` (HTML/SVG template) |
| `branding/logo/svg/wazapp_logo_horizontal_dark.svg` | vector | SVG | Vector source (editable) | Editable vector (Illustrator, Figma, Inkscape, Canva upload) |
| `branding/logo/svg/wazapp_logo_horizontal_light.svg` | vector | SVG | Vector source (editable) | Editable vector (Illustrator, Figma, Inkscape, Canva upload) |
| `branding/logo/svg/wazapp_logo_horizontal_tagline_dark.svg` | vector | SVG | Vector source (editable) | Editable vector (Illustrator, Figma, Inkscape, Canva upload) |
| `branding/logo/svg/wazapp_logo_horizontal_tagline_light.svg` | vector | SVG | Vector source (editable) | Editable vector (Illustrator, Figma, Inkscape, Canva upload) |
| `branding/logo/svg/wazapp_mark.svg` | vector | SVG | Vector source (editable) | Editable vector (Illustrator, Figma, Inkscape, Canva upload) |
| `branding/logo/svg/wazapp_mark_mono_dark.svg` | vector | SVG | Vector source (editable) | Editable vector (Illustrator, Figma, Inkscape, Canva upload) |
| `branding/logo/svg/wazapp_mark_white.svg` | vector | SVG | Vector source (editable) | Editable vector (Illustrator, Figma, Inkscape, Canva upload) |
| `branding/splash/wazapp_splash_android_1098x2358.png` | 1098×2358 | PNG RGB | Splash screen | Re-export from `_source` (HTML/SVG template) |
| `branding/splash/wazapp_splash_ios_1320x2868.png` | 1320×2868 | PNG RGB | Splash screen | Re-export from `_source` (HTML/SVG template) |
| `branding/tagline/wazapp_tagline_save_style_share_dark.png` | 1800×400 | PNG RGBA (transparent) | Tagline lockup | Re-export from `_source` (HTML/SVG template) |
| `branding/tagline/wazapp_tagline_save_style_share_light.png` | 1800×400 | PNG RGBA (transparent) | Tagline lockup | Re-export from `_source` (HTML/SVG template) |
| `canva_designs/README.md` | — | Markdown | Canva notes | Editable text |
| `captions_and_hashtags/PUBLISHING_COPY.md` | — | Markdown | Publishing copy | Editable text |
| `cover_graphics/facebook_page_cover_1640x624.png` | 1640×624 | PNG RGB | Facebook page cover | Re-export from `_source` (HTML/SVG template) |
| `cover_graphics/google_play_feature_graphic_1024x500.png` | 1024×500 | PNG RGB | Google Play feature graphic | Re-export from `_source` (HTML/SVG template) |
| `cover_graphics/wazapp_main_cover_1600x900.png` | 1600×900 | PNG RGB | Main cover image | Re-export from `_source` (HTML/SVG template) |
| `reels/wazapp_reel_15s_1080x1920.en.srt` | — | SubRip captions (English) | Instagram Reels · Facebook Reels · YouTube Shorts | Generated from on-screen text |
| `reels/wazapp_reel_15s_1080x1920.mp4` | 1080×1920 | MP4 H.264 30 fps + AAC 48 kHz, 15.0 s | Instagram Reels · Facebook Reels · YouTube Shorts | Re-render: `_source/make_video.js` + `music.py` + `mux.py` |
| `reels/wazapp_reel_detailed_60s_1080x1920.en.srt` | — | SubRip captions (English) | Instagram Reels · Facebook Reels · YouTube Shorts | Generated from on-screen text |
| `reels/wazapp_reel_detailed_60s_1080x1920.mp4` | 1080×1920 | MP4 H.264 30 fps + AAC 48 kHz, 60.0 s | Instagram Reels · Facebook Reels · YouTube Shorts | Re-render: `_source/make_video.js` + `music.py` + `mux.py` |
| `reels/wazapp_reel_main_44s_1080x1920.en.srt` | — | SubRip captions (English) | Instagram Reels · Facebook Reels · YouTube Shorts | Generated from on-screen text |
| `reels/wazapp_reel_main_44s_1080x1920.mp4` | 1080×1920 | MP4 H.264 30 fps + AAC 48 kHz, 43.7 s | Instagram Reels · Facebook Reels · YouTube Shorts | Re-render: `_source/make_video.js` + `music.py` + `mux.py` |
| `reels/covers/reel_cover_15s_1080x1920.jpg` | 1080×1920 | JPG RGB | Reel / Shorts cover | Re-export from `_source` (HTML/SVG template) |
| `reels/covers/reel_cover_festival_1080x1920.jpg` | 1080×1920 | JPG RGB | Reel / Shorts cover | Re-export from `_source` (HTML/SVG template) |
| `reels/covers/reel_cover_main_1080x1920.jpg` | 1080×1920 | JPG RGB | Reel / Shorts cover | Re-export from `_source` (HTML/SVG template) |
| `seo_images/ALT_TEXT.md` | — | Markdown | Website SEO feature image | Editable text |
| `seo_images/wazapp-business-support-1200x800.jpg` | 1200×800 | JPG RGB | Website SEO feature image | Re-export from `_source` (HTML/SVG template) |
| `seo_images/wazapp-daily-discover-1200x800.jpg` | 1200×800 | JPG RGB | Website SEO feature image | Re-export from `_source` (HTML/SVG template) |
| `seo_images/wazapp-festival-wishes-1200x800.jpg` | 1200×800 | JPG RGB | Website SEO feature image | Re-export from `_source` (HTML/SVG template) |
| `seo_images/wazapp-photo-video-editor-1200x800.jpg` | 1200×800 | JPG RGB | Website SEO feature image | Re-export from `_source` (HTML/SVG template) |
| `seo_images/wazapp-private-folder-1200x800.jpg` | 1200×800 | JPG RGB | Website SEO feature image | Re-export from `_source` (HTML/SVG template) |
| `seo_images/wazapp-status-saver-1200x800.jpg` | 1200×800 | JPG RGB | Website SEO feature image | Re-export from `_source` (HTML/SVG template) |
| `seo_images/wazapp-storage-manager-1200x800.jpg` | 1200×800 | JPG RGB | Website SEO feature image | Re-export from `_source` (HTML/SVG template) |
| `seo_images/wazapp-text-status-maker-1200x800.jpg` | 1200×800 | JPG RGB | Website SEO feature image | Re-export from `_source` (HTML/SVG template) |
| `social_media/instagram_facebook_feed_1080x1350/post_01_launch.jpg` | 1080×1350 | JPG RGB | Instagram & Facebook feed (4:5) | Re-export from `_source` (HTML/SVG template) |
| `social_media/instagram_facebook_feed_1080x1350/post_02_save.jpg` | 1080×1350 | JPG RGB | Instagram & Facebook feed (4:5) | Re-export from `_source` (HTML/SVG template) |
| `social_media/instagram_facebook_feed_1080x1350/post_03_editor.jpg` | 1080×1350 | JPG RGB | Instagram & Facebook feed (4:5) | Re-export from `_source` (HTML/SVG template) |
| `social_media/instagram_facebook_feed_1080x1350/post_04_festival.jpg` | 1080×1350 | JPG RGB | Instagram & Facebook feed (4:5) | Re-export from `_source` (HTML/SVG template) |
| `social_media/instagram_facebook_feed_1080x1350/post_05_discover.jpg` | 1080×1350 | JPG RGB | Instagram & Facebook feed (4:5) | Re-export from `_source` (HTML/SVG template) |
| `social_media/instagram_facebook_feed_1080x1350/post_06_private.jpg` | 1080×1350 | JPG RGB | Instagram & Facebook feed (4:5) | Re-export from `_source` (HTML/SVG template) |
| `social_media/square_1080x1080/square_01_tagline.jpg` | 1080×1080 | JPG RGB | Instagram & Facebook feed (1:1) | Re-export from `_source` (HTML/SVG template) |
| `social_media/square_1080x1080/square_02_features.jpg` | 1080×1080 | JPG RGB | Instagram & Facebook feed (1:1) | Re-export from `_source` (HTML/SVG template) |
| `social_media/stories_1080x1920/story_01_save.jpg` | 1080×1920 | JPG RGB | Instagram / Facebook Stories | Re-export from `_source` (HTML/SVG template) |
| `social_media/stories_1080x1920/story_02_festival.jpg` | 1080×1920 | JPG RGB | Instagram / Facebook Stories | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/app_store_iphone_6.9in_1320x2868/01_saved.png` | 1320×2868 | PNG RGB | App Store 6.9" screenshot (concept) | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/app_store_iphone_6.9in_1320x2868/02_photo_edit.png` | 1320×2868 | PNG RGB | App Store 6.9" screenshot (concept) | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/app_store_iphone_6.9in_1320x2868/03_maker.png` | 1320×2868 | PNG RGB | App Store 6.9" screenshot (concept) | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/app_store_iphone_6.9in_1320x2868/04_festival.png` | 1320×2868 | PNG RGB | App Store 6.9" screenshot (concept) | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/app_store_iphone_6.9in_1320x2868/05_discover.png` | 1320×2868 | PNG RGB | App Store 6.9" screenshot (concept) | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/app_store_iphone_6.9in_1320x2868/06_events.png` | 1320×2868 | PNG RGB | App Store 6.9" screenshot (concept) | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/app_store_iphone_6.9in_1320x2868/07_private.png` | 1320×2868 | PNG RGB | App Store 6.9" screenshot (concept) | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/app_store_iphone_6.9in_1320x2868/08_storage.png` | 1320×2868 | PNG RGB | App Store 6.9" screenshot (concept) | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/feature_showcase_1080x1920/01_home.png` | 1080×1920 | PNG RGB | Website / social / deck feature image | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/feature_showcase_1080x1920/02_single.png` | 1080×1920 | PNG RGB | Website / social / deck feature image | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/feature_showcase_1080x1920/03_statuses.png` | 1080×1920 | PNG RGB | Website / social / deck feature image | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/feature_showcase_1080x1920/04_gallery.png` | 1080×1920 | PNG RGB | Website / social / deck feature image | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/feature_showcase_1080x1920/05_photo_view.png` | 1080×1920 | PNG RGB | Website / social / deck feature image | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/feature_showcase_1080x1920/06_video_view.png` | 1080×1920 | PNG RGB | Website / social / deck feature image | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/feature_showcase_1080x1920/07_multi.png` | 1080×1920 | PNG RGB | Website / social / deck feature image | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/feature_showcase_1080x1920/08_saved.png` | 1080×1920 | PNG RGB | Website / social / deck feature image | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/feature_showcase_1080x1920/09_photo_edit.png` | 1080×1920 | PNG RGB | Website / social / deck feature image | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/feature_showcase_1080x1920/10_video_edit.png` | 1080×1920 | PNG RGB | Website / social / deck feature image | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/feature_showcase_1080x1920/11_maker.png` | 1080×1920 | PNG RGB | Website / social / deck feature image | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/feature_showcase_1080x1920/12_festival.png` | 1080×1920 | PNG RGB | Website / social / deck feature image | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/feature_showcase_1080x1920/13_discover.png` | 1080×1920 | PNG RGB | Website / social / deck feature image | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/feature_showcase_1080x1920/14_weather.png` | 1080×1920 | PNG RGB | Website / social / deck feature image | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/feature_showcase_1080x1920/15_events.png` | 1080×1920 | PNG RGB | Website / social / deck feature image | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/feature_showcase_1080x1920/16_private.png` | 1080×1920 | PNG RGB | Website / social / deck feature image | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/feature_showcase_1080x1920/17_storage.png` | 1080×1920 | PNG RGB | Website / social / deck feature image | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/feature_showcase_1080x1920/18_notifications.png` | 1080×1920 | PNG RGB | Website / social / deck feature image | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/feature_showcase_1080x1920/19_premium.png` | 1080×1920 | PNG RGB | Website / social / deck feature image | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/feature_showcase_1080x1920/20_settings.png` | 1080×1920 | PNG RGB | Website / social / deck feature image | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/google_play_phone_1080x1920/01_home.png` | 1080×1920 | PNG RGB | Google Play phone screenshot | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/google_play_phone_1080x1920/02_multi.png` | 1080×1920 | PNG RGB | Google Play phone screenshot | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/google_play_phone_1080x1920/03_statuses.png` | 1080×1920 | PNG RGB | Google Play phone screenshot | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/google_play_phone_1080x1920/04_photo_edit.png` | 1080×1920 | PNG RGB | Google Play phone screenshot | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/google_play_phone_1080x1920/05_video_edit.png` | 1080×1920 | PNG RGB | Google Play phone screenshot | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/google_play_phone_1080x1920/06_maker.png` | 1080×1920 | PNG RGB | Google Play phone screenshot | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/google_play_phone_1080x1920/07_festival.png` | 1080×1920 | PNG RGB | Google Play phone screenshot | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/google_play_phone_1080x1920/08_private.png` | 1080×1920 | PNG RGB | Google Play phone screenshot | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/raw_app_screens_1098x2358/00_splash.png` | 1098×2358 | PNG RGB | Raw app screen (mockup source) | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/raw_app_screens_1098x2358/01_home_dashboard.png` | 1098×2358 | PNG RGB | Raw app screen (mockup source) | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/raw_app_screens_1098x2358/02_home_single_source.png` | 1098×2358 | PNG RGB | Raw app screen (mockup source) | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/raw_app_screens_1098x2358/03_statuses_by_day.png` | 1098×2358 | PNG RGB | Raw app screen (mockup source) | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/raw_app_screens_1098x2358/04_status_gallery.png` | 1098×2358 | PNG RGB | Raw app screen (mockup source) | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/raw_app_screens_1098x2358/05_photo_status_viewer.png` | 1098×2358 | PNG RGB | Raw app screen (mockup source) | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/raw_app_screens_1098x2358/06_video_status_viewer.png` | 1098×2358 | PNG RGB | Raw app screen (mockup source) | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/raw_app_screens_1098x2358/07_save_multiple.png` | 1098×2358 | PNG RGB | Raw app screen (mockup source) | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/raw_app_screens_1098x2358/08_saved_library.png` | 1098×2358 | PNG RGB | Raw app screen (mockup source) | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/raw_app_screens_1098x2358/09_photo_editor.png` | 1098×2358 | PNG RGB | Raw app screen (mockup source) | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/raw_app_screens_1098x2358/10_video_editor.png` | 1098×2358 | PNG RGB | Raw app screen (mockup source) | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/raw_app_screens_1098x2358/11_text_status_maker.png` | 1098×2358 | PNG RGB | Raw app screen (mockup source) | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/raw_app_screens_1098x2358/12_festival_wishes.png` | 1098×2358 | PNG RGB | Raw app screen (mockup source) | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/raw_app_screens_1098x2358/13_daily_discover.png` | 1098×2358 | PNG RGB | Raw app screen (mockup source) | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/raw_app_screens_1098x2358/14_weather_status.png` | 1098×2358 | PNG RGB | Raw app screen (mockup source) | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/raw_app_screens_1098x2358/15_nearby_events.png` | 1098×2358 | PNG RGB | Raw app screen (mockup source) | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/raw_app_screens_1098x2358/16_private_folder.png` | 1098×2358 | PNG RGB | Raw app screen (mockup source) | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/raw_app_screens_1098x2358/17_storage_manager.png` | 1098×2358 | PNG RGB | Raw app screen (mockup source) | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/raw_app_screens_1098x2358/18_notifications.png` | 1098×2358 | PNG RGB | Raw app screen (mockup source) | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/raw_app_screens_1098x2358/19_premium.png` | 1098×2358 | PNG RGB | Raw app screen (mockup source) | Re-export from `_source` (HTML/SVG template) |
| `store_screenshots/raw_app_screens_1098x2358/20_settings_permissions.png` | 1098×2358 | PNG RGB | Raw app screen (mockup source) | Re-export from `_source` (HTML/SVG template) |
| `website_assets/wazapp_app_promo_banner_1200x400.jpg` | 1200×400 | JPG RGB | Website | Re-export from `_source` (HTML/SVG template) |
| `website_assets/wazapp_leaderboard_banner_728x90.png` | 728×90 | PNG RGB | Website | Re-export from `_source` (HTML/SVG template) |
| `website_assets/wazapp_mrec_banner_300x250.png` | 300×250 | PNG RGB | Website | Re-export from `_source` (HTML/SVG template) |
| `website_assets/wazapp_open_graph_1200x630.jpg` | 1200×630 | JPG RGB | Open Graph / Twitter card | Re-export from `_source` (HTML/SVG template) |
| `website_assets/wazapp_website_hero_1920x1080.jpg` | 1920×1080 | JPG RGB | Website | Re-export from `_source` (HTML/SVG template) |
| `website_assets/wazapp_website_hero_3840x2160@2x.jpg` | 3840×2160 | JPG RGB | Website | Re-export from `_source` (HTML/SVG template) |
| `website_assets/favicons/apple-touch-icon-180x180.png` | 180×180 | PNG RGB | Favicon / web app icon | Re-export from `_source` (HTML/SVG template) |
| `website_assets/favicons/favicon-16x16.png` | 16×16 | PNG RGBA (transparent) | Favicon / web app icon | Re-export from `_source` (HTML/SVG template) |
| `website_assets/favicons/favicon-192x192.png` | 192×192 | PNG RGB | Favicon / web app icon | Re-export from `_source` (HTML/SVG template) |
| `website_assets/favicons/favicon-32x32.png` | 32×32 | PNG RGBA (transparent) | Favicon / web app icon | Re-export from `_source` (HTML/SVG template) |
| `website_assets/favicons/favicon-48x48.png` | 48×48 | PNG RGBA (transparent) | Favicon / web app icon | Re-export from `_source` (HTML/SVG template) |
| `website_assets/favicons/favicon-512x512.png` | 512×512 | PNG RGB | Favicon / web app icon | Re-export from `_source` (HTML/SVG template) |
| `website_assets/favicons/favicon.svg` | vector | SVG | Favicon / web app icon | Editable vector (Illustrator, Figma, Inkscape, Canva upload) |
| `youtube/wazapp_promo_detailed_60s_1920x1080.en.srt` | — | SubRip captions (English) | YouTube (16:9) | Generated from on-screen text |
| `youtube/wazapp_promo_detailed_60s_1920x1080.mp4` | 1920×1080 | MP4 H.264 30 fps + AAC 48 kHz, 60.0 s | YouTube (16:9) | Re-render: `_source/make_video.js` + `music.py` + `mux.py` |
| `youtube/wazapp_promo_main_44s_1920x1080.en.srt` | — | SubRip captions (English) | YouTube (16:9) | Generated from on-screen text |
| `youtube/wazapp_promo_main_44s_1920x1080.mp4` | 1920×1080 | MP4 H.264 30 fps + AAC 48 kHz, 43.7 s | YouTube (16:9) | Re-render: `_source/make_video.js` + `music.py` + `mux.py` |
| `youtube/channel_art/yt_channel_banner_2560x1440.jpg` | 2560×1440 | JPG RGB | YouTube channel banner | Re-export from `_source` (HTML/SVG template) |
| `youtube/thumbnails/yt_thumbnail_60s_1280x720.jpg` | 1280×720 | JPG RGB | YouTube thumbnail | Re-export from `_source` (HTML/SVG template) |
| `youtube/thumbnails/yt_thumbnail_main_1280x720.jpg` | 1280×720 | JPG RGB | YouTube thumbnail | Re-export from `_source` (HTML/SVG template) |
