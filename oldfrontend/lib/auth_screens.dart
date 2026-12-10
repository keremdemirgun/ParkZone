import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'home_screen.dart';

// ==========================================
// 1. EKRAN: AÇILIŞ EKRANI
// ==========================================
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  int _step = 1;
  Timer? _dots;

  @override
  void initState() {
    super.initState();
    _dots = Timer.periodic(const Duration(milliseconds: 900), (_) {
      if (mounted && _step < 3) setState(() => _step++);
    });
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const WelcomeAuthScreen()),
        );
      }
    });
  }

  @override
  void dispose() {
    _dots?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A36D9),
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
                "ParkZone",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "Park yerini kaydet, sürücüye ulaş.",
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
        border: Border.all(color: Colors.white.withValues(alpha: 0.08), width: 1.2),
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

// ==========================================
// 2. EKRAN: GİRİŞ YAP / KAYIT OL KARŞILAMA EKRANI
// ==========================================
class WelcomeAuthScreen extends StatelessWidget {
  const WelcomeAuthScreen({super.key});

  void _soon(BuildContext c, String n) => ScaffoldMessenger.of(c)
      .showSnackBar(SnackBar(content: Text('$n ile giriş henüz bağlı değil.')));

  Widget _socialButton(BuildContext context, bool apple) {
    return Expanded(
      child: SizedBox(
        height: 46,
        child: OutlinedButton(
          onPressed: () => _soon(context, apple ? 'Apple' : 'Google'),
          style: OutlinedButton.styleFrom(
            backgroundColor: Pz.cardOf(context),
            foregroundColor: Pz.textOf(context),
            side: BorderSide(color: Pz.lineOf(context)),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          ),
          child: SocialLabel(apple: apple),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final dark = isDark(context);
    final sub = Pz.subOf(context);
    final link = dark ? const Color(0xFF6EA0FF) : Pz.blue;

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
                                  border: Border.all(color: Colors.white, width: 2.5),
                                ),
                                child: const ParkZoneLogo(size: 42, borderRadius: 11.5),
                              ),
                              const SizedBox(width: 10),
                              const Text(
                                "ParkZone",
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
                            "Aracın nerede?",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 27,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            "Kaydet, bul, ulaş.",
                            style: TextStyle(
                              color: Color(0xFFF7BC28),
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
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Hoşgeldin",
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Pz.textOf(context),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "Devam etmek için giriş yap ya da hesap oluştur.",
                        style: TextStyle(fontSize: 13.5, color: sub),
                      ),
                      const SizedBox(height: 20),
                      PzButton(
                        text: "Giriş yap",
                        onTap: () => go(context, const LoginScreen()),
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: Text(
                          "Hesabın yok mu?",
                          style: TextStyle(fontSize: 12.5, color: sub),
                        ),
                      ),
                      const SizedBox(height: 10),
                      PzButton(
                        text: "Kayıt ol",
                        outline: true,
                        onTap: () => go(context, const RegisterScreen()),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(child: Divider(color: Pz.lineOf(context), thickness: 1)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14.0),
                            child: Text(
                              "veya",
                              style: TextStyle(fontSize: 12.5, color: sub),
                            ),
                          ),
                          Expanded(child: Divider(color: Pz.lineOf(context), thickness: 1)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _socialButton(context, true),
                          const SizedBox(width: 12),
                          _socialButton(context, false),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Center(
                        child: RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            style: TextStyle(fontSize: 11.5, color: sub, height: 1.4),
                            children: [
                              const TextSpan(text: "Devam ederek "),
                              TextSpan(
                                text: "Kullanım Koşulları",
                                style: TextStyle(color: link, fontWeight: FontWeight.bold),
                              ),
                              const TextSpan(text: "'nı ve\n"),
                              TextSpan(
                                text: "Gizlilik Politikası",
                                style: TextStyle(color: link, fontWeight: FontWeight.bold),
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
        border: Border.all(color: Colors.white.withValues(alpha: 0.1), width: 1.2),
      ),
    );
  }
}

class SlantedBottomClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height);
    path.lineTo(size.width, size.height - 42);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

// ========================================================
// LOGOYU ÇİZEN ÖZEL WIDGET
// ========================================================
class ParkZoneLogo extends StatelessWidget {
  final double size;
  final double borderRadius;
  final bool showBackground;

  const ParkZoneLogo({
    super.key,
    this.size = 120,
    this.borderRadius = 24,
    this.showBackground = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: showBackground
          ? BoxDecoration(
        color: const Color(0xFF0A36D9),
        borderRadius: BorderRadius.circular(borderRadius),
      )
          : null,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(showBackground ? borderRadius : 0),
        child: CustomPaint(
          size: Size(size, size),
          painter: _ExactLogoPainter(),
        ),
      ),
    );
  }
}

class _ExactLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 200.0;
    canvas.save();
    canvas.scale(scale, scale);

    final outerOvalRect = Rect.fromCenter(center: const Offset(100, 166), width: 166, height: 34);
    final innerOvalRect = Rect.fromCenter(center: const Offset(100, 166), width: 110, height: 20);

    final baseFillPaint = Paint()
      ..color = const Color(0xFF062AC8)
      ..style = PaintingStyle.fill;
    canvas.drawOval(outerOvalRect, baseFillPaint);

    final outerStrokePaint = Paint()
      ..color = const Color(0xFF386BF6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2;
    canvas.drawOval(outerOvalRect, outerStrokePaint);

    final innerStrokePaint = Paint()
      ..color = const Color(0xFF8AB4FF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.6;
    canvas.drawOval(innerOvalRect, innerStrokePaint);

    final pinPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    const pinCenter = Offset(100, 58);
    const pinRadius = 39.0;

    final pinPath = Path()
      ..moveTo(100, 126)
      ..lineTo(66.2, 77.5)
      ..arcTo(
        Rect.fromCircle(center: pinCenter, radius: pinRadius),
        2.618,
        4.1888,
        false,
      )
      ..close();
    canvas.drawPath(pinPath, pinPaint);

    final innerPinPaint = Paint()..color = const Color(0xFF0535E8);
    canvas.drawCircle(pinCenter, 23.5, innerPinPaint);

    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'P',
        style: TextStyle(
          color: Color(0xFFF7BC28),
          fontSize: 32,
          fontWeight: FontWeight.w900,
          fontFamily: 'Roboto',
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(pinCenter.dx - textPainter.width / 2, pinCenter.dy - textPainter.height / 2),
    );

    final carPaint = Paint()
      ..color = const Color(0xFFFF5A4F)
      ..style = PaintingStyle.fill;

    final roofPath = Path()
      ..moveTo(74, 140)
      ..lineTo(84, 125)
      ..lineTo(116, 125)
      ..lineTo(126, 140)
      ..close();
    canvas.drawPath(roofPath, carPaint);

    final windowPaint = Paint()
      ..color = const Color(0xFFC7DEFF)
      ..style = PaintingStyle.fill;

    final leftWindow = Path()
      ..moveTo(79.5, 139)
      ..lineTo(86.5, 128.5)
      ..lineTo(98, 128.5)
      ..lineTo(98, 139)
      ..close();
    canvas.drawPath(leftWindow, windowPaint);

    final rightWindow = Path()
      ..moveTo(102, 139)
      ..lineTo(102, 128.5)
      ..lineTo(113.5, 128.5)
      ..lineTo(120.5, 139)
      ..close();
    canvas.drawPath(rightWindow, windowPaint);

    final bodyRRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: const Offset(100, 148), width: 72, height: 19),
      const Radius.circular(9.5),
    );
    canvas.drawRRect(bodyRRect, carPaint);

    final tirePaint = Paint()..color = const Color(0xFF031766);
    final rimPaint = Paint()..color = Colors.white;

    canvas.drawCircle(const Offset(80, 158), 9.5, tirePaint);
    canvas.drawCircle(const Offset(80, 158), 3.8, rimPaint);

    canvas.drawCircle(const Offset(120, 158), 9.5, tirePaint);
    canvas.drawCircle(const Offset(120, 158), 3.8, rimPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ==========================================
// ORTAK PARÇALAR
// ==========================================
bool isDark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;

class Pz {
  static const blue = Color(0xFF0A36D9);
  static const navy = Color(0xFF0F172A);
  static const gray = Color(0xFF64748B);
  static const line = Color(0xFFE2E8F0);
  static const bg = Color(0xFFF8FAFC);
  static const err = Color(0xFFD93025);

  static const darkBg = Color(0xFF0B0F19);
  static const darkCard = Color(0xFF1E293B);
  static const darkLine = Color(0xFF334155);
  static const darkGray = Color(0xFF94A3B8);

  static Color bgOf(BuildContext c) => isDark(c) ? darkBg : bg;
  static Color cardOf(BuildContext c) => isDark(c) ? darkCard : Colors.white;
  static Color lineOf(BuildContext c) => isDark(c) ? darkLine : line;
  static Color textOf(BuildContext c) => isDark(c) ? Colors.white : navy;
  static Color subOf(BuildContext c) => isDark(c) ? darkGray : gray;
}

bool isEmail(String v) => RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v.trim());
bool isPhone(String v) {
  final d = v.replaceAll(RegExp(r'\D'), '');
  return d.length == 10 || (d.length == 11 && d.startsWith('0'));
}
bool isPlate(String v) =>
    RegExp(r'^(0[1-9]|[1-7]\d|8[01])\s?[A-Z]{1,3}\s?\d{2,4}$').hasMatch(v.trim().toUpperCase());

class UpperCaseFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue o, TextEditingValue n) =>
      n.copyWith(text: n.text.toUpperCase());
}

