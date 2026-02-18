import 'package:flutter/material.dart';

import '../api/brightdata_api.dart';
import '../models/event_models.dart';
import '../services/venue_prefs.dart';
import 'event_detail_screen.dart';
import 'search_sheet.dart';
import 'venues_settings_screen.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final BrightDataApi _api = BrightDataApi();
  CalendarData? _data;
  bool _loading = true;
  String? _error;
  String _selectedVenueId = 'all';

  List<String> _extraVenueIds = [];
  SearchFilters _searchFilters = const SearchFilters();

  @override
  void initState() {
    super.initState();
    _loadExtraVenues();
    _load();
  }

  Future<void> _loadExtraVenues() async {
    final ids = await getExtraVenueIds();
    if (mounted) setState(() => _extraVenueIds = ids);
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final data = await _api.getCalendarData();
    if (!mounted) return;
    setState(() {
      _data = data;
      _loading = false;
      _error = data == null ? 'Не удалось загрузить данные' : null;
    });
  }

  @override
  void dispose() {
    _api.close();
    super.dispose();
  }

  static String _todayIso() {
    final t = DateTime.now();
    return '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';
  }

  List<String> get _datesFromToday {
    if (_data == null) return [];
    final today = _todayIso();
    return _data!.sortedDates.where((d) => d.compareTo(today) >= 0).toList();
  }

  List<VenueRef> get _chipVenues {
    if (_data == null) return [];
    final catalog = _data!.searchCatalog.venues;
    final byId = {for (final v in catalog) v.id: v};
    final result = <VenueRef>[];
    for (final id in kMainVenueIds) {
      final v = byId[id];
      if (v != null) result.add(v);
    }
    for (final id in _extraVenueIds) {
      if (kMainVenueIds.contains(id)) continue;
      final v = byId[id];
      if (v != null) result.add(v);
    }
    return result;
  }

  String _formatDateHeader(String dateStr) {
    if (dateStr.length < 10) return dateStr;
    final parts = dateStr.split('-');
    if (parts.length < 3) return dateStr;
    final d = parts[2];
    final m = parts[1];
    const weekdays = ['Вс', 'Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб'];
    try {
      final dt = DateTime.parse(dateStr);
      final w = weekdays[dt.weekday % 7];
      return '$d.$m, $w';
    } catch (_) {
      return '$d.$m';
    }
  }

  int _countTotalEvents(CalendarData data, [String? venueId]) {
    final allowedKeys = _allowedEventKeys(data);
    int n = 0;
    final dates = data.sortedDates.where((d) => d.compareTo(_todayIso()) >= 0);
    for (final dateStr in dates) {
      final groups = data.eventsData[dateStr] ?? [];
      for (final g in groups) {
        if (venueId != null && venueId != 'all' && g.venueId != venueId) continue;
        for (final e in g.events) {
          if (allowedKeys != null && !allowedKeys.contains(_eventKey(g.venueConfig, e.url))) continue;
          n++;
        }
      }
    }
    return n;
  }

  static String _eventKey(String venueConfig, String? url) {
    final u = (url ?? '').trim().replaceAll(RegExp(r'/+$'), '');
    return '$venueConfig|$u';
  }

  Set<String>? _allowedEventKeys(CalendarData data) {
    if (_searchFilters.isEmpty) return null;
    final comp = _searchFilters.composers;
    final works = _searchFilters.works;
    final venues = _searchFilters.venueIds;
    final noComp = comp.isEmpty;
    final noWork = works.isEmpty;
    final noVenue = venues.isEmpty;

    final keys = <String>{};
    for (final groups in data.eventsData.values) {
      for (final g in groups) {
        final venueOk = noVenue || venues.contains(g.venueId);
        if (!venueOk) continue;
        for (final e in g.events) {
          final workList = e.works;
          bool hasComposer = noComp;
          if (!noComp) {
            for (final w in workList) {
              final part = w.split('|').map((s) => s.trim()).firstOrNull ?? '';
              if (part.isNotEmpty && comp.contains(part)) {
                hasComposer = true;
                break;
              }
            }
          }
          bool hasWork = noWork;
          if (!noWork) {
            hasWork = workList.any((w) => works.contains(w));
          }
          if (hasComposer && hasWork) {
            keys.add(_eventKey(g.venueConfig, e.url));
          }
        }
      }
    }
    return keys.isEmpty ? null : keys;
  }

  bool _eventMatchesSearch(CalendarData data, VenueGroup g, EventItem e, Set<String>? allowedKeys) {
    if (allowedKeys == null) return true;
    return allowedKeys.contains(_eventKey(g.venueConfig, e.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1a1a2e), Color(0xFF16213e)],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Афиша концертов',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.search, color: Colors.white),
                      onPressed: _data == null
                          ? null
                          : () async {
                              final result = await showModalBottomSheet<SearchFilters>(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (ctx) => SearchSheet(
                                  catalog: _data!.searchCatalog,
                                  initialFilters: _searchFilters,
                                ),
                              );
                              if (result != null && mounted) setState(() => _searchFilters = result);
                            },
                    ),
                    IconButton(
                      icon: const Icon(Icons.settings, color: Colors.white),
                      onPressed: _data == null
                          ? null
                          : () async {
                              final result = await Navigator.of(context).push<List<String>>(
                                MaterialPageRoute(
                                  builder: (ctx) => VenuesSettingsScreen(
                                    allVenues: _data!.searchCatalog.venues,
                                    currentExtraIds: _extraVenueIds,
                                  ),
                                ),
                              );
                              if (result != null && mounted) {
                                setState(() => _extraVenueIds = result);
                              }
                            },
                    ),
                  ],
                ),
              ),
              if (_data != null) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
                  child: Row(
                    children: [
                      Text(
                        'Всего ${_countTotalEvents(_data!, _selectedVenueId == 'all' ? null : _selectedVenueId)}',
                        style: const TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                      if (!_searchFilters.isEmpty) ...[
                        const SizedBox(width: 8),
                        Text(
                          'поиск активен',
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12),
                        ),
                      ],
                    ],
                  ),
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      _venueChip('Все', 'all'),
                      ..._chipVenues.map((v) => _venueChip(v.name, v.id)),
                    ],
                  ),
                ),
              ],
              Expanded(
                child: _buildContent(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _venueChip(String label, String id) {
    final selected = _selectedVenueId == id;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => setState(() => _selectedVenueId = id),
        selectedColor: const Color(0xFF6366f1),
        checkmarkColor: Colors.white,
        labelStyle: TextStyle(
          color: selected ? Colors.white : Colors.white70,
          fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
        ),
        backgroundColor: const Color(0x1A6366f1),
        side: BorderSide(
          color: selected ? const Color(0xFF6366f1) : Colors.white24,
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFa5b4fc)),
      );
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.refresh, color: Color(0xFFa5b4fc)),
              label: const Text('Повторить', style: TextStyle(color: Color(0xFFa5b4fc))),
            ),
          ],
        ),
      );
    }
    final dates = _datesFromToday;
    if (_data == null || dates.isEmpty) {
      return const Center(
        child: Text(
          'Нет событий',
          style: TextStyle(color: Colors.white70, fontSize: 16),
        ),
      );
    }

    final allowedKeys = _data != null ? _allowedEventKeys(_data!) : null;

    return RefreshIndicator(
      onRefresh: _load,
      color: const Color(0xFF6366f1),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: dates.length,
        itemBuilder: (context, index) {
          final dateStr = dates[index];
          final groups = _data!.eventsData[dateStr] ?? [];
          var filtered = _selectedVenueId == 'all'
              ? groups
              : groups.where((g) => g.venueId == _selectedVenueId).toList();
          if (allowedKeys != null) {
            filtered = filtered.map((g) {
              final events = g.events.where((e) => _eventMatchesSearch(_data!, g, e, allowedKeys)).toList();
              if (events.isEmpty) return null;
              return VenueGroup(
                venueId: g.venueId,
                venueName: g.venueName,
                venueConfig: g.venueConfig,
                events: events,
              );
            }).whereType<VenueGroup>().toList();
          }
          if (filtered.isEmpty) return const SizedBox.shrink();
          return _DateSection(
            dateHeader: _formatDateHeader(dateStr),
            venueGroups: filtered,
            onEventTap: (item, venueConfig, venueName) {
              if (item.url == null || item.url!.isEmpty) return;
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => EventDetailScreen(
                    venue: venueConfig,
                    eventUrl: item.url!,
                    eventName: item.name,
                    venueName: venueName,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _DateSection extends StatelessWidget {
  final String dateHeader;
  final List<VenueGroup> venueGroups;
  final void Function(EventItem item, String venueConfig, String venueName) onEventTap;

  const _DateSection({
    required this.dateHeader,
    required this.venueGroups,
    required this.onEventTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 8),
          child: Text(
            dateHeader,
            style: const TextStyle(
              color: Color(0xFFa5b4fc),
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        ...venueGroups.map((g) => _VenueBlock(
              venueName: g.venueName,
              events: g.events,
              venueConfig: g.venueConfig,
              onEventTap: (item) => onEventTap(item, g.venueConfig, g.venueName),
            )),
      ],
    );
  }
}

class _VenueBlock extends StatelessWidget {
  final String venueName;
  final List<EventItem> events;
  final String venueConfig;
  final void Function(EventItem) onEventTap;

  const _VenueBlock({
    required this.venueName,
    required this.events,
    required this.venueConfig,
    required this.onEventTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white.withValues(alpha: 0.06),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              venueName,
              style: const TextStyle(
                color: Color(0xFFa5b4fc),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            ...events.map((e) => _EventTile(
                  item: e,
                  onTap: () => onEventTap(e),
                )),
          ],
        ),
      ),
    );
  }
}

class _EventTile extends StatelessWidget {
  final EventItem item;
  final VoidCallback onTap;

  const _EventTile({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final hasUrl = item.url != null && item.url!.isNotEmpty;
    return InkWell(
      onTap: hasUrl ? onTap : null,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 48,
              child: Text(
                item.time,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: TextStyle(
                      color: hasUrl ? Colors.white : Colors.white54,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (item.works.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      item.works.take(3).join(' · '),
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            if (hasUrl)
              const Icon(Icons.chevron_right, color: Colors.white38, size: 22),
          ],
        ),
      ),
    );
  }
}
