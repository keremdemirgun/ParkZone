import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme/pz_theme.dart';
import 'core/widgets/pz_widgets.dart';
import 'firebase_options.dart';
import 'screens/splash_screen.dart';
import 'state/app_state.dart';

final mesajAnahtari = GlobalKey<ScaffoldMessengerState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase sadece Android için ayarlandı, web'de atlanıyor.
  if (!kIsWeb) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  final state = AppState();
  runApp(ParkZoneApp(state: state));

  if (!kIsWeb) {
    _bildirimKur(state);
  }
}

Future<void> _bildirimKur(AppState state) async {
  try {
    await FirebaseMessaging.instance.requestPermission();

    // Uygulama açıkken gelen bildirimler
    FirebaseMessaging.onMessage.listen((mesaj) async {
      final bildirim = mesaj.notification;
      if (bildirim != null && !state.isDndActiveNow()) {
        mesajAnahtari.currentState?.showSnackBar(
          SnackBar(
            content: Text('${bildirim.title ?? ''}\n${bildirim.body ?? ''}'),
          ),
        );
      }
      // Bildirim listesini yenile
      if (state.isAuthenticated) {
        try {
          await state.refreshNotifications();
        } catch (_) {}
      }
    });
  } catch (e) {
    debugPrint('Bildirim kurulamadı: $e');
  }
}

class ParkZoneApp extends StatelessWidget {
  final AppState state;
  final Widget? home;

  const ParkZoneApp({
    super.key,
    required this.state,
    this.home,
  });

  @override
  Widget build(BuildContext context) {
    return PzScope(
      state: state,
      child: AnimatedBuilder(
        animation: state,
        builder: (context, _) {
          final dark = state.darkMode;
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'ParkZone',
            scaffoldMessengerKey: mesajAnahtari,
            locale: const Locale('tr', 'TR'),
            supportedLocales: const [Locale('tr', 'TR')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: Pz.buildTheme(false),
            darkTheme: Pz.buildTheme(true),
            themeMode: dark ? ThemeMode.dark : ThemeMode.light,
            builder: (context, child) {
              final size = MediaQuery.of(context).size;
              if (size.width > 520) {
                return Scaffold(
                  backgroundColor: Pz.navy,
                  body: Center(
                    child: Container(
                      width: 400,
                      height: 844,
                      margin: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: dark ? Pz.darkBg : Colors.white,
                        borderRadius: BorderRadius.circular(44),
                        border: Border.all(
                          color: Pz.darkLine,
                          width: 10,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.5),
                            blurRadius: 40,
                            offset: const Offset(0, 20),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(34),
                        child: MediaQuery(
                          data: MediaQuery.of(context).copyWith(
                            size: const Size(400, 844),
                            padding:
                            const EdgeInsets.only(top: 24, bottom: 16),
                          ),
                          child: child!,
                        ),
                      ),
                    ),
                  ),
                );
              }
              return child!;
            },
            home: home ?? const SplashScreen(),
          );
        },
      ),
    );
  }
}