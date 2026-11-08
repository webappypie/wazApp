# WazApp UI/UX Specification

## Brand direction
Familiar, friendly, fast and premium. Use an original green/teal status-inspired palette, not copied WhatsApp logos or official assets. Suggested tokens: deep teal `#075E54`, green `#128C7E`, accent `#25D366`, background `#F7FAF8`, text `#17211F`, muted `#66736F`. Tagline: **Save. Style. Share.**

## Navigation
Prefer existing coherent navigation. Suggested destinations: Home, Saved, Create, Private, Tools/Settings. If five tabs create clutter, use four and place utilities in a clear secondary surface.

## Home
Clear header and explanation. Android shows only genuinely accessible status media. iOS offers Photos/Files import and local library; never show a fake WhatsApp status feed. Primary actions: browse/import, saved library, create status. Scan progress and timestamps must reflect real operations. Promotions only from valid WAPCentral content and clearly labelled; ads must not resemble app controls.

## Library
Real thumbnails, type and video duration, search/filters that actually change results, persistent favourites/recents, multi-select and clear cancel. Bulk deletion confirmation states count and scope.

## Viewer
Full-screen media, correct aspect ratio, safe-area-aware controls, video controls only for video, and save/share/favourite actions. Missing media gets a recoverable error.

## Photo editor
Canvas preview plus compact scrollable tools: Adjust, Crop, Filters, Text, Stickers. Sliders show values and reset. Undo/redo reflect real edit history. Export has actual progress/errors and leaves original intact.

## Video editor
Preview, timeline/trim handles, time/duration, mute state and only supported export choices. Real progress/cancel; warn before discarding edits.

## Status maker
Text canvas, backgrounds/templates, text controls, Hindi/English. Test Devanagari shaping, wrapping, emoji and export; no clipped text. Provide 20–30 genuinely distinct presets.

## Private and storage
Explain app-private storage and authentication state. Do not say encrypted unless true. Storage totals must be accurate; duplicate suggestions never auto-delete. Confirm destructive actions.

## Design system and states
Centralized tokens for spacing, typography, radii, elevation, colour and motion. Every screen needs meaningful loading, empty, denied/partial permission, offline, error/retry and success states as applicable. Accessible contrast/touch targets, large text, safe areas and reduced-motion consideration. Avoid fixed layouts that overflow small screens.

## Screen inventory
Startup, onboarding, permission rationale/recovery, home/discovery, source-access setup, library/search/filter, viewer, save progress, multi-select, photo editor, video editor, status maker/templates, private folder/auth, storage manager, notification centre if supported, premium/remove ads, settings, privacy/about and integration/offline errors.


## Implemented design system (Phase 7)
Reference: the local Clenzy project (patterns only). Tokens: `core/design/tokens.dart` (colours, spacing, radii, type) and `core/design/waz_theme.dart` (`WazTheme` extension: hero gradients, on-hero colours, signature green, `AppMotion`). Fonts: Sora (display) + Plus Jakarta Sans (body), Hind as Devanagari fallback. Components: `AppCard`, `SectionTitle`, `AccentIcon`, `StatusPill`, `Entrance`, `StatusRing`, `MediaTile`, `EmptyState`/`ErrorState`/skeletons. Home shows one hero card per installed WhatsApp app; statuses open in a source screen grouped by day.

## Design-reference redesign (Phase 8, Nov 2026)
Implemented from the owner's two WazApp reference boards. Tokens: brand green `#0E8540` (darkened from the board's green to pass WCAG AA 4.5:1 with white text), accent `#25D366`, deep green `#0B4D2C`, teal `#12A884`, premium gold. Component kit: `core/widgets/waz_components.dart` (`WazLogo`, `GradientButton`, `PillAction`, `SegmentTabs`, `IconTile`, `ToolTile`/`ToolGrid`, `RowGroup`/`RowItem`, `PremiumBanner`, `RingAvatar`, `CircleCheck`, `SourceBadge`, `DonutChart`).
Navigation: Home / Statuses / Saved / Tools / Settings. Private Folder, Storage Cleaner, Templates, Premium, Promotions and the Settings sub-pages are pushed routes.
Deliberate deviations from the boards (no fake data or controls):
- Contact names/avatars: WhatsApp's status folder has no sender data, so "contacts" are real day groups ("Today · 5 statuses · 2m ago"); rings show real thumbnails. No "My Status" ring.
- No search on Statuses (files are hash-named; nothing meaningful to search).
- Private Folder lock uses the phone's own fingerprint/face/screen lock; there is no app PIN keypad and no "Forgot password".
- Premium shows only the real benefit (removes ads), no price and a disabled purchase button: no billing product ID is configured.
- Promotions show only a signed WAPCentral campaign; no invented offers, discounts or app listings.
- Tools lists only working tools (no Merge/Compress/GIF/Collage/Remove BG/PDF). Video editor keeps Trim/Crop/Text/Stickers/Output (no Speed/Filter/Music, which the encoder path does not support). Photo editor has no Brush.
- Storage donut shows real device used/free (Android StatFs); "Clean Now" removes only export scratch, unreferenced files and broken entries.
