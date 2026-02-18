import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/event_models.dart';

class BrightDataApi {
  static const String baseUrl = 'https://music.panfilius.ru/api';

  final http.Client _client = http.Client();

  Future<CalendarData?> getCalendarData() async {
    try {
      final uri = Uri.parse('$baseUrl/brightdata/calendar-data');
      final response = await _client.get(uri);
      if (response.statusCode != 200) return null;
      final json = jsonDecode(response.body) as Map<String, dynamic>?;
      if (json == null) return null;
      return CalendarData.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  Future<EventDetailResponse?> getEventDetail({
    required String venue,
    required String eventUrl,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/brightdata/event-detail').replace(
        queryParameters: <String, String>{
          'venue': venue,
          'event_url': eventUrl,
        },
      );
      final response = await _client.get(uri);
      if (response.statusCode != 200) return null;
      final json = jsonDecode(response.body) as Map<String, dynamic>?;
      if (json == null) return null;
      return EventDetailResponse.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  void close() {
    _client.close();
  }
}
