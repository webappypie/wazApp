> Superseded as the master list by `docs/ads/AD_PLACEMENT_MAP.md` (all placements, limits and Premium rules).

# Daily Discover — ad placement map

Ad stack: unchanged. Ads still go `AdSlot` → `wap_ads_sdk` → Google AdMob (the app's only ad SDK, no mediation),
with test units in development as already configured. No new ad SDK or platform was added. Every slot:

* has zero height until a real ad has loaded, so there are no placeholders, gaps or fake impressions;
* reports impressions only through the SDK's own visibility-based tracking;
* carries the SDK's "Ad" badge (AdMob native template or the house-ad card);
* is hidden for users with a verified Premium (Remove Ads) entitlement and during a rewarded ad-free window
  (`DiscoverAdSlot` → `NativeAdPlacement` → central `adEligibilityProvider`). Premium cannot be bought in this build yet, but tests prove the rule.

| | Placement | Where | Status | Frequency / limits | Rationale |
|---|---|---|---|---|---|
| A | Home feed native (`home_native`, existing key) | Inside Daily Discover, after the compact Nearby Events card and before "Daily Quotes & Motivation" | **Implemented** (moved from the bottom of Home) | 1 per Home screen | Mid-feed, between two editorial sections that both start with a heading. Not directly above a permission, save or create action: the hero, wishes and daily-dose actions are all above it. Its "Ad" badge and SDK styling separate it from editorial cards. |
| B | Template gallery native (`discover_gallery_native`, new key) | Festival screen, after the first 4 organic designs, full width, only when at least one more design follows | **Implemented.** Verified on the device on 2026-11-08: the current ad configuration serves a Google *test* native ad for this key. The owner can switch it off per placement in the ad configuration | 1 per gallery | Full width between grid rows, so it cannot be mistaken for a template card and never sits inside the grid. |
| C | Saved library banner (`saved_banner`, existing) | Saved tab | **Unchanged** | — | Already reviewed in phase 6. It does not cover selection, preview or sharing controls. |
| D | Interstitials | — | **Not added** for Daily Discover | — | Saving, editing, exporting and sharing a status are never interrupted. The app's existing conservative interstitial (after every 3rd status-save batch, at least 4 minutes apart) is not triggered by Discover saves. |
| E | Banners | — | **Not added** | — | No Discover screen is low-interaction enough to justify a persistent banner. Banners would take space from previews and editors. |

## Never

* No ads in the status editor, weather or event creators, the location or city picker, or permission setup.
* No ad styled as, or placed inside, a festival template grid cell.
* No clicks on production ads during testing. Development builds use the test units configured on the ad
  platform side.
