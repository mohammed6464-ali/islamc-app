import 'dart:developer' as developer;

import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_config.dart';

/// Thin wrapper so the rest of the app never imports the ads SDK directly.
class AdsService {
  const AdsService._();

  static Future<void> initialize() async {
    if (!AdConfig.isSupported) {
      return;
    }
    try {
      await MobileAds.instance.initialize();
    } catch (error, stackTrace) {
      developer.log(
        'Ads SDK initialization failed: $error',
        name: 'AdsService',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
