import 'package:flutter/material.dart';

import 'app.dart';
import 'data/repositories/air_quality_repository.dart';
import 'data/services/air_quality_api_service.dart';
import 'data/services/local_storage_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final repository = AirQualityRepository(
    apiService: AirQualityApiService(),
    storageService: LocalStorageService(),
  );

  runApp(UdaraDiSanaApp(repository: repository));
}
