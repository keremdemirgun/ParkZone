import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../core/theme/pz_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/parkzone_logo.dart';
import '../../core/widgets/pz_avatar.dart';
import '../../core/widgets/pz_widgets.dart';
import '../notifications/notifications_screen.dart';
import '../notifications/reach_driver_screen.dart';
import '../parking/parked_spot_sheet.dart';
import '../settings/settings_screen.dart';
import '../vehicles/vehicles_screen.dart';

const String kTomTomKey = 'xTNQperohHcqvErfkN8jooZlTsokNqma';

class HomeScreen extends StatefulWidget {
  final bool enableLocationServices;
  final bool enableMapTiles;

  const HomeScreen({
    super.key,
    this.enableLocationServices = true,
    this.enableMapTiles = true,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MapController _mapController = MapController();
  StreamSubscription<Position>? _positionSub;

  LatLng _current = const LatLng(40.9903, 29.0290); // Varsayılan: Kadıköy
  LatLng? _lastGeocoded;
  String _address = 'Kadıköy, İstanbul';
  bool _liveLocation = true;
  bool _traffic = false;

  @override
  void initState() {
    super.initState();
    if (widget.enableLocationServices) {
      _address = 'Konum alınıyor...';
      _initLocation();
    }
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    super.dispose();
  }

  Future<void> _initLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) setState(() => _address = 'Konum servisi kapalı');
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

      final last = await Geolocator.getLastKnownPosition();
      if (last != null) _updatePosition(last);

      _positionSub = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 5,
        ),
      ).listen(_updatePosition, onError: (_) {});

      final fresh = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      _updatePosition(fresh);
    } catch (_) {
      if (mounted && _address == 'Konum alınıyor...') {
        setState(() => _address = 'Kadıköy, İstanbul (varsayılan)');
      }
    }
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

  void _recenter([LatLng? target]) {
    try {
      _mapController.move(target ?? _current, 16);
    } catch (_) {}
  }

  void _openParkedSpotSheet() {
    final state = PzScope.read(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ParkedSpotSheet(
        currentLat: _current.latitude,
        currentLng: _current.longitude,
        currentAddress: _address,
        onFocusParkedSpot: () {
          final spot = state.parkedSpot;
          if (spot != null) {
            setState(() => _liveLocation = false);
            _recenter(LatLng(spot.latitude, spot.longitude));
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    final mapHeight = h * 0.45;
    final dark = isDark(context);
    final state = PzScope.of(context);
    final parkedSpot = state.parkedSpot;
    final primaryPlate = state.primaryPlate;
    final plateDisplay =
        primaryPlate != null ? formatPlateDisplay(primaryPlate) : 'Araç Ekle';

    return Scaffold(
      backgroundColor: Pz.mapBgOf(context),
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
                if (widget.enableMapTiles)
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.parkzone.app',
                  ),
                if (widget.enableMapTiles && _traffic)
                  TileLayer(
                    urlTemplate:
                        'https://api.tomtom.com/traffic/map/4/tile/flow/relative/{z}/{x}/{y}.png?key=$kTomTomKey',
                    userAgentPackageName: 'com.parkzone.app',
                  ),
                CircleLayer(
                  circles: [
                    CircleMarker(
                      point: _current,
                      radius: 60,
                      useRadiusInMeter: true,
                      color: Pz.mapBlue.withValues(alpha: 0.12),
                      borderColor: Pz.mapBlue.withValues(alpha: 0.4),
                      borderStrokeWidth: 1.5,
                    ),
                  ],
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _current,
                      width: 48,
                      height: 60,
                      alignment: Alignment.topCenter,
                      child: const ParkPin(size: 48),
                    ),
                    if (parkedSpot != null)
                      Marker(
                        point: LatLng(
                          parkedSpot.latitude,
                          parkedSpot.longitude,
                        ),
                        width: 42,
                        height: 52,
                        alignment: Alignment.topCenter,
                        child: const ParkPin(size: 42, color: Pz.coral),
                      ),
                  ],
                ),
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
                  colors: [Pz.mapBlue, Pz.mapBlue.withValues(alpha: 0.0)],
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
                      Expanded(
                        child: GestureDetector(
                          onTap: _openParkedSpotSheet,
                          child: _LocationBar(address: _address),
                        ),
                      ),
                      const SizedBox(width: 12),
                      _ProfileButton(
                        onTap: () => pzPush(context, const SettingsScreen()),
                      ),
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
              color: Pz.cardOf(context),
              shape: const CircleBorder(),
              elevation: 3,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => _recenter(),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Icon(
                    Icons.my_location,
                    color: dark ? Pz.darkAccent : Pz.mapBlue,
                    size: 26,
                  ),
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
                color: Pz.mapBgOf(context),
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
                        color: Pz.deepTextOf(context),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Park yerini kaydet ya da sürücüye ulaş.',
                      style: TextStyle(
                        fontSize: 15,
                        color: dark ? Pz.darkGray : Colors.black54,
                      ),
                    ),
                    if (state.upcomingMaintenanceAlerts.isNotEmpty &&
                        !state.isDndActiveNow()) ...[
                      const SizedBox(height: 12),
                      InkWell(
                        onTap: () => pzPush(context, const VehiclesScreen()),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: Pz.warning.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Pz.warning.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.build_outlined,
                                color: Pz.warning,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  '${formatPlateDisplay(state.upcomingMaintenanceAlerts.first.plate)} • ${state.upcomingMaintenanceAlerts.first.message}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: Pz.deepTextOf(context),
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right,
                                size: 18,
                                color: Pz.warning,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: FeatureCard(
                            title: 'Park yerim',
                            description: parkedSpot != null
                                ? 'Kayıtlı: ${parkedSpot.address}'
                                : 'Aracını nereye park ettiğini kaydet, bir daha kaybetme.',
                            illustration: const _ParkIllustration(),
                            onTap: _openParkedSpotSheet,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: FeatureCard(
                            title: 'Sürücüye ulaş',
                            description:
                                'Plakayı gir, sürücüye kimliğin gizli kalarak haber ver.',
                            illustration: _PlateIllustration(
                              samplePlate: plateDisplay == 'Araç Ekle'
                                  ? '34 ABC 123'
                                  : plateDisplay,
                            ),
                            onTap: () => pzPush(
                              context,
                              ReachDriverScreen(
                                initialLocationNote:
                                    _address.startsWith('Konum')
                                        ? null
                                        : _address,
                              ),
                            ),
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
                            description:
                                'Gelen ve gönderilen anonim bildirimlerin tek yerde.',
                            illustration: _ChatIllustration(
                              unreadCount: state.unreadNotificationsCount,
                            ),
                            onTap: () =>
                                pzPush(context, const NotificationsScreen()),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: FeatureCard(
                            title: 'Aracım',
                            description: state.vehicles.isEmpty
                                ? 'Plakanı ekle, acil durumlarda sana ulaşılabilsin.'
                                : '${state.vehicles.length} kayıtlı aracın ve QR etiketin hazır.',
                            illustration: _CarIllustration(plate: plateDisplay),
                            onTap: () =>
                                pzPush(context, const VehiclesScreen()),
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
          const Icon(Icons.location_on, color: Pz.amber, size: 28),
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
        child: const PzAvatarWidget(
          size: 56,
          isCircle: false,
          backgroundColor: Colors.transparent,
          iconColor: Colors.white,
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _StatusChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: Pz.cardOf(context),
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
                color: Pz.deepTextOf(context),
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
    final dark = isDark(context);
    return Material(
      color: Pz.cardOf(context),
      shape: const CircleBorder(),
      elevation: 3,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(
            icon,
            color: dark ? Pz.darkAccent : Pz.mapBlue,
            size: 24,
          ),
        ),
      ),
    );
  }
}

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
    final dark = isDark(context);
    return Material(
      color: Pz.cardOf(context),
      borderRadius: BorderRadius.circular(22),
      elevation: 3,
      shadowColor: Colors.black.withValues(alpha: 0.12),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: SizedBox(
          height: 212,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: dark ? Pz.darkAccent : Pz.mapBlue,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.3,
                    fontWeight: FontWeight.w500,
                    color: dark ? const Color(0xFFCBD5E1) : Pz.deepNavy,
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: illustration,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ParkIllustration extends StatelessWidget {
  const _ParkIllustration();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        const SizedBox(height: 74, width: 80),
        const Positioned(top: 0, child: ParkPin(size: 38)),
        Container(
          width: 70,
          height: 10,
          decoration: BoxDecoration(
            color: Pz.mapBlue.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(50),
          ),
        ),
        const Positioned(
          bottom: 4,
          child: Icon(Icons.directions_car_filled, color: Pz.coral, size: 40),
        ),
      ],
    );
  }
}

class _PlateIllustration extends StatelessWidget {
  final String samplePlate;
  const _PlateIllustration({required this.samplePlate});

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 38,
          decoration: BoxDecoration(
            border: Border.all(
              color: dark ? const Color(0xFF93C5FD) : Pz.darkBlue,
              width: 2,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 22,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Pz.darkBlue,
                  borderRadius:
                      BorderRadius.horizontal(left: Radius.circular(5)),
                ),
                child: const Text(
                  'TR',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  samplePlate,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: Pz.deepTextOf(context),
                  ),
                ),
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
          child: Text(
            'Anonim ulaş',
            style: TextStyle(
              color: dark ? const Color(0xFF93C5FD) : Pz.mapBlue,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _ChatIllustration extends StatelessWidget {
  final int unreadCount;
  const _ChatIllustration({required this.unreadCount});

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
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
                color: dark ? Pz.darkLine : const Color(0xFFE3E8FA),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          if (unreadCount > 0)
            Positioned(
              left: 62,
              top: -2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Pz.coral,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  unreadCount > 99 ? '99+' : '$unreadCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 90,
              height: 34,
              decoration: BoxDecoration(
                color: Pz.mapBlue,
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
    final dark = isDark(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: dark ? const Color(0xFF0F172A) : const Color(0xFFF0F1F8),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            plate,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 12,
              color: Pz.deepTextOf(context),
            ),
          ),
        ),
        const SizedBox(height: 4),
        const Icon(Icons.directions_car_filled, color: Pz.coral, size: 44),
      ],
    );
  }
}
