// =====================================================================================
// Store screenshots + feature showcase
// =====================================================================================
const { em, emL } = MK;
const I_ = ART.icon;
const pillC = (icon, text, color = '#0E8540') => `<div style="width:44px;height:44px;border-radius:14px;background:${color}1A;display:grid;place-items:center">${I_(icon, 24, color, 2.4)}</div>${text}`;

// One entry per feature, in store-story order. f(w,h) returns floating callouts (canvas px).
const FEATURES = {
  home: { kicker: 'Status saver', title: `Save statuses<br>in ${em('one tap')}`, sub: 'Works with WhatsApp and WhatsApp Business', screen: () => SCREENS.home(), wa: true,
    f: (w, h) => MK.callout(w * .5, h * .235, pillC('check', 'Both apps detected'), { s: w / 1080 * 1.55 }) + MK.callout(w * .58, h * .71, pillC('download', '18 statuses ready'), { s: w / 1080 * 1.55 }) },
  single: { kicker: 'Automatic detection', title: `Finds your<br>${em('WhatsApp')} for you`, sub: 'Only one app installed? WazApp shows just that one.', screen: () => SCREENS.home({ single: true }), wa: true, f: () => '' },
  statuses: { kicker: 'Browse', title: `Every status,<br>${em('sorted by day')}`, sub: 'Today, yesterday and earlier — new ones stand out', screen: () => SCREENS.statuses(), wa: true,
    f: (w, h) => MK.callout(w * .6, h * .5, pillC('sparkle', '3 new today'), { s: w / 1080 * 1.55 }) },
  gallery: { kicker: 'Photos & videos', title: `See it all in a<br>${em('clean gallery')}`, sub: 'Filter photos and videos. Saved ones are marked.', screen: () => SCREENS.gallery(), wa: true, f: () => '' },
  photoView: { kicker: 'Photo viewer', title: `View. Save.<br>${em('Share.')}`, sub: 'Full-screen preview with one-tap save', screen: () => SCREENS.photoViewer(), wa: true, f: () => '' },
  videoView: { kicker: 'Video viewer', title: `Play videos<br>${em('before you save')}`, sub: 'Scrub, save, share or open in the editor', screen: () => SCREENS.videoViewer({ playing: false }), wa: true, f: () => '' },
  multi: { kicker: 'Save multiple', title: `Pick many.<br>${em('Save at once.')}`, sub: 'Select the statuses you want and save them together', screen: () => SCREENS.gallery({ select: [0, 1, 3, 5] }), wa: true,
    f: (w, h) => MK.callout(w * .06, h * .74, pillC('check', '4 statuses saved'), { s: w / 1080 * 1.55, dark: true }) },
  saved: { kicker: 'Your library', title: `All your saves,<br>${em('organised')}`, sub: 'Favourites, filters, search and import from Photos & Files', screen: () => SCREENS.saved(), f: () => '' },
  photoEdit: { kicker: 'Photo editor', title: `Edit photos<br>${em('your way')}`, sub: 'Crop, adjust, 8 filters, text and stickers', screen: () => SCREENS.photoEditor(),
    f: (w, h) => MK.callout(w * .63, h * .6, pillC('sparkle', 'Vivid filter'), { s: w / 1080 * 1.55, rot: 3 }) + MK.callout(w * .03, h * .5, pillC('text', 'Add text'), { s: w / 1080 * 1.55, rot: -3 }) },
  videoEdit: { kicker: 'Video editor · Android', title: `Trim & caption<br>${em('your videos')}`, sub: 'Trim, crop, mute, text and stickers', screen: () => SCREENS.videoEditor(),
    f: (w, h) => MK.callout(w * .6, h * .74, pillC('scissors', 'Length 0:15'), { s: w / 1080 * 1.55 }) },
  maker: { kicker: 'Text Status Maker', title: `Text statuses in<br>${em('English & हिन्दी')}`, sub: 'Beautiful templates, fonts and colours', screen: () => SCREENS.statusMaker(), f: () => '' },
  festival: { kicker: 'Festival Wishes', title: `Wishes for every<br>${em('festival')}`, sub: 'Ready-to-share designs in Hindi & English', screen: () => SCREENS.festival(),
    f: (w, h) => MK.callout(w * .6, h * .44, pillC('flame', '47 occasions', '#B45309'), { s: w / 1080 * 1.55, rot: 3 }) },
  discover: { kicker: 'Daily Discover', title: `Fresh status ideas<br>${em('every day')}`, sub: 'Festivals, daily quotes, weather and your own events', screen: () => SCREENS.discover(), note: 'Weather shown is sample data.', f: () => '' },
  weather: { kicker: 'Weather status', title: `Turn the weather<br>into a ${em('status')}`, sub: 'Pick your city and share a weather card', screen: () => SCREENS.weather(), note: 'Weather shown is sample data for illustration.', f: () => '' },
  events: { kicker: 'Event status', title: `Invite friends<br>${em('in style')}`, sub: 'Make a status for your party, puja or meetup', screen: () => SCREENS.events(), f: () => '' },
  private: { kicker: 'Private Folder', title: `Keep private media<br>${em('hidden')}`, sub: 'Opens with your fingerprint, face or screen lock', screen: () => SCREENS.privateFolder(),
    f: (w, h) => MK.callout(w * .6, h * .42, pillC('fingerprint', 'Device lock'), { s: w / 1080 * 1.55, rot: 3 }) },
  storage: { kicker: 'Storage Cleaner', title: `Free up space,<br>${em('safely')}`, sub: 'Find large files and duplicates — you decide what goes', screen: () => SCREENS.storage(), f: () => '' },
  notifications: { kicker: 'Stay in the loop', title: `Tips, updates and<br>${em('new designs')}`, sub: 'An inbox for news from the WazApp team', screen: () => SCREENS.notifications(), f: () => '' },
  premium: { kicker: 'Premium · coming soon', title: `Go ${em('ad-free')}<br>with Premium`, sub: 'A one-time upgrade that removes all ads', screen: () => SCREENS.premium(), f: () => '' },
  settings: { kicker: 'Privacy first', title: `You stay<br>${em('in control')}`, sub: 'Clear permissions, app lock and theme options', screen: () => SCREENS.settings(), f: () => '' },
};

