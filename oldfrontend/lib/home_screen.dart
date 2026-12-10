import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart' hide Path;

import 'settings_screen.dart';

const kBlue = Color(0xFF1F3FE0);
const kDarkBlue = Color(0xFF0A2DB8);
const kBg = Color(0xFFF5F5F8);
const kRed = Color(0xFFFF5A5F);

// TomTom trafik anahtarın (developer.tomtom.com > Keys > API & SDK Keys)
const kTomTomKey = 'xTNQperohHcqvErfkN8jooZlTsokNqma';

bool _dk(BuildContext c) => Theme.of(c).brightness == Brightness.dark;

class HomeScreen extends StatefulWidget {
  /// Kayıt olurken girilen plaka (giriş yapınca boş olabilir)
  final String? userPlate;
  const HomeScreen({super.key, this.userPlate});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MapController _mapController = MapController();
  StreamSubscription<Position>? _positionSub;

  LatLng _current = const LatLng(40.9903, 29.0290); // varsayılan: Kadıköy
  LatLng? _lastGeocoded;
  String _address = 'Konum alınıyor...';
  bool _liveLocation = true;
  bool _traffic = false;

  @override
  void initState() {
    super.initState();
    _initLocation();
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    super.dispose();
  }

  Future<void> _initLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) setState(() => _address = 'Konum servisi kapalı');
      await Geolocator.openLocationSettings();
      return;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      if (mounted) setState(() => _address = 'Konum izni verilmedi');
      return;
    }

    // 1) Son bilinen konumu ANINDA göster
    final last = await Geolocator.getLastKnownPosition();
    if (last != null) _updatePosition(last);

    // 2) Canlı konum takibini hemen başlat
    _positionSub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
      ),
    ).listen(_updatePosition);

    // 3) Taze ve hassas konumu al
    try {
      final fresh = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      _updatePosition(fresh);
    } catch (_) {}
  }

  Future<void> _updatePosition(Position pos) async {
    final latLng = LatLng(pos.latitude, pos.longitude);
    if (!mounted) return;
    setState(() => _current = latLng);

    if (_liveLocation) {
      try {
        _mapController.move(latLng, _mapController.camera.zoom);
      } catch (_) {}
    }

    // Adresi sadece ilk seferde ya da 30 metreden fazla yer değişince sorgula
    if (_lastGeocoded != null &&
        const Distance().as(LengthUnit.Meter, _lastGeocoded!, latLng) < 30) {
      return;
    }
    _lastGeocoded = latLng;

    try {
      final placemarks =
      await placemarkFromCoordinates(pos.latitude, pos.longitude);
      if (placemarks.isNotEmpty && mounted) {
        final p = placemarks.first;
        final street = (p.thoroughfare?.isNotEmpty ?? false)
            ? p.thoroughfare!
            : (p.street ?? '');
        final no = (p.subThoroughfare?.isNotEmpty ?? false)
            ? ' No:${p.subThoroughfare}'
            : '';
        final district = p.subAdministrativeArea ?? p.locality ?? '';
        final text = [
          '$street$no'.trim(),
          district,
        ].where((e) => e.isNotEmpty).join(', ');
        setState(() => _address = text.isEmpty ? 'Konum bulundu' : text);
      }
    } catch (_) {}
  }

  void _recenter() {
    _mapController.move(_current, 16);
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    final mapHeight = h * 0.45;
    final dark = _dk(context);

    return Scaffold(
      backgroundColor: dark ? const Color(0xFF0B0F19) : kBg,
      body: Stack(
        children: [
          // ---------- HARİTA ----------
          SizedBox(
            height: mapHeight + 30,
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _current,
                initialZoom: 16,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.pinchZoom |
                  InteractiveFlag.drag |
                  InteractiveFlag.doubleTapZoom |
                  InteractiveFlag.scrollWheelZoom,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate:
                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.parkzone',
                ),
                if (_traffic)
                  TileLayer(
                    urlTemplate:
                    'https://api.tomtom.com/traffic/map/4/tile/flow/relative/{z}/{x}/{y}.png?key=$kTomTomKey',
                    userAgentPackageName: 'com.example.parkzone',
                  ),
                CircleLayer(circles: [
                  CircleMarker(
                    point: _current,
                    radius: 60,
                    useRadiusInMeter: true,
                    color: kBlue.withValues(alpha: 0.12),
                    borderColor: kBlue.withValues(alpha: 0.4),
                    borderStrokeWidth: 1.5,
                  ),
                ]),
                MarkerLayer(markers: [
                  Marker(
                    point: _current,
                    width: 48,
                    height: 60,
                    alignment: Alignment.topCenter,
                    child: const _ParkPin(size: 48),
                  ),
                ]),
              ],
            ),
          ),

          // ---------- ÜST MAVİ GRADIENT ----------
          IgnorePointer(
            child: Container(
              height: 230,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [kBlue, kBlue.withValues(alpha: 0.0)],
                ),
              ),
            ),
          ),

          // ---------- ÜST BAR + CHIPLER ----------
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: _LocationBar(address: _address)),
                      const SizedBox(width: 12),
                      _ProfileButton(onTap: () {
                        Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => SettingsScreen(
                            userPlate: (widget.userPlate?.isNotEmpty ?? false)
                                ? widget.userPlate!
                                : '34 ABC 123',
                          ),
                        ));
                      }),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _StatusChip(
                        label: 'Canlı konum',
                        active: _liveLocation,
                        onTap: () {
                          setState(() => _liveLocation = !_liveLocation);
                          if (_liveLocation) _recenter();
                        },
                      ),
                      const SizedBox(width: 10),
                      _StatusChip(
                        label: 'Trafik',
                        active: _traffic,
                        onTap: () => setState(() => _traffic = !_traffic),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // ---------- ZOOM BUTONLARI ----------
          Positioned(
            right: 16,
            top: mapHeight - 190,
            child: Column(
              children: [
                _ZoomButton(
                  icon: Icons.add,
                  onTap: () => _mapController.move(
                    _mapController.camera.center,
                    _mapController.camera.zoom + 1,
                  ),
                ),
                const SizedBox(height: 8),
                _ZoomButton(
                  icon: Icons.remove,
                  onTap: () => _mapController.move(
                    _mapController.camera.center,
                    _mapController.camera.zoom - 1,
                  ),
                ),
              ],
            ),
          ),

          // ---------- KONUMUMA GİT BUTONU ----------
          Positioned(
            right: 16,
            top: mapHeight - 70,
            child: Material(
              color: dark ? const Color(0xFF1E293B) : Colors.white,
              shape: const CircleBorder(),
              elevation: 3,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: _recenter,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Icon(Icons.my_location,
                      color: dark ? const Color(0xFF60A5FA) : kBlue,
                      size: 26),
                ),
              ),
            ),
          ),

          // ---------- ALT PANEL ----------
          Positioned(
            top: mapHeight,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: dark ? const Color(0xFF0B0F19) : kBg,
                borderRadius:
                const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Konumun hazır',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: dark ? Colors.white : const Color(0xFF0B1033),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Park yerini kaydet ya da sürücüye ulaş.',
                      style: TextStyle(
                          fontSize: 15,
                          color: dark
                              ? const Color(0xFF94A3B8)
                              : Colors.black54),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: FeatureCard(
                            title: 'Park yerim',
                            description:
                            'Aracını nereye park ettiğini kaydet, bir daha kaybetme.',
                            illustration: const _ParkIllustration(),
                            onTap: () {
                              // TODO: Navigator.push(... ParkYerimPage())
                            },
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: FeatureCard(
                            title: 'Sürücüye ulaş',
                            description:
                            'Plakayı çek, yapay zekâ sürücüye nazikçe haber versin.',
                            illustration: const _PlateIllustration(),
                            onTap: () {
                              // TODO: kamera / plaka okuma sayfası
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: FeatureCard(
                            title: 'Görüşmelerim',
                            description: 'Mesajların ve aramaların tek yerde.',
                            illustration: const _ChatIllustration(),
                            onTap: () {
                              // TODO: görüşmeler sayfası
                            },
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: FeatureCard(
                            title: 'Aracım',
                            description:
                            'Plaka, muayene ve sigorta bilgilerin hep yanında.',
                            illustration: _CarIllustration(
                              plate: (widget.userPlate?.isNotEmpty ?? false)
                                  ? widget.userPlate!
                                  : '34 ABC 123',
                            ),
                            onTap: () {
                              // TODO: araç bilgileri sayfası
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
//  PARÇALAR
// =====================================================================

class _LocationBar extends StatelessWidget {
  final String address;
  const _LocationBar({required this.address});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          const Icon(Icons.location_on, color: Color(0xFFFFC107), size: 28),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Konumum',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                Text(
                  address,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
              ],
            ),
          ),
          const Icon(Icons.keyboard_arrow_down, color: Colors.white),
        ],
      ),
    );
  }
}