void go(BuildContext c, Widget w) => Navigator.of(c).push(MaterialPageRoute(builder: (_) => w));

class GoogleG extends StatelessWidget {
  final double size;
  const GoogleG({super.key, this.size = 22});
  @override
  Widget build(BuildContext context) =>
      SizedBox(width: size, height: size, child: CustomPaint(painter: _GPainter()));
}

class _GPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 48, size.height / 48);
    canvas.drawPath(Path()..moveTo(24, 9.5)..cubicTo(27.54, 9.5, 30.71, 10.72, 33.21, 13.1)..lineTo(40.06, 6.25)..cubicTo(35.9, 2.38, 30.47, 0, 24, 0)..cubicTo(14.62, 0, 6.51, 5.38, 2.56, 13.22)..lineTo(10.54, 19.41)..cubicTo(12.43, 13.72, 17.74, 9.5, 24, 9.5)..close(), Paint()..color = const Color(0xFFEA4335));
    canvas.drawPath(Path()..moveTo(46.98, 24.55)..cubicTo(46.98, 22.98, 46.83, 21.46, 46.6, 20)..lineTo(24, 20)..lineTo(24, 29.02)..lineTo(36.94, 29.02)..cubicTo(36.36, 31.98, 34.68, 34.5, 32.16, 36.2)..lineTo(39.89, 42.2)..cubicTo(44.4, 38.02, 46.98, 31.84, 46.98, 24.55)..close(), Paint()..color = const Color(0xFF4285F4));
    canvas.drawPath(Path()..moveTo(10.53, 28.59)..cubicTo(10.05, 27.14, 9.77, 25.6, 9.77, 24)..cubicTo(9.77, 22.4, 10.04, 20.86, 10.53, 19.41)..lineTo(2.55, 13.22)..cubicTo(0.92, 16.46, 0, 20.12, 0, 24)..cubicTo(0, 27.88, 0.92, 31.54, 2.56, 34.78)..lineTo(10.53, 28.59)..close(), Paint()..color = const Color(0xFFFBBC05));
    canvas.drawPath(Path()..moveTo(24, 48)..cubicTo(30.48, 48, 35.93, 45.87, 39.89, 42.19)..lineTo(32.16, 36.19)..cubicTo(30.01, 37.64, 27.24, 38.49, 24, 38.49)..cubicTo(17.74, 38.49, 12.43, 34.27, 10.53, 28.58)..lineTo(2.55, 34.77)..cubicTo(6.51, 42.62, 14.62, 48, 24, 48)..close(), Paint()..color = const Color(0xFF34A853));
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class SocialLabel extends StatelessWidget {
  final bool apple;
  const SocialLabel({super.key, required this.apple});
  @override
  Widget build(BuildContext context) => Row(mainAxisAlignment: MainAxisAlignment.center, children: [
    apple
        ? Icon(Icons.apple, size: 22, color: isDark(context) ? Colors.white : Colors.black)
        : const GoogleG(size: 18),
    const SizedBox(width: 8),
    Text(apple ? 'Apple ile' : 'Google ile', style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
  ]);
}

class PzButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final bool outline;
  const PzButton({super.key, required this.text, required this.onTap, this.outline = false});
  @override
  Widget build(BuildContext context) {
    const label = TextStyle(fontSize: 16, fontWeight: FontWeight.bold);
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(30));
    final accent = isDark(context) ? const Color(0xFF6EA0FF) : Pz.blue;
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: outline
          ? OutlinedButton(
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
              foregroundColor: accent,
              backgroundColor: Pz.cardOf(context),
              side: BorderSide(color: accent, width: 1.4),
              shape: shape),
          child: Text(text, style: label))
          : ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
              backgroundColor: Pz.blue, foregroundColor: Colors.white, elevation: 0, shape: shape),
          child: Text(text, style: label)),
    );
  }
}

