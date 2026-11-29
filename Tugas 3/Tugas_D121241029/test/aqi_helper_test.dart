import 'package:flutter_test/flutter_test.dart';
import 'package:udaradisana/core/utils/aqi_helper.dart';

void main() {
  group('AqiHelper.classify boundaries (T12)', () {
    test('classifies exact US AQI boundary values accurately', () {
      expect(AqiHelper.classify(0), AqiCategory.good);
      expect(AqiHelper.classify(50), AqiCategory.good);
      expect(AqiHelper.classify(51), AqiCategory.moderate);
      expect(AqiHelper.classify(100), AqiCategory.moderate);
      expect(AqiHelper.classify(101), AqiCategory.unhealthyForSensitive);
      expect(AqiHelper.classify(150), AqiCategory.unhealthyForSensitive);
      expect(AqiHelper.classify(151), AqiCategory.unhealthy);
      expect(AqiHelper.classify(200), AqiCategory.unhealthy);
      expect(AqiHelper.classify(201), AqiCategory.veryUnhealthy);
      expect(AqiHelper.classify(300), AqiCategory.veryUnhealthy);
      expect(AqiHelper.classify(301), AqiCategory.hazardous);
      expect(AqiHelper.classify(650), AqiCategory.hazardous);
    });

    test('handles fractional values without misleading boundary rounding', () {
      expect(AqiHelper.classify(50.4), AqiCategory.moderate);
      expect(AqiHelper.formatValue(50.4), '50.4');
      expect(AqiHelper.formatValue(50.0), '50');
    });

    test('clamps only visual gauge to 500 while preserving high AQI', () {
      expect(AqiHelper.clampForGauge(650), 500);
      expect(AqiHelper.clampForGauge(-5), 0);
      expect(AqiHelper.formatValue(650), '650');
    });
  });
}
