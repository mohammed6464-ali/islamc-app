import 'dart:io';

import 'package:flutter/foundation.dart';

/// Central AdMob configuration.
///
/// Before release, paste the real IDs from the AdMob console
/// (التطبيقات ← الوحدات الإعلانية) into [releaseAppId] and
/// [releaseBannerAdUnitId], and set the corresponding App IDs in
/// `android/app/src/main/AndroidManifest.xml` and `ios/Runner/Info.plist`.
class AdConfig {
  const AdConfig._();

  /// Google Mobile Ads only exists on Android and iOS; this repo also builds
  /// for web and desktop.
  static bool get isSupported =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  static bool get _isIOS => !kIsWeb && Platform.isIOS;

  /// Real AdMob IDs (from the AdMob console). These are not secrets — they
  /// ship in the app binary.
  static const String releaseAppId = 'ca-app-pub-9334669534536657~3820501441';
  static const String releaseBannerAdUnitId =
      'ca-app-pub-9334669534536657/2100050659';

  // Google's official AdMob test IDs (safe for development).
  static const String testAppId = 'ca-app-pub-3940256099942544~3347511713';
  static const String testBannerAdUnitId =
      'ca-app-pub-3940256099942544/6300978111';
  static const String iosTestAppId = 'ca-app-pub-3940256099942544~1458002511';
  static const String iosTestBannerAdUnitId =
      'ca-app-pub-3940256099942544/2435281174';

  static String get appId {
    if (kDebugMode) {
      return _isIOS ? iosTestAppId : testAppId;
    }
    return releaseAppId;
  }

  /// Never serve production ads in debug builds — that counts as invalid
  /// traffic and can get the AdMob account suspended.
  static String get bannerAdUnitId {
    if (kDebugMode) {
      return _isIOS ? iosTestBannerAdUnitId : testBannerAdUnitId;
    }
    return releaseBannerAdUnitId;
  }
}
