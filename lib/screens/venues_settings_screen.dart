import 'package:flutter/material.dart';

import '../models/event_models.dart';
import '../services/venue_prefs.dart';

class VenuesSettingsScreen extends StatefulWidget {
  final List<VenueRef> allVenues;
  final List<String> currentExtraIds;

  const VenuesSettingsScreen({
    super.key,
    required this.allVenues,
    required this.currentExtraIds,
  });

  @override
  State<VenuesSettingsScreen> createState() => _VenuesSettingsScreenState();
}

class _VenuesSettingsScreenState extends State<VenuesSettingsScreen> {
  late Set<String> _selectedExtraIds;

  @override
  void initState() {
    super.initState();
    _selectedExtraIds = Set.from(widget.currentExtraIds);
  }

  List<VenueRef> get _extraVenues {
    return widget.allVenues
        .where((v) => !kMainVenueIds.contains(v.id))
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  Future<void> _save() async {
    await setExtraVenueIds(_selectedExtraIds.toList());
    if (!mounted) return;
    Navigator.of(context).pop(_selectedExtraIds.toList());
  }

  @override
  Widget build(BuildContext context) {
    final extra = _extraVenues;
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
              AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                title: const Text(
                  'Площадки в чипах',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
                actions: [
                  TextButton(
                    onPressed: _save,
                    child: const Text('Готово', style: TextStyle(color: Color(0xFFa5b4fc), fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Text(
                  'Капелла, Мариинский и Филармония всегда отображаются. Ниже — остальные площадки: отметьте, какие ещё показывать в списке чипов на главном экране.',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13, height: 1.35),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: extra.map((v) {
                    final isOn = _selectedExtraIds.contains(v.id);
                    return SwitchListTile(
                      value: isOn,
                      onChanged: (value) {
                        setState(() {
                          if (value) {
                            _selectedExtraIds.add(v.id);
                          } else {
                            _selectedExtraIds.remove(v.id);
                          }
                        });
                      },
                      title: Text(
                        v.name,
                        style: const TextStyle(color: Colors.white, fontSize: 16),
                      ),
                      activeTrackColor: const Color(0xFF6366f1),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
