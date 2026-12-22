import 'dart:async';

import 'package:flutter/material.dart';

import '../core/theme/pz_theme.dart';
import '../core/widgets/parkzone_logo.dart';
import '../core/widgets/pz_widgets.dart';
import 'auth/welcome_auth_screen.dart';
import 'home/home_screen.dart';

class SplashScreen extends StatefulWidget {
  final Duration minDuration;
  const SplashScreen({
    super.key,
    this.minDuration = const Duration(milliseconds: 1800),
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  int _step = 1;
  Timer? _dots;

  @override
  void initState() {
    super.initState();
    _dots = Timer.periodic(const Duration(milliseconds: 550), (_) {
      if (mounted && _step < 3) setState(() => _step++);
    });
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final appState = PzScope.read(context);
    final results = await Future.wait([
      appState.restoreSession(),
      Future.delayed(widget.minDuration),
    ]);
    if (!mounted) return;
    final authenticated = results.first as bool;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
            authenticated ? const HomeScreen() : const WelcomeAuthScreen(),
      ),
    );
  }

  @override
  void dispose() {
    _dots?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Pz.blue,
      body: Stack(
        alignment: Alignment.center,
        children: [
          _buildRadarCircle(220),
          _buildRadarCircle(340),
          _buildRadarCircle(480),
          _buildRadarCircle(640),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: Colors.white, width: 6),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const ParkZoneLogo(size: 115, borderRadius: 26),
              ),
              const SizedBox(height: 28),
              const Text(
                'ParkZone',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Park yerini kaydet, sürücüye ulaş.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 15,
                ),
              ),
            ],
          ),
          Positioned(
            bottom: 45,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildDot(_step >= 1),
                const SizedBox(width: 8),
                _buildDot(_step >= 2),
                const SizedBox(width: 8),
                _buildDot(_step >= 3),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRadarCircle(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.08),
          width: 1.2,
        ),
      ),
    );
  }

  Widget _buildDot(bool isActive) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 7,
      height: 7,
      decoration: BoxDecoration(
        color: isActive ? Colors.white : Colors.white.withValues(alpha: 0.35),
        shape: BoxShape.circle,
      ),
    );
  }
}
