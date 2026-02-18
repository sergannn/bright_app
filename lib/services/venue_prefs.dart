import 'package:shared_preferences/shared_preferences.dart';

/// ID площадок, которые всегда показываются в чипах (как на сайте).
const List<String> kMainVenueIds = ['capella', 'mariinsky', 'philharmonia'];

const String _keyExtraVenueIds = 'brightdata_extra_venue_ids';

/// Загружает список ID дополнительных площадок, которые пользователь добавил в чипы.
Future<List<String>> getExtraVenueIds() async {
  final prefs = await SharedPreferences.getInstance();
  final list = prefs.getStringList(_keyExtraVenueIds);
  return list ?? [];
}

/// Сохраняет список ID дополнительных площадок.
Future<void> setExtraVenueIds(List<String> ids) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setStringList(_keyExtraVenueIds, ids);
}
