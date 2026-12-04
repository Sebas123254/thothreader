import 'package:flutter/foundation.dart';

bool shouldUseVosk({
  required TargetPlatform platform,
  required bool isWeb,
  required bool useVoskOnAndroid,
}) => !isWeb && useVoskOnAndroid && platform == TargetPlatform.android;
