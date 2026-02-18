// Модели для API /api/brightdata/calendar-data и event-detail

class CalendarData {
  final Map<String, List<VenueGroup>> eventsData;
  final SearchCatalog searchCatalog;

  CalendarData({
    required this.eventsData,
    required this.searchCatalog,
  });

  factory CalendarData.fromJson(Map<String, dynamic> json) {
    final eventsDataRaw = json['eventsData'] as Map<String, dynamic>? ?? {};
    final Map<String, List<VenueGroup>> eventsData = {};
    for (final e in eventsDataRaw.entries) {
      final list = e.value as List<dynamic>? ?? [];
      eventsData[e.key] = list
          .map((v) => VenueGroup.fromJson(v as Map<String, dynamic>))
          .toList();
    }
    final catalog = json['searchCatalog'] != null
        ? SearchCatalog.fromJson(json['searchCatalog'] as Map<String, dynamic>)
        : SearchCatalog(composers: [], works: [], venues: []);
    return CalendarData(eventsData: eventsData, searchCatalog: catalog);
  }

  List<String> get sortedDates {
    final dates = eventsData.keys.toList()..sort();
    return dates;
  }
}

class SearchCatalog {
  final List<String> composers;
  final List<String> works;
  final List<VenueRef> venues;

  SearchCatalog({
    required this.composers,
    required this.works,
    required this.venues,
  });

  factory SearchCatalog.fromJson(Map<String, dynamic> json) {
    return SearchCatalog(
      composers: (json['composers'] as List<dynamic>?)?.cast<String>() ?? [],
      works: (json['works'] as List<dynamic>?)?.cast<String>() ?? [],
      venues: (json['venues'] as List<dynamic>?)
              ?.map((v) => VenueRef.fromJson(v as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class VenueRef {
  final String id;
  final String name;

  VenueRef({required this.id, required this.name});

  factory VenueRef.fromJson(Map<String, dynamic> json) {
    return VenueRef(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
    );
  }
}

class VenueGroup {
  final String venueId;
  final String venueName;
  final String venueConfig;
  final List<EventItem> events;

  VenueGroup({
    required this.venueId,
    required this.venueName,
    required this.venueConfig,
    required this.events,
  });

  factory VenueGroup.fromJson(Map<String, dynamic> json) {
    final eventsRaw = json['events'] as List<dynamic>? ?? [];
    return VenueGroup(
      venueId: json['venue_id'] as String? ?? '',
      venueName: json['venue_name'] as String? ?? '',
      venueConfig: json['venue_config'] as String? ?? '',
      events: eventsRaw
          .map((e) => EventItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class EventItem {
  final String name;
  final String time;
  final List<String> works;
  final String? url;
  final String venueConfig;

  EventItem({
    required this.name,
    required this.time,
    required this.works,
    this.url,
    required this.venueConfig,
  });

  factory EventItem.fromJson(Map<String, dynamic> json) {
    final worksRaw = json['works'] as List<dynamic>? ?? [];
    return EventItem(
      name: json['name'] as String? ?? '',
      time: json['time'] as String? ?? '12:00',
      works: worksRaw.map((e) => e.toString()).toList(),
      url: json['url'] as String?,
      venueConfig: json['venue_config'] as String? ?? '',
    );
  }
}

/// Ответ /api/brightdata/event-detail
class EventDetailResponse {
  final bool success;
  final Map<String, dynamic>? detail;
  final String? error;

  EventDetailResponse({
    required this.success,
    this.detail,
    this.error,
  });

  factory EventDetailResponse.fromJson(Map<String, dynamic> json) {
    return EventDetailResponse(
      success: json['success'] as bool? ?? false,
      detail: json['detail'] as Map<String, dynamic>?,
      error: json['error'] as String?,
    );
  }
}
