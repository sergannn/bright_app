import 'package:flutter/material.dart';

import '../api/brightdata_api.dart';
import '../models/event_models.dart';
import 'event_detail_screen.dart';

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

  @override
  void initState() {
    super.initState();
    _load();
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

  String _formatDateHeader(String dateStr) {
    if (dateStr.length < 10) return dateStr;
    final parts = dateStr.split('-');
    if (parts.length < 3) return dateStr;
    final d = parts[2];
    final m = parts[1];
    final weekdays = ['Вс', 'Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб'];
    try {
      final dt = DateTime.parse(dateStr);
      final w = weekdays[dt.weekday % 7];
      return '$d.$m, $w';
    } catch (_) {
      return '$d.$m';
    }
  }

  int _countTotalEvents(CalendarData data, [String? venueId]) {
    int n = 0;
    for (final groups in data.eventsData.values) {
      for (final g in groups) {
        if (venueId != null && venueId != 'all' && g.venueId != venueId) continue;
        n += g.events.length;
      }
    }
    return n;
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
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Афиша концертов',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (_data != null)
                      Text(
                        'Всего ${_countTotalEvents(_data!, _selectedVenueId == 'all' ? null : _selectedVenueId)}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                  ],
                ),
              ),
              if (_data != null && _data!.searchCatalog.venues.isNotEmpty) ...[
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      _venueChip('Все', 'all'),
                      ..._data!.searchCatalog.venues.map(
                        (v) => _venueChip(v.name, v.id),
                      ),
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
    if (_data == null || _data!.sortedDates.isEmpty) {
      return const Center(
        child: Text(
          'Нет событий',
          style: TextStyle(color: Colors.white70, fontSize: 16),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      color: const Color(0xFF6366f1),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: _data!.sortedDates.length,
        itemBuilder: (context, index) {
          final dateStr = _data!.sortedDates[index];
          final groups = _data!.eventsData[dateStr] ?? [];
          final filtered = _selectedVenueId == 'all'
              ? groups
              : groups.where((g) => g.venueId == _selectedVenueId).toList();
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
