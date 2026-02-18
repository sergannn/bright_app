import 'package:flutter/material.dart';

import '../api/brightdata_api.dart';

class EventDetailScreen extends StatefulWidget {
  final String venue;
  final String eventUrl;
  final String eventName;
  final String venueName;

  const EventDetailScreen({
    super.key,
    required this.venue,
    required this.eventUrl,
    required this.eventName,
    required this.venueName,
  });

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  final BrightDataApi _api = BrightDataApi();
  Map<String, dynamic>? _detail;
  bool _loading = true;
  String? _error;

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
    final response = await _api.getEventDetail(
      venue: widget.venue,
      eventUrl: widget.eventUrl,
    );
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (response == null || !response.success) {
        _error = response?.error ?? 'Не удалось загрузить детали';
        _detail = null;
      } else {
        _detail = response.detail;
        _error = null;
      }
    });
  }

  @override
  void dispose() {
    _api.close();
    super.dispose();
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
              AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                title: Text(
                  widget.venueName,
                  style: const TextStyle(color: Colors.white70, fontSize: 16),
                ),
              ),
              Expanded(
                child: _buildBody(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFa5b4fc)),
      );
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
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
        ),
      );
    }
    if (_detail == null) {
      return const SizedBox.shrink();
    }

    final name = _detail!['event_name'] as String? ?? widget.eventName;
    final description = _detail!['description'] as String? ?? '';
    final program = _detail!['program'] as List<dynamic>? ?? [];
    final performers = _detail!['performers'] as List<dynamic>? ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (description.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'О мероприятии',
              style: TextStyle(
                color: Color(0xFFa5b4fc),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              description,
              style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.4),
            ),
          ],
          if (program.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Text(
              'Программа',
              style: TextStyle(
                color: Color(0xFFa5b4fc),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            ...program.map((e) {
              final s = e is String ? e : e.toString();
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  '• $s',
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              );
            }),
          ],
          if (performers.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Text(
              'Исполнители',
              style: TextStyle(
                color: Color(0xFFa5b4fc),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            ...performers.map((e) {
              final s = e is String ? e : e.toString();
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  '• $s',
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}
