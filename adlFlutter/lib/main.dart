import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:grandMastii/core/utils/app_labels.dart';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart';
import 'core/api/services/push_notification_service.dart';
import 'core/localization/localization.dart';
import 'core/routes/route_config.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/app_initialization.dart';
import 'core/utils/app_sizing.dart';
import 'core/connectivity/widgets/global_connectivity_overlay.dart';
import 'features/auth/widgets/force_logout_listener.dart';
import 'features/game/ludo_game/online/provider/online_game_provider.dart';
import 'features/game/ludo_game/online/provider/online_lobby_provider.dart';
import 'features/game/ludo_game/offline/provider/theme_provider.dart';
import 'features/game/ludo_game/ui/provider/profile_provider.dart';
import 'features/game/ludo_game/ui/provider/user_provider.dart';
import 'features/game/services/game_services.dart';
import 'features/game/services/theme_managing_service.dart';
import 'features/voice_party/widgets/global_room_overlay_wrapper.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // try {
  //   await dotenv.load(fileName: ".env");
  // } catch (e) {
  //   debugPrint('No .env file found or failed to load .env — continuing without it.');
  //   debugPrint('dotenv load error: $e');
  // }
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    print("Error here: $e");
  }
  // Register Firebase background message handler
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  final initialized = await AppInitialization.initialize();
  if (!initialized) {
    debugPrint(
      '⚠️ Some services failed to initialize. App may have limited functionality.',
    );
  }
  runApp(ProviderScope(child: const MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final currentLocale = ref.watch(currentLocaleProvider);
    ScreenSize.init(context);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (ctx) => GameThemeService()),
        ChangeNotifierProvider(create: (ctx) => GameController()),
        ChangeNotifierProvider(create: (_) => OnlineGameProvider()),
        ChangeNotifierProvider(create: (_) => OnlineLobbyProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => AssetThemeService()),
      ],
      child: ForceLogoutListener(
        child: GlobalRoomOverlayWrapper(
          child: GlobalConnectivityOverlay(
            child: MaterialApp.router(
              debugShowCheckedModeBanner: false,
              title: Label.appName,
              theme: AppTheme.light(),
              routerConfig: router,
              locale: currentLocale.locale,
              supportedLocales: AppLocale.supportedLocales,
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
