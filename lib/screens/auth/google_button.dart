import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/widgets/pz_widgets.dart';
import '../../services/api_client.dart';
import '../home/home_screen.dart';

// Firebase Console > Authentication > Google > Web SDK configuration
const _webClientId = '136792639982-3p77sqh26r4i9qbcpn0akp0qf8og1pm9.apps.googleusercontent.com';

class GoogleButton extends StatelessWidget {
  const GoogleButton({super.key});

  static Future<void>? _hazirlik;

  Future<void> _giris(BuildContext context) async {
    final state = PzScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    void uyar(String metin) =>
        messenger.showSnackBar(SnackBar(content: Text(metin)));

    try {
      _hazirlik ??= GoogleSignIn.instance.initialize(
        serverClientId: _webClientId,
      );
      await _hazirlik;

      // Her seferinde hesap seçilebilsin.
      await GoogleSignIn.instance.signOut();
      final hesap = await GoogleSignIn.instance.authenticate();
      final idToken = hesap.authentication.idToken;
      if (idToken == null) throw Exception('idToken alınamadı');

      final sonuc = await state.authApi.googleLogin(idToken);
      await state.storage.setToken(sonuc.token);

      // Kullanıcı, araçlar, bildirimler ve FCM token burada yüklenir.
      if (!await state.restoreSession()) {
        uyar('Oturum açılamadı.');
        return;
      }

      navigator.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );
    } on ApiException catch (e) {
      uyar(e.message);
      } catch (e) {
        debugPrint('Google giriş hatası: $e');
        uyar('Google ile giriş yapılamadı.');
      }
    }

  @override
  Widget build(BuildContext context) {
    return PzButton(
      text: 'Google ile giriş yap',
      outline: true,
      onTap: () => _giris(context),
    );
  }
}
