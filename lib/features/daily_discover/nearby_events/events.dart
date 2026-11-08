// lib/features/daily_discover/nearby_events/events.dart
//
// Nearby events: a replaceable source interface, with NO live source configured in this build.
//
// Evaluation (2026-11-08, see docs/daily_discover/DAILY_DISCOVER.md):
//   * Ticketmaster Discovery API — free key, but its terms forbid deriving revenue from the API (WazApp is
//     ad-supported) and it has no Indian market/inventory. Not used.
//   * Eventbrite public search was shut down in 2019; PredictHQ, Songkick, Meetup, SeatGeek are paid,
//     partner-only or have no Indian coverage.
//   * Indian government calendars (UTSAV / Incredible India) have no API and need written reuse permission.
//   * Wikidata (CC0) lists only ~15 upcoming Indian events nationally — far too sparse for a city feed.
// So the app shows only genuine data: when no licensed source is configured it says so plainly and offers
// seasonal status ideas and a "your own event" status creator (details typed by the user), never a feed of
// invented events. A future licensed source plugs in by implementing [EventsSource].

import 'package:equatable/equatable.dart';

enum EventCategory {
  music('Concerts & music'),
  festival('Festivals & fairs'),
  exhibition('Exhibitions'),
  food('Food events'),
  sports('Sports'),
  cultural('Cultural'),
  weekend('Weekend activities'),
  community('Community');

  const EventCategory(this.label);
  final String label;
}

class DiscoverEvent extends Equatable {
  const DiscoverEvent({
    required this.id,
    required this.name,
    required this.category,
    required this.start,
    required this.venue,
    required this.city,
    required this.sourceName,
    this.description = '',
    this.url,
    this.imageUrl,
    this.timeKnown = true,
  });

  final String id;
  final String name;
  final EventCategory category;
  final DateTime start;

  /// False when the source gives only a date (never invent a time).
  final bool timeKnown;
  final String venue;
  final String city;
  final String description;

  /// Where the data came from (shown on cards and in shared images).
  final String sourceName;
  final Uri? url;

  /// Only set when the source's licence allows displaying the image.
  final Uri? imageUrl;

  @override
  List<Object?> get props => [id, sourceName];
}

abstract class EventsSource {
  /// Human-readable source name for attribution.
  String get name;
  bool get isConfigured;
  Future<List<DiscoverEvent>> eventsNear(String city, {required DateTime from});
}

/// The build's default: no licensed event source.
class NoEventsSource implements EventsSource {
  const NoEventsSource();

  @override
  String get name => 'None';

  @override
  bool get isConfigured => false;

  @override
  Future<List<DiscoverEvent>> eventsNear(String city, {required DateTime from}) async => const [];
}

/// An event the user describes themself (their own party, puja, match, meetup) to turn into a status.
class OwnEventDetails extends Equatable {
  const OwnEventDetails({required this.title, this.date, this.time = '', this.venue = '', this.note = ''});

  final String title;
  final DateTime? date;
  final String time;
  final String venue;
  final String note;

  /// The status text: title as heading, the rest as the message (blank parts omitted).
  (String, String) toHeadingAndMessage({required String Function(DateTime) formatDate}) {
    final lines = <String>[
      if (date != null) [formatDate(date!), if (time.trim().isNotEmpty) time.trim()].join(' · '),
      if (date == null && time.trim().isNotEmpty) time.trim(),
      if (venue.trim().isNotEmpty) venue.trim(),
      if (note.trim().isNotEmpty) note.trim(),
    ];
    return (title.trim(), lines.join('\n'));
  }

  @override
  List<Object?> get props => [title, date, time, venue, note];
}