class PzField extends StatefulWidget {
  final String label;
  final IconData icon;
  final TextEditingController controller;
  final String? hint;
  final bool secure;
  final TextInputType? keyboard;
  final TextCapitalization caps;
  final String? Function(String?)? validator;
  final List<TextInputFormatter>? formatters;
  const PzField({
    super.key, required this.label, required this.icon, required this.controller, this.hint,
    this.secure = false, this.keyboard, this.caps = TextCapitalization.none, this.validator, this.formatters,
  });
  @override
  State<PzField> createState() => _PzFieldState();
}

class _PzFieldState extends State<PzField> {
  bool hide = true;
  OutlineInputBorder _b(Color c) =>
      OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: c, width: 1.4));

  @override
  Widget build(BuildContext context) {
    final focus = isDark(context) ? const Color(0xFF4C7BFF) : Pz.blue;
    final line = Pz.lineOf(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(widget.label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Pz.textOf(context))),
        const SizedBox(height: 6),
        TextFormField(
          controller: widget.controller,
          obscureText: widget.secure && hide,
          keyboardType: widget.keyboard,
          textCapitalization: widget.caps,
          inputFormatters: widget.formatters,
          validator: widget.validator,
          autocorrect: false,
          enableSuggestions: !widget.secure,
          style: TextStyle(fontSize: 15, color: Pz.textOf(context)),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: const TextStyle(fontSize: 14, color: Color(0xFF94A3B8)),
            prefixIcon: Icon(widget.icon, size: 20, color: Pz.subOf(context)),
            suffixIcon: widget.secure
                ? IconButton(
                icon: Icon(hide ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    size: 20, color: Pz.subOf(context)),
                onPressed: () => setState(() => hide = !hide))
                : null,
            filled: true,
            fillColor: Pz.cardOf(context),
            contentPadding: const EdgeInsets.symmetric(vertical: 17),
            border: _b(line),
            enabledBorder: _b(line),
            focusedBorder: _b(focus),
            errorBorder: _b(Pz.err),
            focusedErrorBorder: _b(Pz.err),
            errorStyle: const TextStyle(fontSize: 12, color: Pz.err),
          ),
        ),
      ]),
    );
  }
}

class PzPage extends StatelessWidget {
  final String title, sub;
  final VoidCallback? onBack;
  final List<Widget> children;
  const PzPage({super.key, required this.title, required this.sub, this.onBack, required this.children});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Pz.bgOf(context),
    body: SafeArea(
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (onBack != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: InkWell(
                onTap: onBack,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    color: Pz.cardOf(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Pz.lineOf(context)),
                  ),
                  child: Icon(Icons.chevron_left, color: Pz.textOf(context), size: 26),
                ),
              ),
            ),
          Text(title, style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800, color: Pz.textOf(context))),
          const SizedBox(height: 8),
          Text(sub, style: TextStyle(fontSize: 14.5, color: Pz.subOf(context), height: 1.5)),
          const SizedBox(height: 24),
          ...children,
        ]),
      ),
    ),
  );
}

