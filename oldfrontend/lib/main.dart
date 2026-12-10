import 'package:flutter/material.dart';

import 'auth_screens.dart';

/// Gece modu şalteri: Ayarlar'dan değişir, tüm uygulama bunu dinler.
final ValueNotifier<bool> darkNotifier = ValueNotifier<bool>(false);

void main() {
  runApp(const ParkZoneApp());
}

class ParkZoneApp extends StatelessWidget {
  const ParkZoneApp({super.key});

  ThemeData _theme(bool dark) {
    return ThemeData(
      fontFamily: 'Roboto',
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF0A36D9),
        brightness: dark ? Brightness.dark : Brightness.light,
      ),
      scaffoldBackgroundColor: dark ? const Color(0xFF0B0F19) : Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: darkNotifier,
      builder: (context, dark, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'ParkZone',
          theme: _theme(false),
          darkTheme: _theme(true),
          themeMode: dark ? ThemeMode.dark : ThemeMode.light,
          builder: (context, child) {
            final size = MediaQuery.of(context).size;
            // Geniş ekranda (bilgisayar/tarayıcı) telefon çerçevesi içinde göster
            if (size.width > 520) {
              return Scaffold(
                backgroundColor: const Color(0xFF0F172A),
                body: Center(
                  child: Container(
                    width: 400,
                    height: 844,
                    margin: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: dark ? const Color(0xFF0B0F19) : Colors.white,
                      borderRadius: BorderRadius.circular(44),
                      border: Border.all(color: const Color(0xFF334155), width: 10),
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
                          padding: const EdgeInsets.only(top: 24, bottom: 16),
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
          home: const SplashScreen(),
        );
      },
    );
  }
}