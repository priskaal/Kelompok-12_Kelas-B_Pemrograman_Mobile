import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'features/auth/data/firebase_auth_repository.dart';
import 'features/notifications/data/firestore_notification_repository.dart';
import 'features/reports/data/firestore_report_repository.dart';
import 'firebase_options.dart';

/// Production/release entrypoint backed by real Firebase Authentication and Cloud Firestore.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    FixCampusApp(
      authRepository: FirebaseAuthRepository(),
      reportRepository: FirestoreReportRepository(),
      notificationRepository: FirestoreNotificationRepository(),
      isMockMode: false,
    ),
  );
}
