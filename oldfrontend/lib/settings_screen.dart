import 'package:flutter/material.dart';

import 'auth_screens.dart';
import 'main.dart' show darkNotifier;

// ==========================================
// AYARLAR VE PROFİL EKRANI
// ==========================================
class SettingsScreen extends StatefulWidget {
  final String userPlate;
  const SettingsScreen({super.key, required this.userPlate});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool get darkMode => Theme.of(context).brightness == Brightness.dark;
  bool nightDnd = true;
  bool insuranceReminder = true;

  void _showQrModal() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Center(
          child: Text(
            'ParkZone Dijital Cam QR Etiketi',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: Pz.textOf(context)),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Pz.blue, width: 2),
              ),
              child: Column(
                children: [
                  const Icon(Icons.qr_code_2, size: 140, color: Pz.navy),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Pz.blue,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      widget.userPlate,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Bu QR kodu aracının ön camına yapıştırabilirsin. Uygulamayı indirmemiş olan sürücüler bile kamerayla okutarak sana numaran gizli kalacak şekilde anında ulaşabilir!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Pz.subOf(context), height: 1.4),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Kapat', style: TextStyle(fontWeight: FontWeight.bold, color: Pz.blue)),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteAccount() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hesabını sil?', style: TextStyle(fontWeight: FontWeight.w800, color: Pz.err)),
        content: const Text('Hesabın ve plaka kaydın kalıcı olarak silinecektir. Bu işlem geri alınamaz.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Vazgeç', style: TextStyle(color: Pz.gray, fontWeight: FontWeight.bold)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const WelcomeAuthScreen()),
                    (r) => false,
              );
            },
            child: const Text('Hesabımı Sil', style: TextStyle(color: Pz.err, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  /// Ayarlar satırlarında kullanılan ortak beyaz/koyu kart
  Widget _settingCard({required Widget child, EdgeInsets? padding}) {
    return Container(
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: darkMode ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: darkMode ? const Color(0xFF334155) : Pz.line),
      ),
      child: child,
    );
  }

  Widget _iconBox(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: darkMode ? const Color(0xFF0F172A) : const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: Pz.blue, size: 22),
    );
  }

  Widget _switch(bool value, ValueChanged<bool> onChanged) {
    return Switch(
      value: value,
      activeTrackColor: Pz.blue,
      thumbColor: const WidgetStatePropertyAll(Colors.white),
      onChanged: onChanged,
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: darkMode ? Colors.white : Pz.navy),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titleColor = darkMode ? Colors.white : Pz.navy;

    return Scaffold(
      backgroundColor: darkMode ? const Color(0xFF0B0F19) : Pz.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: InkWell(
                  onTap: () => Navigator.pop(context),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: darkMode ? const Color(0xFF1E293B) : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: darkMode ? const Color(0xFF334155) : Pz.line),
                    ),
                    child: Icon(Icons.chevron_left, color: titleColor, size: 26),
                  ),
                ),
              ),
              Text(
                'Uygulama Ayarları',
                style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800, color: titleColor),
              ),
              const SizedBox(height: 8),
              const Text(
                'Hesap bilgilerini, temayı ve bildirimleri buradan yönetebilirsin.',
                style: TextStyle(fontSize: 14.5, color: Pz.gray, height: 1.5),
              ),
              const SizedBox(height: 24),

              // ---------- Araç / profil kartı ----------
              InkWell(
                onTap: () => go(context, EditProfileScreen(initialPlate: widget.userPlate)),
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
                        child: const Icon(Icons.directions_car, color: Colors.white, size: 28),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Kayıtlı Araç ve Bilgilerim',
                              style: TextStyle(color: Colors.white70, fontSize: 11.5),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              widget.userPlate,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.6,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Düzenlemek için dokun >',
                              style: TextStyle(color: Color(0xFFF7BC28), fontSize: 11.5, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: Colors.white, size: 26),
                    ],
                  ),
                ),
              ),

              // ---------- Görünüm ----------
              const SizedBox(height: 24),
              _sectionTitle('Görünüm'),
              const SizedBox(height: 10),
              _settingCard(
                child: Row(
                  children: [
                    _iconBox(darkMode ? Icons.dark_mode : Icons.light_mode),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Gece Modu', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: titleColor)),
                          const SizedBox(height: 2),
                          const Text('Koyu arayüz ile gözü yormayan kullanım.', style: TextStyle(fontSize: 11.5, color: Pz.gray)),
                        ],
                      ),
                    ),
                    _switch(darkMode, (v) => darkNotifier.value = v),
                  ],
                ),
              ),

              // ---------- Bildirim ----------
              const SizedBox(height: 18),
              _sectionTitle('Bildirim ve Rahatsız Etmeme'),
              const SizedBox(height: 10),
              _settingCard(
                child: Row(
                  children: [
                    _iconBox(Icons.nightlight_round),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Gece Rahatsız Etme Modu', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: titleColor)),
                          const SizedBox(height: 2),
                          const Text('00.00 - 07.00 arasında bildirim seslerini kapat.', style: TextStyle(fontSize: 11.5, color: Pz.gray)),
                        ],
                      ),
                    ),
                    _switch(nightDnd, (v) => setState(() => nightDnd = v)),
                  ],
                ),
              ),

              // ---------- Hatırlatıcılar ----------
              const SizedBox(height: 18),
              _sectionTitle('Hatırlatıcılar'),
              const SizedBox(height: 10),
              _settingCard(
                child: Row(
                  children: [
                    _iconBox(Icons.event_available_outlined),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Muayene & Sigorta Bildirimleri', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: titleColor)),
                          const SizedBox(height: 2),
                          const Text('Süre bitimine yakın zamanlarda uyarı al.', style: TextStyle(fontSize: 11.5, color: Pz.gray)),
                        ],
                      ),
                    ),
                    _switch(insuranceReminder, (v) => setState(() => insuranceReminder = v)),
                  ],
                ),
              ),

              // ---------- QR ----------
              const SizedBox(height: 18),
              _sectionTitle('Araç QR Etiketi'),
              const SizedBox(height: 10),
              InkWell(
                onTap: _showQrModal,
                borderRadius: BorderRadius.circular(16),
                child: _settingCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      _iconBox(Icons.qr_code_2),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Dijital Cam QR Etiketi', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: titleColor)),
                            const SizedBox(height: 2),
                            const Text('Uygulamayı kullanmayanların da tarayabileceği QR kod.', style: TextStyle(fontSize: 11.5, color: Pz.gray)),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: Pz.gray),
                    ],
                  ),
                ),
              ),

              // ---------- Çıkış / hesap silme ----------
              const SizedBox(height: 28),
              PzButton(
                text: 'Çıkış yap',
                outline: true,
                onTap: () {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const WelcomeAuthScreen()),
                        (r) => false,
                  );
                },
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: TextButton(
                  onPressed: _confirmDeleteAccount,
                  style: TextButton.styleFrom(
                    foregroundColor: Pz.err,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  child: const Text('Hesabımı sil', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// KULLANICI BİLGİLERİNİ DÜZENLEME
// ==========================================
class EditProfileScreen extends StatefulWidget {
  final String initialPlate;
  const EditProfileScreen({super.key, required this.initialPlate});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _plateCtrl = TextEditingController(text: widget.initialPlate);
  final TextEditingController _emailCtrl = TextEditingController(text: 'ahmet@ornek.com');
  final TextEditingController _phoneCtrl = TextEditingController(text: '555 123 45 67');
  final TextEditingController _pwCtrl = TextEditingController(text: '********');

  @override
  void dispose() {
    _plateCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _pwCtrl.dispose();
    super.dispose();
  }

  void _save() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Bilgilerin başarıyla güncellendi!')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return PzPage(
      title: 'Bilgilerimi Düzenle',
      sub: 'Plaka, telefon, e-posta veya şifreni buradan değiştirebilirsin.',
      onBack: () => Navigator.pop(context),
      children: [
        PzField(
          label: 'Araç Plakası',
          icon: Icons.directions_car_outlined,
          controller: _plateCtrl,
          caps: TextCapitalization.characters,
          formatters: [UpperCaseFormatter()],
        ),
        PzField(
          label: 'E-posta Adresi',
          icon: Icons.mail_outline,
          controller: _emailCtrl,
          keyboard: TextInputType.emailAddress,
        ),
        PzField(
          label: 'Telefon Numarası',
          icon: Icons.call_outlined,
          controller: _phoneCtrl,
          keyboard: TextInputType.phone,
        ),
        PzField(
          label: 'Yeni Şifre',
          icon: Icons.lock_outline,
          controller: _pwCtrl,
          secure: true,
          hint: 'Değiştirmek istemiyorsan boş bırak',
        ),
        const SizedBox(height: 10),
        PzButton(text: 'Değişiklikleri Kaydet', onTap: _save),
      ],
    );
  }
}