import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thothreader/presentation/providers/voice_service_platform.dart';

void main() {
  group('shouldUseVosk', () {
    test('web uses speech_to_text even with Android target platform', () {
      expect(
        shouldUseVosk(
          platform: TargetPlatform.android,
          isWeb: true,
          useVoskOnAndroid: true,
        ),
        isFalse,
      );
    });

    test('Android uses Vosk when enabled', () {
      expect(
        shouldUseVosk(
          platform: TargetPlatform.android,
          isWeb: false,
          useVoskOnAndroid: true,
        ),
        isTrue,
      );
    });

    test('Android uses speech_to_text when Vosk is disabled', () {
      expect(
        shouldUseVosk(
          platform: TargetPlatform.android,
          isWeb: false,
          useVoskOnAndroid: false,
        ),
        isFalse,
      );
    });
  });
}
