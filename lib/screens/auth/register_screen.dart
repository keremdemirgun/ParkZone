import 'package:flutter/material.dart';

import '../../core/theme/pz_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/pz_widgets.dart';
import '../../services/api_client.dart';
import '../home/home_screen.dart';
import 'legal_screen.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _plateCtrl = TextEditingController();
  final _vehicleLabelCtrl = TextEditingController();

  bool _consent = false;
  bool _consentErr = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [
      _firstNameCtrl,
      _lastNameCtrl,
      _usernameCtrl,
      _emailCtrl,
      _passwordCtrl,
      _plateCtrl,
      _vehicleLabelCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _openKvkk() async {
    final ok = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
          builder: (_) => const LegalScreen(kind: LegalKind.kvkk)),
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

  Future<void> _submit() async {
    final ok = _form.currentState!.validate();
    setState(() {
      _consentErr = !_consent;
      _error = null;
    });
    if (!ok || !_consent) return;

    setState(() => _loading = true);
    try {
      await PzScope.read(context).register(
        username: _usernameCtrl.text,
        email: _emailCtrl.text,
        password: _passwordCtrl.text,
        firstName: _firstNameCtrl.text,
        lastName: _lastNameCtrl.text,
        plate: _plateCtrl.text.trim().isEmpty ? null : _plateCtrl.text,
        vehicleLabel: _vehicleLabelCtrl.text.trim().isEmpty
            ? null
            : _vehicleLabelCtrl.text,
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
        setState(() => _error = 'Kayıt sırasında beklenmeyen bir hata oluştu.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PzPage(
      title: 'Hesap Oluştur',
      sub:
          'Birkaç bilgi yeterli. Plakan sayesinde biri aracının önünü kapatırsa sana kimliğin gizli kalarak saniyeler içinde ulaşabilir.',
      onBack: () => Navigator.pop(context),
      children: [
        if (_error != null) PzStatusBanner(message: _error!),
        Form(
          key: _form,
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: PzField(
                      label: 'Ad',
                      icon: Icons.person_outline,
                      controller: _firstNameCtrl,
                      hint: 'Kerem',
                      caps: TextCapitalization.words,
                      validator: (v) =>
                          PzValidators.validateRequiredName(v, 'Ad'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: PzField(
                      label: 'Soyad',
                      icon: Icons.badge_outlined,
                      controller: _lastNameCtrl,
                      hint: 'Demirgun',
                      caps: TextCapitalization.words,
                      validator: (v) =>
                          PzValidators.validateRequiredName(v, 'Soyad'),
                    ),
                  ),
                ],
              ),
              PzField(
                label: 'Kullanıcı adı',
                icon: Icons.alternate_email,
                controller: _usernameCtrl,
                hint: 'keremdemirgun',
                validator: PzValidators.validateUsername,
              ),
              PzField(
                label: 'E-posta',
                icon: Icons.mail_outline,
                controller: _emailCtrl,
                hint: 'ornek@mail.com',
                keyboard: TextInputType.emailAddress,
                validator: PzValidators.validateEmail,
              ),
              PzField(
                label: 'Şifre',
                icon: Icons.lock_outline,
                controller: _passwordCtrl,
                hint: 'En az 6 karakter',
                secure: true,
                validator: PzValidators.validatePassword,
              ),
              PzField(
                label: 'Plaka no (opsiyonel)',
                icon: Icons.directions_car_outlined,
                controller: _plateCtrl,
                hint: '34 ABC 123',
                caps: TextCapitalization.characters,
                formatters: [UpperCaseFormatter()],
                validator: (v) =>
                    PzValidators.validatePlate(v, required: false),
              ),
              PzField(
                label: 'Araç açıklaması (opsiyonel)',
                icon: Icons.sell_outlined,
                controller: _vehicleLabelCtrl,
                hint: 'Gri Sedan',
                caps: TextCapitalization.sentences,
                validator: (v) => (v ?? '').trim().length > 100
                    ? 'Araç etiketi en fazla 100 karakter olabilir.'
                    : null,
              ),
            ],
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: _toggleConsent,
              child: Icon(
                _consent ? Icons.check_box : Icons.check_box_outline_blank,
                size: 26,
                color: _consent ? Pz.blue : Pz.subOf(context),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: _openKvkk,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text.rich(
                        TextSpan(
                          style: TextStyle(
                            fontSize: 13,
                            color: Pz.subOf(context),
                            height: 1.5,
                          ),
                          children: const [
                            TextSpan(
                              text: 'KVKK Aydınlatma Metni',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: Pz.blue,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                            TextSpan(
                              text: "'ni okudum, anladım ve onaylıyorum.",
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    children: [
                      GestureDetector(
                        onTap: () => pzPush(
                          context,
                          const LegalScreen(kind: LegalKind.privacy),
                        ),
                        child: const Text(
                          'Gizlilik Politikası',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Pz.blue,
                          ),
                        ),
                      ),
                      Text(
                        '   •   ',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Pz.subOf(context),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => pzPush(
                          context,
                          const LegalScreen(kind: LegalKind.terms),
                        ),
                        child: const Text(
                          'Kullanım Koşulları',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Pz.blue,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        if (_consentErr)
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text(
              "Devam etmek için KVKK Aydınlatma Metni'ni okuyup onaylamalısın.",
              style: TextStyle(fontSize: 12, color: Pz.err),
            ),
          ),
        const SizedBox(height: 20),
        PzButton(
          text: 'Hesap oluştur',
          loading: _loading,
          onTap: _submit,
        ),
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Zaten hesabın var mı? ',
              style: TextStyle(fontSize: 14, color: Pz.subOf(context)),
            ),
            GestureDetector(
              onTap: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              ),
              child: Text(
                'Giriş yap',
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