class _ProfileButton extends StatelessWidget {
  final VoidCallback onTap;
  const _ProfileButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
        ),
        child: const Icon(Icons.person, color: Colors.white, size: 30),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _StatusChip(
      {required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final dark = _dk(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: dark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                color: active ? Colors.green : Colors.red,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 7),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: dark ? Colors.white : const Color(0xFF0B1033),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ZoomButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _ZoomButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final dark = _dk(context);
    return Material(
      color: dark ? const Color(0xFF1E293B) : Colors.white,
      shape: const CircleBorder(),
      elevation: 3,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon,
              color: dark ? const Color(0xFF60A5FA) : kBlue, size: 24),
        ),
      ),
    );
  }
}

class _ParkPin extends StatelessWidget {
  final double size;
  const _ParkPin({required this.size});

  @override
  Widget build(BuildContext context) {
    final height = size * 1.25;
    return SizedBox(
      width: size,
      height: height,
      child: Stack(
        children: [
          CustomPaint(
            size: Size(size, height),
            painter: _PinPainter(),
          ),
          // Daire ve P, pin'in yuvarlak kısmının tam ortasında
          Positioned(
            top: 0,
            left: 0,
            width: size,
            height: size,
            child: Center(
              child: Container(
                width: size * 0.55,
                height: size * 0.55,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  'P',
                  textAlign: TextAlign.center,
                  textHeightBehavior: const TextHeightBehavior(
                    applyHeightToFirstAscent: false,
                    applyHeightToLastDescent: false,
                  ),
                  style: TextStyle(
                    color: kBlue,
                    fontWeight: FontWeight.w900,
                    fontSize: size * 0.34,
                    height: 1,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PinPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final center = Offset(r, r);
    final d = size.height - r; // daire merkezinden uç noktaya mesafe
    final alpha = math.acos(r / d);

    final path = Path()
      ..moveTo(r, size.height)
      ..lineTo(r - r * math.sin(alpha), r + r * math.cos(alpha))
      ..arcTo(
        Rect.fromCircle(center: center, radius: r),
        math.pi / 2 + alpha,
        2 * math.pi - 2 * alpha,
        false,
      )
      ..close();

    canvas.drawPath(path, Paint()..color = kBlue);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Tüm kartların ortak tasarımı
class FeatureCard extends StatelessWidget {
  final String title;
  final String description;
  final Widget illustration;
  final VoidCallback onTap;

  const FeatureCard({
    super.key,
    required this.title,
    required this.description,
    required this.illustration,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dark = _dk(context);
    return Material(
      color: dark ? const Color(0xFF1E293B) : Colors.white,
      borderRadius: BorderRadius.circular(22),
      elevation: 3,
      shadowColor: Colors.black.withValues(alpha: 0.12),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: SizedBox(
          height: 200,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: dark ? const Color(0xFF60A5FA) : kBlue,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.3,
                    fontWeight: FontWeight.w500,
                    color: dark
                        ? const Color(0xFFCBD5E1)
                        : const Color(0xFF0B1033),
                  ),
                ),
                const Spacer(),
                Align(alignment: Alignment.bottomCenter, child: illustration),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =====================================================================
//  KART İLLÜSTRASYONLARI
// =====================================================================

class _ParkIllustration extends StatelessWidget {
  const _ParkIllustration();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 0),
          child: SizedBox(height: 74, width: 80),
        ),
        const Positioned(top: 0, child: _ParkPin(size: 38)),
        Container(
          width: 70,
          height: 10,
          decoration: BoxDecoration(
            color: kBlue.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(50),
          ),
        ),
        const Positioned(
          bottom: 4,
          child: Icon(Icons.directions_car_filled, color: kRed, size: 40),
        ),
      ],
    );
  }
}

class _PlateIllustration extends StatelessWidget {
  const _PlateIllustration();

  @override
  Widget build(BuildContext context) {
    final dark = _dk(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 38,
          decoration: BoxDecoration(
            border: Border.all(
                color: dark ? const Color(0xFF93C5FD) : kDarkBlue, width: 2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 22,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: kDarkBlue,
                  borderRadius:
                  BorderRadius.horizontal(left: Radius.circular(5)),
                ),
                child: const Text('TR',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text('34 ABC 123',
                    style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: dark ? Colors.white : const Color(0xFF0B1033))),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: dark ? const Color(0xFF1E3A8A) : const Color(0xFFE7ECFF),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text('AI destekli',
              style: TextStyle(
                  color: dark ? const Color(0xFF93C5FD) : kBlue,
                  fontSize: 11,
                  fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }
}

class _ChatIllustration extends StatelessWidget {
  const _ChatIllustration();

  @override
  Widget build(BuildContext context) {
    final dark = _dk(context);
    return SizedBox(
      height: 70,
      width: 140,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            child: Container(
              width: 80,
              height: 34,
              decoration: BoxDecoration(
                color: dark ? const Color(0xFF334155) : const Color(0xFFE3E8FA),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          Positioned(
            left: 62,
            top: -2,
            child: Container(
              width: 20,
              height: 20,
              alignment: Alignment.center,
              decoration:
              const BoxDecoration(color: kRed, shape: BoxShape.circle),
              child: const Text('2',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold)),
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 90,
              height: 34,
              decoration: BoxDecoration(
                color: kBlue,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CarIllustration extends StatelessWidget {
  final String plate;
  const _CarIllustration({required this.plate});

  @override
  Widget build(BuildContext context) {
    final dark = _dk(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: dark ? const Color(0xFF0F172A) : const Color(0xFFF0F1F8),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(plate,
              style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                  color: dark ? Colors.white : const Color(0xFF0B1033))),
        ),
        const SizedBox(height: 4),
        const Icon(Icons.directions_car_filled, color: kRed, size: 44),
      ],
    );
  }
}