function featureShot(key, { w = 1080, h = 1920, theme = 'deep', ios = false } = {}) {
  const F = FEATURES[key];
  let title = F.title;
  if (theme === 'light') title = title.replace(/color:#7CF0A6/g, 'color:#0E8540');
  const disc = [F.wa ? MK.DISC : '', F.note || ''].filter(Boolean).join(' ');
  return MK.storeShot({ w, h, theme, kicker: F.kicker, title, sub: F.sub, screen: F.screen(), floats: F.f(w, h), disclaimer: disc, ios });
}

// Google Play — 8 phone screenshots, 1080x1920 (9:16), story order.
const PLAY_ORDER = ['home', 'multi', 'statuses', 'photoEdit', 'videoEdit', 'maker', 'festival', 'private'];
PLAY_ORDER.forEach((k, i) => { COMPS[`play_${String(i + 1).padStart(2, '0')}_${k}`] = () => featureShot(k, { theme: i % 2 ? 'light' : 'deep' }); });

// App Store concepts — 6.9" 1320x2868. iOS cannot read WhatsApp's status storage and has no video
// editor yet, so the iOS story leads with import, editing and creation features only.
const IOS_ORDER = ['saved', 'photoEdit', 'maker', 'festival', 'discover', 'events', 'private', 'storage'];
IOS_ORDER.forEach((k, i) => { COMPS[`ios_${String(i + 1).padStart(2, '0')}_${k}`] = () => featureShot(k, { w: 1320, h: 2868, theme: i % 2 ? 'light' : 'deep', ios: true }); });

// Full feature showcase — every screen as a marketing image (website, social, decks).
Object.keys(FEATURES).forEach((k, i) => { COMPS[`showcase_${String(i + 1).padStart(2, '0')}_${k}`] = () => featureShot(k, { theme: i % 2 ? 'light' : 'deep' }); });
