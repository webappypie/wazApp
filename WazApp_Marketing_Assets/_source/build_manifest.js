// Generates manifest.json: every still asset -> output path, scale, format, alpha.
// Run: node build_manifest.js && node render.js manifest.json && python -I finalize.py
const fs = require('fs');
const M = [];
const add = (id, out, scale = 1, alpha = false) => M.push({ id, out, scale, alpha });

// Branding
for (const v of ['logo_mark', 'logo_mark_white', 'logo_mark_mono_dark']) add(v, `branding/logo/wazapp_${v}_1024.png`, 1, true);
for (const v of ['horizontal_light', 'horizontal_dark', 'horizontal_tagline_light', 'horizontal_tagline_dark', 'stacked_light', 'stacked_dark']) add('logo_' + v, `branding/logo/wazapp_logo_${v}.png`, 1, true);
add('tagline_lockup', 'branding/tagline/wazapp_tagline_save_style_share_light.png', 1, true);
add('tagline_lockup_dark', 'branding/tagline/wazapp_tagline_save_style_share_dark.png', 1, true);
add('splash_android', 'branding/splash/wazapp_splash_android_1098x2358.png', 3);
add('splash_ios', 'branding/splash/wazapp_splash_ios_1320x2868.png', 3);

// App icons
add('icon_primary', 'app_icon/store/google_play_icon_512.png', .5, true);
add('icon_primary', 'app_icon/store/app_store_icon_1024.png', 1, false);
for (const v of ['primary', 'dark', 'light', 'teal', 'gold', 'mono']) { add(`icon_${v}`, `app_icon/variations/wazapp_icon_${v}_1024.png`); add(`icon_${v}_rounded`, `app_icon/variations/wazapp_icon_${v}_rounded_1024.png`, 1, true); }
add('adaptive_foreground', 'app_icon/android_adaptive/ic_launcher_foreground_432.png', 1, true);
add('adaptive_background', 'app_icon/android_adaptive/ic_launcher_background_432.png');
add('adaptive_monochrome', 'app_icon/android_adaptive/ic_launcher_monochrome_432.png', 1, true);
add('icon_preview_board', 'app_icon/wazapp_icon_system_board_1920x1080.png');
for (const s of [16, 32, 48, 180, 192, 512]) add(`favicon_${s}`, `website_assets/favicons/${s === 180 ? 'apple-touch-icon' : 'favicon'}-${s}x${s}.png`, 1, s < 180);

// Store
['home', 'multi', 'statuses', 'photoEdit', 'videoEdit', 'maker', 'festival', 'private'].forEach((k, i) => add(`play_${String(i + 1).padStart(2, '0')}_${k}`, `store_screenshots/google_play_phone_1080x1920/${String(i + 1).padStart(2, '0')}_${k.replace(/[A-Z]/g, c => '_' + c.toLowerCase())}.png`));
['saved', 'photoEdit', 'maker', 'festival', 'discover', 'events', 'private', 'storage'].forEach((k, i) => add(`ios_${String(i + 1).padStart(2, '0')}_${k}`, `store_screenshots/app_store_iphone_6.9in_1320x2868/${String(i + 1).padStart(2, '0')}_${k.replace(/[A-Z]/g, c => '_' + c.toLowerCase())}.png`));
['home', 'single', 'statuses', 'gallery', 'photoView', 'videoView', 'multi', 'saved', 'photoEdit', 'videoEdit', 'maker', 'festival', 'discover', 'weather', 'events', 'private', 'storage', 'notifications', 'premium', 'settings'].forEach((k, i) => add(`showcase_${String(i + 1).padStart(2, '0')}_${k}`, `store_screenshots/feature_showcase_1080x1920/${String(i + 1).padStart(2, '0')}_${k.replace(/[A-Z]/g, c => '_' + c.toLowerCase())}.png`));
const RAW = ['00_splash', '01_home_dashboard', '02_home_single_source', '03_statuses_by_day', '04_status_gallery', '05_photo_status_viewer', '06_video_status_viewer', '07_save_multiple', '08_saved_library', '09_photo_editor', '10_video_editor', '11_text_status_maker', '12_festival_wishes', '13_daily_discover', '14_weather_status', '15_nearby_events', '16_private_folder', '17_storage_manager', '18_notifications', '19_premium', '20_settings_permissions'];
RAW.forEach(r => add('screen_' + r, `store_screenshots/raw_app_screens_1098x2358/${r}.png`, 3));

// Cover graphics
add('play_feature_graphic', 'cover_graphics/google_play_feature_graphic_1024x500.png');
add('web_cover_1600x900', 'cover_graphics/wazapp_main_cover_1600x900.png');
add('fb_cover_1640x624', 'cover_graphics/facebook_page_cover_1640x624.png');

// Website & SEO
add('web_hero_1920x1080', 'website_assets/wazapp_website_hero_1920x1080.jpg');
add('web_hero_1920x1080', 'website_assets/wazapp_website_hero_3840x2160@2x.jpg', 2);
add('og_image_1200x630', 'website_assets/wazapp_open_graph_1200x630.jpg');
add('web_app_promo_banner_1200x400', 'website_assets/wazapp_app_promo_banner_1200x400.jpg');
add('web_banner_728x90', 'website_assets/wazapp_leaderboard_banner_728x90.png');
add('web_banner_300x250', 'website_assets/wazapp_mrec_banner_300x250.png');
for (const k of ['seo_status_saver', 'seo_business_support', 'seo_photo_video_editor', 'seo_festival_wishes', 'seo_daily_discover', 'seo_private_folder', 'seo_storage_manager', 'seo_text_status_maker']) add(k, `seo_images/wazapp-${k.slice(4).replace(/_/g, '-')}-1200x800.jpg`);

// Social
for (const k of ['ig_post_01_launch', 'ig_post_02_save', 'ig_post_03_editor', 'ig_post_04_festival', 'ig_post_05_discover', 'ig_post_06_private']) add(k + '_1080x1350', `social_media/instagram_facebook_feed_1080x1350/${k.replace('ig_', '')}.jpg`);
add('ig_square_01_tagline_1080x1080', 'social_media/square_1080x1080/square_01_tagline.jpg');
add('ig_square_02_features_1080x1080', 'social_media/square_1080x1080/square_02_features.jpg');
add('story_01_save_1080x1920', 'social_media/stories_1080x1920/story_01_save.jpg');
add('story_02_festival_1080x1920', 'social_media/stories_1080x1920/story_02_festival.jpg');
add('reel_cover_15s', 'reels/covers/reel_cover_15s_1080x1920.jpg');
add('reel_cover_main', 'reels/covers/reel_cover_main_1080x1920.jpg');
add('reel_cover_festival', 'reels/covers/reel_cover_festival_1080x1920.jpg');
add('yt_thumbnail_main_1280x720', 'youtube/thumbnails/yt_thumbnail_main_1280x720.jpg');
add('yt_thumbnail_60s_1280x720', 'youtube/thumbnails/yt_thumbnail_60s_1280x720.jpg');
add('yt_channel_banner_2560x1440', 'youtube/channel_art/yt_channel_banner_2560x1440.jpg');

// Brand guidelines pages
['01_cover', '02_story', '03_logo', '04_clearspace', '05_dont', '06_colour', '07_type', '08_ui', '09_icon', '10_voice'].forEach(p => add('guide_' + p, `brand_guidelines/pages/${p}.png`));
add('contact_sheet', 'brand_guidelines/wazapp_screen_inventory_sheet.png');

fs.writeFileSync(__dirname + '/manifest.json', JSON.stringify(M, null, 1));
console.log(M.length, 'jobs');