// ==========================================
// 3. EKRAN: GİRİŞ YAP
// ==========================================
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _id = TextEditingController();
  final _pw = TextEditingController();

  @override
  void dispose() {
    _id.dispose();
    _pw.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const HomeScreen()), (r) => false);
  }

  @override
  Widget build(BuildContext context) => PzPage(
    title: 'Tekrar hoşgeldin',
    sub: 'Telefon numaranı ya da e-posta adresini ve şifreni gir, kaldığın yerden devam et.',
    onBack: () => Navigator.pop(context),
    children: [
      Form(
        key: _form,
        child: Column(children: [
          PzField(
            label: 'Telefon veya e-posta', icon: Icons.person_outline, controller: _id,
            hint: '5XX XXX XX XX ya da ornek@mail.com', keyboard: TextInputType.emailAddress,
            validator: (v) => (isEmail(v ?? '') || isPhone(v ?? '')) ? null : 'Geçerli bir telefon numarası veya e-posta gir.',
          ),
          PzField(
            label: 'Şifre', icon: Icons.lock_outline, controller: _pw, hint: 'Şifren', secure: true,
            validator: (v) => (v ?? '').length >= 8 ? null : 'Şifren en az 8 karakter olmalı.',
          ),
        ]),
      ),
      Align(
        alignment: Alignment.centerRight,
        child: TextButton(
          onPressed: () => go(context, const ForgotScreen()),
          child: const Text('Şifremi unuttum', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Pz.blue)),
        ),
      ),
      const SizedBox(height: 10),
      PzButton(text: 'Giriş yap', onTap: _submit),
      const SizedBox(height: 22),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text('Hesabın yok mu? ', style: TextStyle(fontSize: 14, color: Pz.subOf(context))),
        GestureDetector(
          onTap: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const RegisterScreen())),
          child: const Text('Kayıt ol', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Pz.blue)),
        ),
      ]),
    ],
  );
}

// ==========================================
// 4. EKRAN: ŞİFREMİ UNUTTUM
// ==========================================
class ForgotScreen extends StatefulWidget {
  const ForgotScreen({super.key});
  @override
  State<ForgotScreen> createState() => _ForgotScreenState();
}

class _ForgotScreenState extends State<ForgotScreen> {
  int step = 1;
  String err = '';
  final id = TextEditingController(), code = TextEditingController(), pw = TextEditingController(), pw2 = TextEditingController();

  @override
  void dispose() {
    id.dispose(); code.dispose(); pw.dispose(); pw2.dispose();
    super.dispose();
  }

  void _sendCode() {
    if (!(isEmail(id.text) || isPhone(id.text))) return setState(() => err = 'Geçerli bir telefon numarası veya e-posta gir.');
    setState(() { err = ''; step = 2; });
  }

  void _verify() {
    if (code.text.length != 6) return setState(() => err = '6 haneli kodu eksiksiz gir.');
    setState(() { err = ''; step = 3; });
  }

  void _save() {
    if (pw.text.length < 8) return setState(() => err = 'Şifren en az 8 karakter olmalı.');
    if (pw.text != pw2.text) return setState(() => err = 'Şifreler birbiriyle aynı değil.');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Şifren güncellendi', style: TextStyle(fontWeight: FontWeight.w800)),
        content: const Text('Yeni şifrenle giriş yapabilirsin.'),
        actions: [
          TextButton(
            onPressed: () { Navigator.pop(context); Navigator.pop(context); },
            child: const Text('Tamam', style: TextStyle(fontWeight: FontWeight.bold, color: Pz.blue)),
          ),
        ],
      ),
    );
  }

  OutlineInputBorder _b(Color c) =>
      OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: c, width: 1.4));

  @override
  Widget build(BuildContext context) {
    final titles = ['', 'Şifreni mi unuttun?', 'Kodu gir', 'Yeni şifre belirle'];
    final subs = [
      '',
      'Sorun değil. Hesabındaki telefon numarasını ya da e-postayı yaz, sana 6 haneli bir kod gönderelim.',
      '${id.text} adresine/numarasına gönderdiğimiz 6 haneli kodu gir.',
      'Güvenliğin için en az 8 karakterli yeni bir şifre seç.',
    ];
    return PzPage(
      title: titles[step],
      sub: subs[step],
      onBack: () => step > 1 ? setState(() { step--; err = ''; }) : Navigator.pop(context),
      children: [
        if (step == 1) ...[
          PzField(label: 'Telefon veya e-posta', icon: Icons.mail_outline, controller: id,
              hint: '5XX XXX XX XX ya da ornek@mail.com', keyboard: TextInputType.emailAddress),
          PzButton(text: 'Kod gönder', onTap: _sendCode),
        ],
        if (step == 2) ...[
          TextField(
            controller: code,
            keyboardType: TextInputType.number,
            maxLength: 6,
            textAlign: TextAlign.center,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: 10, color: Pz.textOf(context)),
            decoration: InputDecoration(
              counterText: '', hintText: '••••••',
              hintStyle: const TextStyle(fontSize: 28, letterSpacing: 10, color: Color(0xFF94A3B8)),
              filled: true, fillColor: Pz.cardOf(context), contentPadding: const EdgeInsets.symmetric(vertical: 18),
              border: _b(Pz.lineOf(context)), enabledBorder: _b(Pz.lineOf(context)), focusedBorder: _b(Pz.blue),
            ),
          ),
          const SizedBox(height: 16),
          PzButton(text: 'Kodu doğrula', onTap: _verify),
          Center(
            child: TextButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kod tekrar gönderildi.'))),
              child: const Text('Kodu tekrar gönder', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Pz.blue)),
            ),
          ),
        ],
        if (step == 3) ...[
          PzField(label: 'Yeni şifre', icon: Icons.lock_outline, controller: pw, hint: 'Yeni şifre', secure: true),
          PzField(label: 'Yeni şifre (tekrar)', icon: Icons.lock_outline, controller: pw2, hint: 'Yeni şifre tekrar', secure: true),
          PzButton(text: 'Şifreyi güncelle', onTap: _save),
        ],
        if (err.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Center(child: Text(err, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: Pz.err))),
          ),
      ],
    );
  }
}

