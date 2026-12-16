import 'package:flutter/material.dart';

import '../../core/theme/pz_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/pz_widgets.dart';
import '../../services/api_client.dart';
import '../../services/api_config.dart';
import '../auth/welcome_auth_screen.dart';
import '../vehicles/vehicles_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _checkingHealth = false;
  String? _healthResult;
  bool _healthOk = false;

  Future<void> _testHealth() async {
    setState(() {
      _checkingHealth = true;
      _healthResult = null;
    });
    try {
      final res = await PzScope.read(context).checkHealth();
      if (!mounted) return;
      setState(() {
        _healthOk = res.isHealthy;
        _healthResult = res.isHealthy
            ? 'Sunucu aktif • Veritabanı bağlı'
            : 'Durum: ${res.status} • Veritabanı: ${res.database}';
      });
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _healthOk = false;
          _healthResult = e.message;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _healthOk = false;
          _healthResult = 'Sunucuya erişilemedi.';
        });
      }
    } finally {
      if (mounted) setState(() => _checkingHealth = false);
    }
  }

  Future<void> _editApiUrl() async {
    final state = PzScope.read(context);
    final ctrl = TextEditingController(text: state.apiBaseUrl);
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Sunucu Adresi',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: ctrl,
              decoration: const InputDecoration(
                hintText: 'http://10.0.2.2:3000',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Varsayılan: ${ApiConfig.defaultBaseUrl}',
              style: TextStyle(fontSize: 12, color: Pz.subOf(context)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await state.setApiBaseUrl(null);
              if (mounted) Navigator.pop(context);
            },
            child: const Text('Varsayılan'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Vazgeç'),
          ),
          ElevatedButton(
            onPressed: () async {
              await state.setApiBaseUrl(ctrl.text);
              if (mounted) Navigator.pop(context);
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
    ctrl.dispose();
  }

  Future<void> _updateFcmTokenDialog() async {
    final state = PzScope.read(context);
    final ctrl = TextEditingController(
      text: state.fcmToken ?? 'parkzone_device_fcm_token',
    );
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Anlık Bildirim Token’ı',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            labelText: 'Cihaz bildirim token’ı',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Vazgeç'),
          ),
          ElevatedButton(
            onPressed: () async {
              final token = ctrl.text.trim();
              if (token.isEmpty) return;
              try {
                final msg = await state.updateFcmToken(token);
                if (!mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(msg)));
              } on ApiException catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(e.message)));
              }
            },
            child: const Text('Gönder'),
          ),
        ],
      ),
    );
    ctrl.dispose();
  }

  Future<void> _logout() async {
    await PzScope.read(context).logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const WelcomeAuthScreen()),
      (route) => false,
    );
  }

  Widget _settingCard({required Widget child, EdgeInsets? padding}) {
    final dark = isDark(context);
    return Container(
      padding:
          padding ?? const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Pz.cardOf(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: dark ? Pz.darkLine : Pz.line),
      ),
      child: child,
    );
  }

  Widget _iconBox(IconData icon) {
    final dark = isDark(context);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF0F172A) : const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: Pz.blue, size: 22),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        color: Pz.textOf(context),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = PzScope.of(context);
    final user = state.user;
    final primaryPlate = state.primaryPlate;
    final displayPlate = primaryPlate != null
        ? formatPlateDisplay(primaryPlate)
        : 'Araç eklenmedi';
    final dark = isDark(context);

    return Scaffold(
      backgroundColor: Pz.bgOf(context),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: PzBackButton(onTap: () => Navigator.pop(context)),
              ),
              Text(
                'Uygulama Ayarları',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                  color: Pz.textOf(context),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Hesap bilgilerini, araçlarını, temayı ve sunucu bağlantısını buradan yönetebilirsin.',
                style: TextStyle(
                  fontSize: 14.5,
                  color: Pz.subOf(context),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),

              // Profile & Vehicle Gradient Card
              InkWell(
                onTap: () => pzPush(context, const VehiclesScreen()),
                borderRadius: BorderRadius.circular(22),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0A36D9), Color(0xFF1E50F2)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Pz.blue.withValues(alpha: 0.25),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.directions_car,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user != null
                                  ? '${user.fullName} (@${user.username})'
                                  : 'ParkZone Hesabı',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              displayPlate,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.6,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${state.vehicles.length} kayıtlı araç • Yönetmek için dokun >',
                              style: const TextStyle(
                                color: Pz.gold,
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        color: Colors.white,
                        size: 26,
                      ),
                    ],
                  ),
                ),
              ),

              if (user != null) ...[
                const SizedBox(height: 14),
                _settingCard(
                  child: Row(
                    children: [
                      _iconBox(Icons.alternate_email),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.email,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Pz.textOf(context),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Kimliğin diğer sürücülerle paylaşılmaz.',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Pz.subOf(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 24),
              _sectionTitle('Görünüm'),
              const SizedBox(height: 10),
              _settingCard(
                child: Row(
                  children: [
                    _iconBox(dark ? Icons.dark_mode : Icons.light_mode),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Gece Modu',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Pz.textOf(context),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Koyu arayüz ile gözü yormayan kullanım.',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Pz.subOf(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: state.darkMode,
                      activeTrackColor: Pz.blue,
                      thumbColor: const WidgetStatePropertyAll(Colors.white),
                      onChanged: (v) => state.setDarkMode(v),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),
              _sectionTitle('Bildirim Ayarları'),
              const SizedBox(height: 10),
              InkWell(
                onTap: _updateFcmTokenDialog,
                borderRadius: BorderRadius.circular(16),
                child: _settingCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      _iconBox(Icons.notifications_active_outlined),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Anlık Bildirim Token’ı Kaydet',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Pz.textOf(context),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              state.fcmToken != null
                                  ? 'Kayıtlı: ${state.fcmToken}'
                                  : 'Cihaz bildirim token’ını sunucuya bildir.',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Pz.subOf(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: Pz.gray),
                    ],
                  ),
                ),
              ),

              if (primaryPlate != null) ...[
                const SizedBox(height: 18),
                _sectionTitle('Araç QR Etiketi'),
                const SizedBox(height: 10),
                InkWell(
                  onTap: () => showVehicleQrDialog(context, primaryPlate),
                  borderRadius: BorderRadius.circular(16),
                  child: _settingCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        _iconBox(Icons.qr_code_2),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Dijital Cam QR Etiketi',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Pz.textOf(context),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '$displayPlate plakası için cam QR etiketi.',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: Pz.subOf(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: Pz.gray),
                      ],
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 18),
              _sectionTitle('Sunucu Bağlantısı'),
              const SizedBox(height: 10),
              _settingCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _iconBox(Icons.dns_outlined),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Sunucu Adresi',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Pz.textOf(context),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                state.apiBaseUrl,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Pz.subOf(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // TextButton(
                        //   onPressed: _editApiUrl,
                        //   child: const Text('Değiştir'),
                        // ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: _checkingHealth ? null : _testHealth,
                          icon: _checkingHealth
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.health_and_safety_outlined,
                                  size: 18),
                          label: const Text('Bağlantıyı Test Et'),
                        ),
                        if (_healthResult != null) ...[
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _healthResult!,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: _healthOk ? Pz.success : Pz.err,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),
              PzButton(
                text: 'Çıkış yap',
                outline: true,
                onTap: _logout,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
