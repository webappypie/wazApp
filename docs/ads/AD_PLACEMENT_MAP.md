# WazApp ad placement map

Single source for every ad WazApp can show, when, and how often. Code of record:
`lib/features/ads/application/ad_placement_manager.dart` (placement list + eligibility),
`lib/features/ads/application/ad_frequency_manager.dart` (daily limits, cooldown, persistence),
`lib/features/ads/domain/ad_policy.dart` (all numbers), `lib/features/ads/application/rewarded_ad_manager.dart`.

Ad source: Google AdMob through `wap_ads_sdk` (unchanged; no WAPCentral work in this change). WAPCentral can switch
any format or placement key off; WazApp's local policy only ever narrows what it allows. Debug/profile builds request
**Google test units only** (`AdMobWapProvider.testUnits`); production units are used only in release builds.
Unit source per format: WAPCentral -> cached WAPCentral config -> local fallback units
(`docs/ads/ADMOB_CONFIG_AUDIT.md`).

## Eligibility (applies to every placement)

`adEligibilityProvider` returns `allowed` only when all hold:

1. Ads are on: platform key present, WAPCentral `enabled`, SDK started (offline at start → off).
2. The Premium entitlement has been **verified** (`premiumEntitlementProvider`); nothing is requested while verifying.
3. The verified entitlement is not ad-free (Premium users get no banner, native or full-screen ad).
4. No rewarded ad-free window is active.

## Placements

| Key | Type | Screen | Rule | Frequency |
|---|---|---|---|---|
| `home_banner` | Banner (inline adaptive) | Home | Last item of the Home scroll, below all content. Never over the tab bar; nothing above it moves when it loads. | Non-intrusive, 1 per screen |
| `saved_banner` | Banner (inline adaptive) | Saved | Under the grid; hidden while selecting items. | Non-intrusive, 1 per screen |
| (promo) | WAPCentral promotion (wap_promo_sdk) | Home | Signed campaign card just above "Create Something Today"; zero height when the dashboard has no live campaign. Not an ad network placement; not hidden by Premium. | Server frequency cap |
| `home_native` | Native | Home › Daily Discover | One framed card labelled "Sponsored · Advertisement" between Daily Discover sections. | 1 per feed |
| `discover_gallery_native` | Native | Festival Wishes / Quotes gallery | One framed, labelled card after the first 4 organic templates, only when more follow. | 1 per gallery (never consecutive) |
| `interstitial_after_save` | Interstitial | Statuses › source list (multi-save) | After every 3rd successful save batch, ~1 s after the result is shown. Never from the status preview (video may play), never on failure/cancel. | Shares full-screen budget |
| `app_open_return` | App open | Main tabs only (`/`, `/statuses`, `/saved`, `/tools`) | On return after ≥ 10 min away, at most once per 4 h; not during the service notice. | Shares full-screen budget |
| `rewarded_ad_free` | Rewarded | Settings › Premium › "Take an ad-free hour" | User tap only, after a dialog explaining the reward and showing today's remaining allowance. Reward: 60 min with no banner/native/full-screen ads. | Max 2 **completed** per local day |

Never placed: Private Folder, media viewer / status preview, photo/video/design editors, permission setup,
Settings rows (other than the user-initiated rewarded offer), next to destructive actions.

## Full-screen policy (interstitial + app open)

| Rule | Value |
|---|---|
| Daily budget | **2** by default (`AD_INTERSTITIAL_PER_DAY`), clamped to a **hard maximum of 3** |
| Cooldown between impressions | 4 min (`AD_INTERSTITIAL_COOLDOWN_MIN`, never below 2) |
| Startup grace | none in the first 90 s after launch |
| After permission setup | none for 5 min after the setup screen closes |
| Counting | only when an ad was actually displayed; each impression id counted once |
| Limit reached | no request is made |

## Rewarded policy

- Optional and user-initiated; never shown automatically; hidden for Premium and when no rewarded ad can be served.
- Reward granted **only** when the network reports `rewardGranted` (AdMob `onUserEarnedReward`). Failed load,
  skip or early close: nothing granted, nothing counted.
- Duplicate callbacks: reward ids are remembered; the same id is honoured once.
- At the limit the row says so and no ad is requested.

## Daily reset and persistence

- State is stored in `SharedPreferences` key `ad_frequency_v1` after every change (survives restarts).
- Counts reset when the **local** calendar date moves forward. If the date moves backwards (clock or time zone change
  westwards) counts are kept, so changing the clock never grants extra ads. A last-shown time in the future is treated
  as "just shown" (cooldown applies). The ad-free window is capped to the most that could have been earned.

## Premium / Remove Ads

`PremiumEntitlementService` is the only source of the ad-free state. This build ships
`UnconfiguredPremiumEntitlementService` because no Google Play product ID has been supplied: purchases and restore are
reported as unavailable and nobody is treated as Premium. Adding billing means implementing that interface (verify
on start/resume, restore on request) and overriding `premiumEntitlementServiceProvider`; ad suppression then follows
automatically.

## Testing

Unit/widget tests: `test/features/ads/ad_policy_test.dart`, `test/integrations/full_screen_ads_test.dart`,
`test/integrations/ads_test.dart`, `test/features/settings/settings_screen_test.dart`.
On device: use debug builds only (test units). Never tap production ads.