// ==========================================
// 5. EKRAN: KAYIT OL
// ==========================================
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController(), _plate = TextEditingController(), _phone = TextEditingController(),
      _email = TextEditingController(), _pw = TextEditingController();
  bool _consent = false, _consentErr = false;

  @override
  void dispose() {
    for (final c in [_name, _plate, _phone, _email, _pw]) { c.dispose(); }
    super.dispose();
  }

  Future<void> _openKvkk() async {
    final ok = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const LegalScreen(kind: LegalKind.kvkk)),
    );
    if (!mounted) return;
    setState(() {
      _consent = ok == true;
      if (_consent) _consentErr = false;
    });
  }

  void _toggleConsent() {
    if (_consent) {
      setState(() => _consent = false);
    } else {
      _openKvkk();
    }
  }

  void _submit() {
    final ok = _form.currentState!.validate();
    setState(() => _consentErr = !_consent);
    if (!ok || !_consent) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => HomeScreen(userPlate: _plate.text.trim()),
      ),
          (r) => false,
    );
  }

  @override
  Widget build(BuildContext context) => PzPage(
    title: 'Hesabını oluştur',
    sub: 'Birkaç bilgi yeterli. Plakan sayesinde biri aracının önünü kapatırsa sana saniyeler içinde ulaşabilir.',
    onBack: () => Navigator.pop(context),
    children: [
      Form(
        key: _form,
        child: Column(children: [
          PzField(label: 'Ad soyad', icon: Icons.person_outline, controller: _name, hint: 'Ad Soyad', caps: TextCapitalization.words,
              validator: (v) => (v ?? '').trim().split(RegExp(r'\s+')).length >= 2 ? null : 'Adını ve soyadını yaz.'),
          PzField(label: 'Plaka no', icon: Icons.directions_car_outlined, controller: _plate, hint: '34 ABC 123',
              caps: TextCapitalization.characters, formatters: [UpperCaseFormatter()],
              validator: (v) => isPlate(v ?? '') ? null : 'Geçerli bir plaka gir. Örn: 34 ABC 123'),
          PzField(label: 'Telefon no', icon: Icons.call_outlined, controller: _phone, hint: '5XX XXX XX XX', keyboard: TextInputType.phone,
              formatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]'))],
              validator: (v) => isPhone(v ?? '') ? null : 'Geçerli bir telefon numarası gir.'),
          PzField(label: 'E-posta', icon: Icons.mail_outline, controller: _email, hint: 'ornek@mail.com', keyboard: TextInputType.emailAddress,
              validator: (v) => isEmail(v ?? '') ? null : 'Geçerli bir e-posta adresi gir.'),
          PzField(label: 'Şifre', icon: Icons.lock_outline, controller: _pw, hint: 'En az 8 karakter', secure: true,
              validator: (v) => (v ?? '').length >= 8 ? null : 'Şifren en az 8 karakter olmalı.'),
        ]),
      ),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        InkWell(
          onTap: _toggleConsent,
          child: Icon(_consent ? Icons.check_box : Icons.check_box_outline_blank, size: 26, color: _consent ? Pz.blue : Pz.subOf(context)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            GestureDetector(
              onTap: _openKvkk,
              child: Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Text.rich(TextSpan(style: TextStyle(fontSize: 13, color: Pz.subOf(context), height: 1.5), children: const [
                  TextSpan(text: 'KVKK Aydınlatma Metni', style: TextStyle(fontWeight: FontWeight.w700, color: Pz.blue, decoration: TextDecoration.underline)),
                  TextSpan(text: "'ni okudum, anladım ve onaylıyorum."),
                ])),
              ),
            ),
            const SizedBox(height: 6),
            Wrap(children: [
              GestureDetector(
                onTap: () => go(context, const LegalScreen(kind: LegalKind.privacy)),
                child: const Text('Gizlilik Politikası', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Pz.blue)),
              ),
              Text('   •   ', style: TextStyle(fontSize: 12.5, color: Pz.subOf(context))),
              GestureDetector(
                onTap: () => go(context, const LegalScreen(kind: LegalKind.terms)),
                child: const Text('Kullanım Koşulları', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Pz.blue)),
              ),
            ]),
          ]),
        ),
      ]),
      if (_consentErr)
        const Padding(
          padding: EdgeInsets.only(top: 6),
          child: Text('Devam etmek için KVKK Aydınlatma Metni\'ni okuyup onaylamalısın.', style: TextStyle(fontSize: 12, color: Pz.err)),
        ),
      const SizedBox(height: 20),
      PzButton(text: 'Hesap oluştur', onTap: _submit),
      const SizedBox(height: 22),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text('Zaten hesabın var mı? ', style: TextStyle(fontSize: 14, color: Pz.subOf(context))),
        GestureDetector(
          onTap: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen())),
          child: const Text('Giriş yap', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Pz.blue)),
        ),
      ]),
    ],
  );
}

