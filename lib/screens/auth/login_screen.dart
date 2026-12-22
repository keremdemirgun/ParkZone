import 'package:flutter/material.dart';

import '../../core/theme/pz_theme.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/pz_widgets.dart';
import '../../services/api_client.dart';
import '../home/home_screen.dart';
import 'forgot_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _identifierCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _identifierCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await PzScope.read(context).login(
        identifier: _identifierCtrl.text,
        password: _passwordCtrl.text,
      );
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Giriş sırasında beklenmeyen bir hata oluştu.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PzPage(
      title: 'Tekrar hoş geldiniz',
      sub:
          'Kullanıcı adını ya da e-posta adresini ve şifreni gir, kaldığın yerden devam et.',
      onBack: () => Navigator.pop(context),
      children: [
        if (_error != null) PzStatusBanner(message: _error!),
        Form(
          key: _form,
          child: Column(
            children: [
              PzField(
                label: 'Kullanıcı adı veya e-posta',
                icon: Icons.person_outline,
                controller: _identifierCtrl,
                hint: 'keremdemirgun ya da ornek@mail.com',
                keyboard: TextInputType.emailAddress,
                validator: (v) => (v ?? '').trim().isEmpty
                    ? 'Kullanıcı adı veya e-posta zorunludur.'
                    : null,
              ),
              PzField(
                label: 'Şifre',
                icon: Icons.lock_outline,
                controller: _passwordCtrl,
                hint: 'Şifren (en az 6 karakter)',
                secure: true,
                validator: PzValidators.validatePassword,
              ),
            ],
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => pzPush(context, const ForgotScreen()),
            child: Text(
              'Şifremi unuttum',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Pz.linkOf(context),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        PzButton(
          text: 'Giriş yap',
          loading: _loading,
          onTap: _submit,
        ),
        const SizedBox(height: 10),
        PzButton(
          text: 'Demo Modu ile Gir (Sunucusuz)',
          outline: true,
          onTap: () async {
            await PzScope.read(context).enterDemoMode();
            if (!mounted) return;
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const HomeScreen()),
              (route) => false,
            );
          },
        ),
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Hesabın yok mu? ',
              style: TextStyle(fontSize: 14, color: Pz.subOf(context)),
            ),
            GestureDetector(
              onTap: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const RegisterScreen()),
              ),
              child: Text(
                'Kayıt ol',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Pz.linkOf(context),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
