import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';

/// Explicit local development entrypoint using in-memory mock repositories.
/// Run with: `flutter run -t lib/main_dev.dart`
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  runApp(const FixCampusApp(isMockMode: true));
}
