import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thothreader/core/services/tts_service.dart';

void main() {
  group('speechRateForPlatform', () {
    test('converts Android and iOS multipliers to native speech rate', () {
      const multipliers = [0.5, 0.75, 1.0, 1.25, 1.5];
      const nativeRates = [0.25, 0.375, 0.5, 0.625, 0.75];

      for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
        for (var index = 0; index < multipliers.length; index++) {
          expect(
            speechRateForPlatform(
              multipliers[index],
              isWeb: false,
              platform: platform,
            ),
            nativeRates[index],
          );
        }
      }
    });

    test('limits native rates to the supported minimum and maximum', () {
      expect(
        speechRateForPlatform(
          0.1,
          isWeb: false,
          platform: TargetPlatform.android,
        ),
        0.1,
      );
      expect(
        speechRateForPlatform(3.0, isWeb: false, platform: TargetPlatform.iOS),
        1.0,
      );
    });

    test('keeps the web multiplier unchanged', () {
      expect(
        speechRateForPlatform(
          1.5,
          isWeb: true,
          platform: TargetPlatform.android,
        ),
        1.5,
      );
    });
  });
}
