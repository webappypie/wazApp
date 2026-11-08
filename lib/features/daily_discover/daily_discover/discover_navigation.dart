// lib/features/daily_discover/daily_discover/discover_navigation.dart
//
// Routes and helpers that open Daily Discover screens with the right editor arguments.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../content_cache/content_store.dart';
import '../daily_quotes/daily_quotes.dart';
import '../festival_calendar/festival_calendar.dart';
import '../festival_wishes/wishes.dart';
import '../status_templates/design_spec.dart';
import 'design_editor_screen.dart';
import 'discover_providers.dart';
import 'discover_screens.dart';
import 'weather_events_screens.dart';

abstract final class DiscoverRoutes {
  static const festivals = '/discover/festivals';
  static const festival = '/discover/festival'; // /:id
  static const quotes = '/discover/quotes'; // /:id
  static const editor = '/discover/editor';
  static const weather = '/discover/weather';
  static const events = '/discover/events';
  static const myWishes = '/discover/my-wishes';
}

final List<RouteBase> discoverRoutes = [
  GoRoute(path: DiscoverRoutes.festivals, builder: (_, _) => const FestivalsScreen()),
  GoRoute(path: '${DiscoverRoutes.festival}/:id', builder: (_, s) => FestivalScreen(festivalId: s.pathParameters['id']!)),
  GoRoute(path: '${DiscoverRoutes.quotes}/:id', builder: (_, s) => QuoteCategoryScreen(categoryId: s.pathParameters['id']!)),
  GoRoute(
    path: DiscoverRoutes.editor,
    builder: (_, s) {
      final args = s.extra;
      if (args is! DesignEditorArgs) return const _MissingArgs();
      return DesignEditorScreen(args: args);
    },
  ),
  GoRoute(path: DiscoverRoutes.weather, builder: (_, _) => const WeatherScreen()),
  GoRoute(path: DiscoverRoutes.events, builder: (_, _) => const EventsScreen()),
  GoRoute(path: DiscoverRoutes.myWishes, builder: (_, _) => const MyWishesScreen()),
];

class _MissingArgs extends StatelessWidget {
  const _MissingArgs();

  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(), body: const Center(child: Text('This page could not be opened.')));
}

/// Editor for a festival: its greeting, all its wishes, all its designs.
DesignEditorArgs festivalEditorArgs(
  Festival f,
  List<Wish> wishes,
  List<DesignSpec> designs, {
  String? designId,
  int wishIndex = 0,
  ContentLang lang = ContentLang.en,
}) =>
    DesignEditorArgs(
      title: f.nameEn,
      designs: designs,
      heading: BilingualText(f.greetEn, f.greetHi),
      messages: [for (final w in wishes) EditorMessage(id: w.id, text: w.text)],
      initialDesignId: designId,
      initialMessage: wishIndex,
      lang: lang,
      savedKind: SavedKind.wish,
    );

/// Editor for a quote category.
DesignEditorArgs quoteEditorArgs(
  QuoteCategory c,
  List<DesignSpec> designs, {
  String? designId,
  int quoteIndex = 0,
  ContentLang lang = ContentLang.en,
}) =>
    DesignEditorArgs(
      title: c.name.en,
      designs: designs,
      heading: c.name,
      messages: [for (final q in c.items) EditorMessage(id: q.id, text: q.text)],
      initialDesignId: designId,
      initialMessage: quoteIndex,
      lang: lang,
      savedKind: SavedKind.quote,
    );

/// Opens a favourite / recent item. Returns false when the item no longer exists (content updated).
Future<bool> openSavedRef(BuildContext context, WidgetRef ref, SavedDesignRef r) async {
  final catalog = await ref.read(templateCatalogProvider.future);
  if (!context.mounted) return false;
  if (r.kind == SavedKind.wish) {
    final cal = await ref.read(festivalCalendarProvider.future);
    final lib = await ref.read(wishLibraryProvider.future);
    final w = lib.byId(r.contentId);
    final f = w == null ? null : cal.byId(w.festivalId);
    if (w == null || f == null || !context.mounted) return false;
    final wishes = lib.forFestival(f.id);
    context.push(DiscoverRoutes.editor,
        extra: festivalEditorArgs(f, wishes, catalog.forGroup(f.id), designId: r.templateId, wishIndex: wishes.indexOf(w)));
    return true;
  }
  final quotes = await ref.read(quoteLibraryProvider.future);
  final q = quotes.quoteById(r.contentId);
  final c = q == null ? null : quotes.byId(q.categoryId);
  if (q == null || c == null || !context.mounted) return false;
  context.push(DiscoverRoutes.editor,
      extra: quoteEditorArgs(c, catalog.forGroup(c.id), designId: r.templateId, quoteIndex: c.items.indexOf(q)));
  return true;
}

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String formatDiscoverDate(DateTime d, {bool weekday = true}) =>
    '${weekday ? '${_days[d.weekday - 1]}, ' : ''}${d.day} ${_months[d.month - 1]} ${d.year}';

String formatClock(DateTime d) {
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  return '$h:${d.minute.toString().padLeft(2, '0')} ${d.hour < 12 ? 'AM' : 'PM'}';
}

/// "Today", "Tomorrow", "In 5 days", "Ongoing".
String countdownLabel(FestivalOccurrence o, DateTime today) {
  final d = o.daysFrom(today);
  if (d < 0 || (d == 0 && o.festival.days > 1 && !_sameDay(o.start, today))) return 'Ongoing';
  if (d == 0) return 'Today';
  if (d == 1) return 'Tomorrow';
  return 'In $d days';
}

bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