// ==========================================
// 6. EKRAN: HUKUKİ METİNLER (KVKK / GİZLİLİK / KULLANIM KOŞULLARI)
// ==========================================
enum LegalKind { kvkk, privacy, terms }

class _LegalSection {
  final String title;
  final String body;
  const _LegalSection(this.title, this.body);
}

const String kLegalDate = 'Yürürlük tarihi: [10.11.2026]';

const List<_LegalSection> _kvkkText = [
  _LegalSection('1. Veri Sorumlusu', '''
6698 sayılı Kişisel Verilerin Korunması Kanunu ("KVKK") uyarınca kişisel verileriniz; veri sorumlusu sıfatıyla [ParkZone] ("ParkZone") tarafından aşağıda açıklanan kapsamda işlenebilecektir.

Adres: [Akçaburgaz Mahallesi, Hadımköy İstanbul Cd. No:2/A Esenyurt / İstanbul]
E-posta: [kvkk@ParkZone.com]
KEP: [KEP Adresi]'''),
  _LegalSection('2. İşlenen Kişisel Veriler', '''
• Kimlik bilgileri: ad, soyad
• İletişim bilgileri: telefon numarası, e-posta adresi
• Araç bilgileri: plaka
• Konum bilgileri: kaydettiğiniz park yeri ve izin vermeniz halinde anlık konumunuz
• İşlem güvenliği bilgileri: şifre (şifrelenmiş olarak), IP adresi, cihaz ve oturum bilgileri
• İletişim kayıtları: uygulama içi mesajlar, arama ve bildirim kayıtları
• Görsel veriler: plaka okutma özelliğini kullanmanız halinde çekilen fotoğraf'''),
  _LegalSection('3. Kişisel Verilerin İşlenme Amaçları', '''
• Üyelik hesabınızın oluşturulması ve yönetilmesi
• Park yerinizin kaydedilmesi ve size gösterilmesi
• Plaka üzerinden aracın sahibine uygulama içi mesaj, arama ve bildirim ile ulaşılmasının sağlanması
• Doğrulama kodlarının ve hizmetle ilgili bilgilendirmelerin iletilmesi
• Hesap güvenliğinin sağlanması, kötüye kullanım ve dolandırıcılığın önlenmesi
• Destek taleplerinin yanıtlanması
• Hukuki yükümlülüklerin yerine getirilmesi'''),
  _LegalSection('4. Hukuki Sebepler', '''
Kişisel verileriniz KVKK'nın 5. maddesinin 2. fıkrası uyarınca; (c) bir sözleşmenin kurulması veya ifasıyla doğrudan ilgili olması, (ç) veri sorumlusunun hukuki yükümlülüğünü yerine getirebilmesi için zorunlu olması ve (f) ilgili kişinin temel hak ve özgürlüklerine zarar vermemek kaydıyla veri sorumlusunun meşru menfaatleri için veri işlenmesinin zorunlu olması hukuki sebeplerine dayanılarak işlenir.

Anlık konum gibi açık rıza gerektiren işlemler için ayrıca izniniz alınır. Bu izni dilediğiniz zaman cihaz ayarlarınızdan geri çekebilirsiniz.'''),
  _LegalSection('5. Kişisel Verilerin Aktarılması', '''
Kişisel verileriniz; hizmetin sunulması için gerekli olan ölçüde barındırma ve bulut hizmeti, SMS ve e-posta gönderimi, bildirim ve harita hizmeti sağlayıcılarına ve hukuken yetkili kamu kurum ve kuruluşlarına, KVKK'nın 8. ve 9. maddelerine uygun olarak aktarılabilir. Hizmet sağlayıcıların yurt dışında bulunması halinde aktarım, KVKK'nın 9. maddesindeki şartlara uygun olarak yapılır.

Telefon numaranız ve e-posta adresiniz diğer kullanıcılarla paylaşılmaz. Kullanıcılar birbirleriyle yalnızca uygulama üzerinden iletişim kurar.'''),
  _LegalSection('6. Toplama Yöntemi', '''
Kişisel verileriniz; kayıt ve profil formları, uygulama içi kullanımınız ve cihaz izinleri aracılığıyla, otomatik veya kısmen otomatik yollarla, elektronik ortamda toplanır.'''),
  _LegalSection('7. Saklama Süresi', '''
Kişisel verileriniz, işlenme amacının gerektirdiği süre boyunca ve ilgili mevzuatta öngörülen zamanaşımı ve saklama süreleri kadar saklanır. Hesabınızı sildiğinizde, yasal saklama yükümlülüğü bulunanlar hariç verileriniz silinir, yok edilir veya anonim hale getirilir.'''),
  _LegalSection('8. KVKK Madde 11 Kapsamındaki Haklarınız', '''
Veri sahibi olarak şu haklara sahipsiniz:
• Kişisel verilerinizin işlenip işlenmediğini öğrenme
• İşlenmişse buna ilişkin bilgi talep etme
• İşlenme amacını ve amacına uygun kullanılıp kullanılmadığını öğrenme
• Yurt içinde veya yurt dışında aktarıldığı üçüncü kişileri bilme
• Eksik veya yanlış işlenmişse düzeltilmesini isteme
• KVKK'nın 7. maddesi çerçevesinde silinmesini veya yok edilmesini isteme
• Düzeltme, silme ve yok etme işlemlerinin aktarıldığı üçüncü kişilere bildirilmesini isteme
• İşlenen verilerin münhasıran otomatik sistemlerle analiz edilmesi sonucu aleyhinize bir sonuç çıkmasına itiraz etme
• Kanuna aykırı işlenmesi nedeniyle zarara uğramanız halinde zararın giderilmesini talep etme'''),
  _LegalSection('9. Başvuru Yöntemi', '''
Yukarıdaki haklarınızı kullanmak için taleplerinizi, kimliğinizi tespit edici bilgilerle birlikte yazılı olarak yukarıdaki adrese veya KEP adresine, ya da kayıtlı e-posta adresinizden [kvkk@alanadiniz.com] adresine iletebilirsiniz.

Başvurularınız, talebin niteliğine göre en geç otuz gün içinde ücretsiz olarak sonuçlandırılır. İşlemin ayrıca bir maliyet gerektirmesi halinde Kişisel Verileri Koruma Kurulu tarafından belirlenen tarife uygulanabilir.'''),
];

