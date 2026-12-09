import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'data/datasources/local/favorites_service.dart';
import 'services/notification_service.dart';
import 'services/background_sync_service.dart';
import 'services/admob_service.dart';
import 'services/interstitial_ad_service.dart';
import 'services/rewarded_ad_service.dart';

import 'presentation/screens/splash/splash_screen.dart';

// Global ad services
final interstitialAdService = InterstitialAdService();
final rewardedAdService = RewardedAdService();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final favService = FavoritesService();
  await favService.init();

  if (!kIsWeb) {
    try {
      await Firebase.initializeApp();
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    } catch (e) {
      debugPrint('Firebase init warning: $e');
    }
  }

  runApp(const ProviderScope(child: GoalPulseApp()));

  // Initialize background sync, notifications & ads asynchronously without blocking first frame
  NotificationService().init();
  BackgroundSyncService.init();
  AdMobService().init().then((_) {
    interstitialAdService.loadAd();
    rewardedAdService.loadRewardedAd();
    rewardedAdService.loadRewardedInterstitialAd();
  });
}

class GoalPulseApp extends StatelessWidget {
  const GoalPulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: NotificationService.navigatorKey,
      title: 'GoalPulse',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark, // Default to dark mode
      home: const SplashScreen(),
    );
  }
}
