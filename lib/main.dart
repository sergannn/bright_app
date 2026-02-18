import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/events_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF1a1a2e),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const BrightDataApp());
}

class BrightDataApp extends StatelessWidget {
  const BrightDataApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Афиша концертов',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6366f1),
          brightness: Brightness.dark,
          primary: const Color(0xFF6366f1),
        ),
        useMaterial3: true,
      ),
      home: const EventsScreen(),
    );
  }
}
