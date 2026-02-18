import 'package:flutter/material.dart';

import '../models/event_models.dart';

/// Нижний лист поиска: композиторы, произведения, площадки.
/// Выбранные фильтры возвращаются в [SearchFilters].
class SearchSheet extends StatefulWidget {
  final SearchCatalog catalog;
  final SearchFilters initialFilters;

  const SearchSheet({
    super.key,
    required this.catalog,
    required this.initialFilters,
  });

  @override
  State<SearchSheet> createState() => _SearchSheetState();
}

class SearchFilters {
  final Set<String> composers;
  final Set<String> works;
  final Set<String> venueIds;

  const SearchFilters({
    this.composers = const {},
    this.works = const {},
    this.venueIds = const {},
  });

  bool get isEmpty =>
      composers.isEmpty && works.isEmpty && venueIds.isEmpty;
}

class _SearchSheetState extends State<SearchSheet> {
  late Set<String> _composers;
  late Set<String> _works;
  late Set<String> _venueIds;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _composers = Set.from(widget.initialFilters.composers);
    _works = Set.from(widget.initialFilters.works);
    _venueIds = Set.from(widget.initialFilters.venueIds);
  }

  List<String> _filter(List<String> list) {
    if (_query.trim().isEmpty) return list;
    final q = _query.trim().toLowerCase();
    return list.where((s) => s.toLowerCase().contains(q)).toList();
  }

  List<VenueRef> _filterVenues(List<VenueRef> list) {
    if (_query.trim().isEmpty) return list;
    final q = _query.trim().toLowerCase();
    return list.where((v) => v.name.toLowerCase().contains(q) || v.id.toLowerCase().contains(q)).toList();
  }

  void _apply() {
    Navigator.of(context).pop(SearchFilters(
      composers: _composers,
      works: _works,
      venueIds: _venueIds,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final comp = _filter(widget.catalog.composers);
    final works = _filter(widget.catalog.works);
    final venues = _filterVenues(widget.catalog.venues);

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: Color(0xFF1a1a2e),
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                const Text(
                  'Поиск по программе',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                if (_composers.isNotEmpty || _works.isNotEmpty || _venueIds.isNotEmpty)
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _composers.clear();
                        _works.clear();
                        _venueIds.clear();
                      });
                    },
                    child: const Text('Сбросить', style: TextStyle(color: Colors.white54)),
                  ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _apply,
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFF6366f1)),
                  child: const Text('Применить'),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Композитор, произведение, площадка...',
                hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.08),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                prefixIcon: Icon(Icons.search, color: Colors.white.withValues(alpha: 0.6)),
              ),
              style: const TextStyle(color: Colors.white),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                if (comp.isNotEmpty) ...[
                  _sectionTitle('Композиторы'),
                  ...comp.map((c) => _checkTile(c, _composers, (v) => setState(() {
                    if (v) {
                      _composers.add(c);
                    } else {
                      _composers.remove(c);
                    }
                  }))),
                  const SizedBox(height: 16),
                ],
                if (works.isNotEmpty) ...[
                  _sectionTitle('Произведения'),
                  ...works.take(50).map((w) {
                    final label = w.contains('|') ? w.split('|').map((s) => s.trim()).join(' — ') : w;
                    return _checkTile(label, _works, (v) => setState(() {
                      if (v) {
                        _works.add(w);
                      } else {
                        _works.remove(w);
                      }
                    }), value: w);
                  }),
                  if (works.length > 50)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text('... и ещё ${works.length - 50}', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                    ),
                  const SizedBox(height: 16),
                ],
                if (venues.isNotEmpty) ...[
                  _sectionTitle('Площадки'),
                  ...venues.map((v) => _checkTile(v.name, _venueIds, (val) => setState(() {
                    if (val) {
                      _venueIds.add(v.id);
                    } else {
                      _venueIds.remove(v.id);
                    }
                  }), value: v.id)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          color: Color(0xFFa5b4fc),
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _checkTile(String label, Set<String> set, void Function(bool) onChanged, {String? value}) {
    final key = value ?? label;
    final checked = set.contains(key);
    return InkWell(
      onTap: () => onChanged(!checked),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(
              checked ? Icons.check_box : Icons.check_box_outline_blank,
              color: checked ? const Color(0xFF6366f1) : const Color(0x99FFFFFF),
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: checked ? Colors.white : Colors.white70,
                  fontSize: 15,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