const List<_LegalSection> _privacyText = [
  _LegalSection('1. Amaç', '''
Bu Gizlilik Politikası, ParkZone uygulamasını kullanırken hangi bilgilerin toplandığını, nasıl kullanıldığını ve nasıl korunduğunu açıklar. Kişisel verilerin işlenmesine ilişkin ayrıntılar KVKK Aydınlatma Metni'nde yer alır.'''),
  _LegalSection('2. Topladığımız Bilgiler', '''
Hesap oluştururken verdiğiniz ad, soyad, telefon, e-posta ve plaka bilgileri; kullanım sırasında oluşan park yeri kayıtları, mesaj ve bildirim kayıtları; cihaz ve oturum bilgileri toplanır. Konum bilgisi yalnızca siz izin verdiğinizde alınır.'''),
  _LegalSection('3. Bilgilerin Kullanımı', '''
Bilgileriniz; hizmetin sunulması, plaka üzerinden sürücüye ulaşılması, hesap güvenliği ve destek taleplerinin yanıtlanması amacıyla kullanılır. Bilgileriniz reklam amacıyla üçüncü kişilere satılmaz.'''),
  _LegalSection('4. Diğer Kullanıcılara Görünürlük', '''
Telefon numaranız ve e-posta adresiniz diğer kullanıcılara gösterilmez. Bir sürücü size ulaşmak istediğinde mesaj veya arama uygulama üzerinden iletilir.'''),
  _LegalSection('5. Güvenlik', '''
Verileriniz makul teknik ve idari önlemlerle korunur. Şifreniz şifrelenmiş olarak saklanır. Yine de internet üzerinden yapılan hiçbir iletimin mutlak güvenli olduğu garanti edilemez; şifrenizi kimseyle paylaşmamanızı öneririz.'''),
  _LegalSection('6. Çocukların Gizliliği', '''
ParkZone, 18 yaşın altındaki kişilere yönelik değildir. 18 yaşın altındaki bir kişiye ait hesap tespit edilirse hesap kapatılabilir.'''),
  _LegalSection('7. Değişiklikler ve İletişim', '''
Bu politika zaman zaman güncellenebilir; önemli değişiklikler uygulama içinde duyurulur. Sorularınız için: [destek@alanadiniz.com]'''),
];

const List<_LegalSection> _termsText = [
  _LegalSection('1. Hizmetin Kapsamı', '''
ParkZone; kullanıcıların park yerlerini kaydetmesine ve plaka üzerinden araç sahibine uygulama içinden mesaj, arama veya bildirim yoluyla ulaşmasına imkan veren bir hizmettir.'''),
  _LegalSection('2. Hesap ve Doğru Bilgi', '''
Hesap oluştururken verdiğiniz bilgilerin doğru ve güncel olması gerekir. Yalnızca size ait veya kullanma hakkınız bulunan aracın plakasını kaydedebilirsiniz. Hesap güvenliğinden siz sorumlusunuz.'''),
  _LegalSection('3. Kullanım Kuralları', '''
• Diğer kullanıcılara hakaret, tehdit, taciz veya istenmeyen mesaj göndermek yasaktır.
• Hizmeti hukuka aykırı amaçlarla veya başkalarının plakasını izinsiz kaydetmek için kullanamazsınız.
• Araç kullanırken uygulamayı kullanmayınız; trafik kurallarına uymak sizin sorumluluğunuzdadır.
• Kurallara aykırı davranan hesaplar uyarılmadan kısıtlanabilir veya kapatılabilir.'''),
  _LegalSection('4. Sorumluluğun Sınırı', '''
ParkZone, kullanıcılar arasındaki iletişimin sonuçlarını, park yerinin doğruluğunu, aracınızın güvenliğini veya bir sürücüden yanıt alınacağını garanti etmez. Hizmet, kesintisiz veya hatasız olacağı taahhüdü olmaksızın "olduğu gibi" sunulur.'''),
  _LegalSection('5. Hesabın Kapatılması', '''
Hesabınızı dilediğiniz zaman Ayarlar bölümünden silebilirsiniz. ParkZone, bu koşulların ihlali halinde hesabınızı kapatma hakkını saklı tutar.'''),
  _LegalSection('6. Değişiklikler ve Uygulanacak Hukuk', '''
Bu koşullar güncellenebilir; güncel hali uygulama içinde yayımlanır. Koşullara Türkiye Cumhuriyeti hukuku uygulanır ve uyuşmazlıklarda [İstanbul] mahkemeleri ve icra daireleri yetkilidir.'''),
];

