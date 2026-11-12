# AdMob configuration audit, WAPCentral fallback and device test

Date: 2026-11-12. Branch `feat/design-reference-redesign`. Android only.
Device: **Xiaomi Redmi Note 11 Pro+ 5G (model 2201116SI), Android 13 (API 33)**, USB adb, Wi-Fi.
No release APK/AAB was generated. Signing files and the separate credentials folder were not touched.

## Result

| Check | Result |
|---|---|
| Official AdMob App ID | **Exact match** in every build type (was: Google's sample App ID in debug/profile; fixed) |
| WAPCentral integration | **Working**: live `/api/platform/v1/ads/config` HTTP 200, version `ce980066e31c7149`, production mode |
| Remote production ad units | **Correctly used** (release): units come from WAPCentral's `mediationChain` (`networkId: admob`) |
| Local production fallback IDs | **Configured and verified** (were missing; added). Match the guide and the live WAPCentral config |
| Debug test ads | **Working**: native, banner, rewarded Google test ads loaded on the device |
| Release production configuration | **Correct**: release manifest App ID verified; production units only in release and only when WAPCentral is not in testing mode (unit-tested; not run on device: release build not allowed yet) |
| WAPCentral failure handling | **Working**: offline, timeout, invalid response, no cache, corrupt cache |
| Recovery after reconnection | **Working**: in-session (2-minute retry while on fallback) and on next launch |
| Physical device testing | **Completed**, except interstitial and app-open on device (see gaps) |
| App stability | **No crashes**; no WazApp error lines in logcat; 497 tests pass, `flutter analyze` clean |

## Where things are configured

| What | File |
|---|---|
| AdMob App ID | `android/app/build.gradle.kts` (`manifestPlaceholders["admobAppId"]`, `defaultConfig`, applies to debug/profile/release) -> `android/app/src/main/AndroidManifest.xml` (`com.google.android.gms.ads.APPLICATION_ID`). Mirror for tests: `AdMobAdUnits.appId` |
| Local fallback + test unit IDs | `lib/integrations/wapcentral/ads/admob_ad_units.dart` |
| Selection / cache / refresh | `lib/integrations/wapcentral/ads/ads_config_service.dart` (`AdConfigResolver`, `WazAppAdsConfigService`) |
| SDK wiring | `lib/integrations/wapcentral/ads/ads_controller.dart` (`WapAdsBackend.initialize`) |
| Unit use / debug safeguard / ID validation | `lib/integrations/wapcentral/ads/admob_provider.dart` |
| Cache on device | `<app support dir>/wapcentral/ads_config.json` (`/data/data/com.webappypie.wazapp/files/wapcentral/ads_config.json`) |
| iOS App ID | **Not configured** (`GADApplicationIdentifier` absent; iOS not built) |

No other App ID exists in the Android project (checked `src/debug`, `src/profile`, gradle files, Dart sources).

## Ad unit IDs per placement

| Format | WazApp placement(s) | Release, WAPCentral production (live = local fallback) | Debug/profile (always) |
|---|---|---|---|
| Banner | `saved_banner` | `ca-app-pub-4918750794442822/5243027238` | `ca-app-pub-3940256099942544/9214589741` |
| Native | `home_native`, `discover_gallery_native` | `ca-app-pub-4918750794442822/7299052775` | `ca-app-pub-3940256099942544/2247696110` |
| Interstitial | `interstitial_after_save` | `ca-app-pub-4918750794442822/8480272506` | `ca-app-pub-3940256099942544/1033173712` |
| Rewarded | `rewarded_ad_free` | `ca-app-pub-4918750794442822/7167190836` | `ca-app-pub-3940256099942544/5224354917` |
| App open | `app_open_return` | `ca-app-pub-4918750794442822/1367447120` | `ca-app-pub-3940256099942544/9257395921` |
| Rewarded interstitial | not used | disabled in WAPCentral, no fallback | - |

Release + WAPCentral **testing mode**: WAPCentral's own units are used as served; any locally filled format uses the
Google test unit.

## Runtime selection flow

```
App start (after first frame, needs WAP_APP_KEY)
  -> GET /api/platform/v1/ads/config  (6 s limit)
       200 + valid (success, "enabled" bool, formats object, appId == app_1792836068231)
            -> source = wapCentral; save raw config to cache
       error / timeout / HTTP != 200 / invalid
            -> cached WAPCentral config valid?  yes -> source = cache
                                                no  -> source = local (local units, local pacing)
  -> per format (banner, native, interstitial, rewarded, app open):
       ads disabled (kill switch)          -> no ads, never re-enabled locally
       format disabled                     -> off, never re-enabled locally
       well-formed AdMob unit present      -> WAPCentral's unit
       missing / empty / malformed unit    -> local unit for that format only
  -> non-release build: every AdMob unit replaced by Google's test unit (resolver AND provider)
  -> provider requests only IDs matching ca-app-pub-<16 digits>/<10 digits> (an App ID or malformed ID is never requested)
Refresh: on resume (>= 60 s apart) and by timer: 15 min on wapCentral, 2 min on cache/local.
  success -> back to WAPCentral; failure -> keep current config. A late answer after a timeout is applied.
Eligibility on top (unchanged): Premium (store-verified) / ad-free window / entitlement verifying -> no ads;
AdFrequencyManager limits and placement rules apply to every source.
```

## Device test log evidence (debug build, `--dart-define-from-file=dart_defines.json`)

1. Launch + App ID: no crash. Merged debug and release manifests: `ca-app-pub-4918750794442822~8675091503`.
2. Online:
   `[AdsConfig] source=wapCentral vce980066e31c7149 enabled=true ... banner:wapCentral native:wapCentral ...`
   `[AdMob] native loaded ca-app-pub-3940256099942544/2247696110`; Google native validator: "No implementation issues found". Cache file written (2623 bytes).
3. Wi-Fi and data off, cache present: `source=cache vce980066e31c7149 ... WAPCentral ads config unavailable (_ClientSocketException); using cache`. Ad request failed cleanly (no network to Google either).
4. Wi-Fi and data off, cache deleted: `source=local vlocal_fallback ... using local`; app stayed up.
5. Recovery in the same process (pid 11335): Wi-Fi on at 23:42:28, `source=wapCentral` at 23:44:01 (2-minute fallback retry).
6. WAPCentral unreachable, internet up (debug-only `WAP_ADS_HOST_OVERRIDE=https://10.255.255.1`): `WAPCentral ads config unavailable (timeout); using local` then `[AdMob] native loaded ...` and `banner loaded ...`: fallback units actually serve.
7. Rewarded ("Take an ad-free hour"): `rewarded request ...5224354917`, `rewarded: reward earned`; afterwards Home/Saved made **zero** ad requests (ad-free window gate works).
8. Next normal launch: `source=wapCentral` again.

## Gaps and owner actions

- **Premium on device**: not testable; no Play Billing product ID, so nobody can be Premium in this build. Covered by unit tests (`test/features/ads/ad_policy_test.dart`) and the same eligibility gate verified on device via the ad-free window.
- **Interstitial / app open on device**: not triggered. Interstitial needs a 3rd status-save batch and the device had 0 WhatsApp statuses; app open needs >= 10 min in background. Frequency rules are covered by `full_screen_ads_test.dart` / `ad_policy_test.dart`; the full-screen load/show path was exercised by the rewarded ad.
- **UMP consent**: `consent update failed 3` on every online launch (code 2 offline). Ads still start (canRequestAds falls back). Configure the GDPR/consent message for this App ID in the AdMob console (Privacy & messaging); verify after.
- **AdMob console mediation**: with the real App ID the SDK reports Vungle, AppLovin and AdColony adapters (`notReady`). None are in the APK (checked dex). Likely mediation groups in the AdMob account; remove them or ignore (WazApp is AdMob-only).
- **Release build must pass the key**: without `WAP_APP_KEY` ads are off entirely (by design, no fallback). Build with `flutter build appbundle --release --dart-define-from-file=dart_defines.json`.
- **Stale release artifacts**: `build/app/outputs/bundle/release/app-release.aab` and `flutter-apk/app-release.apk` date from 2026-10-25 and predate these fixes. Do not upload them.
- Keep `AdMobAdUnits.production` in sync if units change in the WAPCentral dashboard (a unit test compares it to the live-shaped config).
- iOS App ID / units not configured (iOS not built).
