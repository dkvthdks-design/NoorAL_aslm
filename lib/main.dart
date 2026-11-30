import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:timezone/data/latest.dart' as tzdata;

import 'core/audio_service.dart';
import 'core/database.dart';
import 'core/quran_repository.dart';
import 'screens/home_shell.dart';
import 'themes/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tzdata.initializeTimeZones();

  final defaultSettings = jsonDecode(
    await rootBundle.loadString('assets/data/default-settings.json'),
  ) as Map<String, dynamic>;

  final database = AppDatabase(defaultSettings);
  final audioService = AudioService();
  final quranRepository = QuranRepository();

  runApp(
    NoorApp(
      database: database,
      audioService: audioService,
      quranRepository: quranRepository,
      defaultSettings: defaultSettings,
    ),
  );
}

class NoorApp extends StatefulWidget {
  const NoorApp({
    super.key,
    required this.database,
    required this.audioService,
    required this.quranRepository,
    required this.defaultSettings,
  });

  final AppDatabase database;
  final AudioService audioService;
  final QuranRepository quranRepository;
  final Map<String, dynamic> defaultSettings;

  @override
  State<NoorApp> createState() => _NoorAppState();
}

class _NoorAppState extends State<NoorApp> {
  Map<String, dynamic> _settings = {};
  String _themeId = 'olive';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final settings = await widget.database.readSettings();

    if (!mounted) return;

    setState(() {
      _settings = settings;
      _themeId = settings['themeId'] as String? ?? 'olive';
    });
  }

  Future<void> _changeTheme(String themeId) async {
    final settings = Map<String, dynamic>.from(_settings)
      ..['themeId'] = themeId;

    await widget.database.saveSettings(settings);

    if (!mounted) return;

    setState(() {
      _settings = settings;
      _themeId = themeId;
    });
  }

  @override
  void dispose() {
    widget.audioService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'نور الإسلام',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.fromId(_themeId),
      home: HomeShell(
        database: widget.database,
        audioService: widget.audioService,
        quranRepository: widget.quranRepository,
        themeId: _themeId,
        onThemeChanged: _changeTheme,
      ),
    );
  }
}