class LegalScreen extends StatefulWidget {
  final LegalKind kind;
  const LegalScreen({super.key, required this.kind});

  @override
  State<LegalScreen> createState() => _LegalScreenState();
}

class _LegalScreenState extends State<LegalScreen> {
  final ScrollController _sc = ScrollController();
  bool _atEnd = false;
  bool _checked = false;

  /// KVKK metni zorunlu: onaylanmadan bu ekrandan çıkılamaz.
  bool get _mandatory => widget.kind == LegalKind.kvkk;

  String get _title {
    switch (widget.kind) {
      case LegalKind.kvkk:
        return 'KVKK Aydınlatma Metni';
      case LegalKind.privacy:
        return 'Gizlilik Politikası';
      case LegalKind.terms:
        return 'Kullanım Koşulları';
    }
  }

  List<_LegalSection> get _sections {
    switch (widget.kind) {
      case LegalKind.kvkk:
        return _kvkkText;
      case LegalKind.privacy:
        return _privacyText;
      case LegalKind.terms:
        return _termsText;
    }
  }

  @override
  void initState() {
    super.initState();
    _sc.addListener(_checkEnd);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkEnd());
  }

  @override
  void dispose() {
    _sc.dispose();
    super.dispose();
  }

  void _checkEnd() {
    if (!mounted || !_sc.hasClients || _atEnd) return;
    final p = _sc.position;
    if (p.maxScrollExtent <= 24 || p.pixels >= p.maxScrollExtent - 24) {
      setState(() => _atEnd = true);
    }
  }

  void _decline() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Onay vermeden devam edilemez', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
        content: const Text("Hesap oluşturmak için KVKK Aydınlatma Metni'ni okuyup onaylaman gerekiyor. Onay vermek istemezsen karşılama ekranına dönersin."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Metne dön', style: TextStyle(fontWeight: FontWeight.bold, color: Pz.blue)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const WelcomeAuthScreen()),
                    (r) => false,
              );
            },
            child: const Text('Karşılama ekranına dön', style: TextStyle(fontWeight: FontWeight.bold, color: Pz.err)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final page = Scaffold(
      backgroundColor: Pz.bgOf(context),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: Row(
                children: [
                  if (!_mandatory)
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: InkWell(
                        onTap: () => Navigator.pop(context),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Pz.cardOf(context),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Pz.lineOf(context)),
                          ),
                          child: Icon(Icons.chevron_left, color: Pz.textOf(context), size: 26),
                        ),
                      ),
                    ),
                  Expanded(
                    child: Text(
                      _title,
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Pz.textOf(context)),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 6, 24, 12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(kLegalDate, style: TextStyle(fontSize: 12, color: Pz.subOf(context))),
              ),
            ),
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Pz.cardOf(context),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Pz.lineOf(context)),
                ),
                child: Scrollbar(
                  controller: _sc,
                  thumbVisibility: true,
                  child: SingleChildScrollView(
                    controller: _sc,
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final s in _sections) ...[
                          Text(
                            s.title,
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Pz.textOf(context)),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            s.body.trim(),
                            style: TextStyle(fontSize: 13.5, height: 1.55, color: Pz.subOf(context)),
                          ),
                          const SizedBox(height: 18),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (_mandatory)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!_atEnd)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.keyboard_double_arrow_down, size: 18, color: Pz.blue),
                            const SizedBox(width: 6),
                            Text(
                              'Onaylamak için metni sonuna kadar kaydır',
                              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Pz.subOf(context)),
                            ),
                          ],
                        ),
                      ),
                    InkWell(
                      onTap: _atEnd ? () => setState(() => _checked = !_checked) : null,
                      child: Opacity(
                        opacity: _atEnd ? 1 : 0.45,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              _checked ? Icons.check_box : Icons.check_box_outline_blank,
                              size: 26,
                              color: _checked ? Pz.blue : Pz.subOf(context),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 3),
                                child: Text(
                                  "KVKK Aydınlatma Metni'ni okudum, anladım ve onaylıyorum.",
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Pz.textOf(context), height: 1.4),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Opacity(
                      opacity: _checked ? 1 : 0.45,
                      child: PzButton(
                        text: 'Onayla ve devam et',
                        onTap: _checked ? () => Navigator.pop(context, true) : () {},
                      ),
                    ),
                    TextButton(
                      onPressed: _decline,
                      child: Text('Kabul etmiyorum', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: Pz.subOf(context))),
                    ),
                  ],
                ),
              ),
            if (!_mandatory) const SizedBox(height: 12),
          ],
        ),
      ),
    );
    return _mandatory ? PopScope(canPop: false, child: page) : page;
  }
}