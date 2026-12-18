import 'package:flutter/material.dart';

import 'data/cv_database.dart';
import 'data/drift_cv_repository.dart';
import 'domain/cv_repository.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(CvApp(database: CvDatabase()));
}

class CvApp extends StatefulWidget {
  const CvApp({super.key, required this.database});

  final CvDatabase database;

  @override
  State<CvApp> createState() => _CvAppState();
}

class _CvAppState extends State<CvApp> {
  late final CvRepository _repository = DriftCvRepository(widget.database);

  @override
  void dispose() {
    widget.database.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF2F6FED),
    ).copyWith(surface: Colors.white);

    return MaterialApp(
      title: 'CV Résumé',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: scheme,
        scaffoldBackgroundColor: const Color(0xFFF4F6FB),
        snackBarTheme: const SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
        ),
      ),
      home: HomeScreen(repository: _repository),
    );
  }
}
