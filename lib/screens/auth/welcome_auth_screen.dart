import 'package:flutter/material.dart';

import '../../core/theme/pz_theme.dart';
import '../../core/widgets/parkzone_logo.dart';
import '../../core/widgets/pz_widgets.dart';
import 'google_button.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class WelcomeAuthScreen extends StatelessWidget {
  const WelcomeAuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final dark = isDark(context);
    final sub = Pz.subOf(context);
    final link = Pz.linkOf(context);

    return Scaffold(
      backgroundColor: Pz.bgOf(context),
      body: Column(
        children: [
          SizedBox(
            height: screenHeight * 0.53,
            width: double.infinity,
            child: ClipPath(
              clipper: SlantedBottomClipper(),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: dark
                        ? const [Color(0xFF061A66), Color(0xFF0A2BB0)]
                        : const [Color(0xFF0A36D9), Color(0xFF1442E6)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(bottom: 20, child: _buildCircle(200)),
                    Positioned(bottom: -30, child: _buildCircle(300)),
                    Positioned(bottom: -80, child: _buildCircle(400)),
                    SafeArea(
                      bottom: false,
                      child: Column(
                        children: [
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2.5,
                                  ),
                                ),
                                child: const ParkZoneLogo(
                                  size: 42,
                                  borderRadius: 11.5,
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Text(
                                'ParkZone',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'Aracın nerede?',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 27,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Kaydet, bul, ulaş.',
                            style: TextStyle(
                              color: Pz.gold,
                              fontSize: 27,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const Spacer(),
                          const ParkZoneLogo(size: 185, showBackground: false),
                          const SizedBox(height: 28),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24.0,
                    vertical: 8.0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hoş geldiniz!',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Pz.textOf(context),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Devam etmek için giriş yap ya da hesap oluştur.',
                        style: TextStyle(fontSize: 13.5, color: sub),
                      ),
                      const SizedBox(height: 20),
                      PzButton(
                        text: 'Giriş yap',
                        onTap: () => pzPush(context, const LoginScreen()),
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: Text(
                          'Hesabın yok mu?',
                          style: TextStyle(fontSize: 12.5, color: sub),
                        ),
                      ),
                      const SizedBox(height: 10),
                      PzButton(
                        text: 'Kayıt ol',
                        outline: true,
                        onTap: () => pzPush(context, const RegisterScreen()),
                      ),
                      const SizedBox(height: 12),
                      const GoogleButton(),
                      const SizedBox(height: 20),
                      Center(
                        child: RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            style: TextStyle(
                              fontSize: 11.5,
                              color: sub,
                              height: 1.4,
                            ),
                            children: [
                              const TextSpan(text: 'Devam ederek '),
                              TextSpan(
                                text: 'Kullanım Koşulları',
                                style: TextStyle(
                                  color: link,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const TextSpan(text: "'nı ve\n"),
                              TextSpan(
                                text: 'Gizlilik Politikası',
                                style: TextStyle(
                                  color: link,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const TextSpan(text: "'nı kabul etmiş olursun."),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCircle(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
          width: 1.2,
        ),
      ),
    );
  }
}