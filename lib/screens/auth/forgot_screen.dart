import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/pz_theme.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/pz_widgets.dart';

class ForgotScreen extends StatefulWidget {
  const ForgotScreen({super.key});

  @override
  State<ForgotScreen> createState() => _ForgotScreenState();
}

class _ForgotScreenState extends State<ForgotScreen> {
  int _step = 1;
  String _err = '';
  final _idCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  final _pwCtrl = TextEditingController();
  final _pw2Ctrl = TextEditingController();

  @override
  void dispose() {
    _idCtrl.dispose();
    _codeCtrl.dispose();
    _pwCtrl.dispose();
    _pw2Ctrl.dispose();
    super.dispose();
  }

  void _sendCode() {
    if (!PzValidators.isValidEmail(_idCtrl.text)) {
      setState(() => _err = 'Geçerli bir e-posta adresi gir.');
      return;
    }
    setState(() {
      _err = '';
      _step = 2;
    });
  }

  void _verify() {
    if (_codeCtrl.text.length != 6) {
      setState(() => _err = '6 haneli kodu eksiksiz gir.');
      return;
    }
    setState(() {
      _err = '';
      _step = 3;
    });
  }

  void _save() {
    if (!PzValidators.isValidPassword(_pwCtrl.text)) {
      setState(() => _err = 'Şifren en az 6 karakter olmalı.');
      return;
    }
    if (_pwCtrl.text != _pw2Ctrl.text) {
      setState(() => _err = 'Şifreler birbiriyle aynı değil.');
      return;
    }
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Talep alındı',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        content: const Text(
          'Şifre sıfırlama backend uç noktası henüz aktif değil. Mevcut şifrenle giriş yapabilir veya destek ekibiyle iletişime geçebilirsin.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text(
              'Tamam',
              style: TextStyle(fontWeight: FontWeight.bold, color: Pz.blue),
            ),
          ),
        ],
      ),
    );
  }

  OutlineInputBorder _border(Color c) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: c, width: 1.4),
      );

  @override
  Widget build(BuildContext context) {
    const titles = [
      '',
      'Şifreni mi unuttun?',
      'Kodu gir',
      'Yeni şifre belirle',
    ];
    final subs = [
      '',
      'Sorun değil. Hesabındaki e-posta adresini yaz, doğrulama adımlarına geçelim.',
      '${_idCtrl.text} adresine gönderilen 6 haneli kodu gir.',
      'Güvenliğin için en az 6 karakterli yeni bir şifre seç.',
    ];

    return PzPage(
      title: titles[_step],
      sub: subs[_step],
      onBack: () => _step > 1
          ? setState(() {
              _step--;
              _err = '';
            })
          : Navigator.pop(context),
      children: [
        const PzStatusBanner(
          message:
              'Not: Mevcut backend API’de şifre sıfırlama uç noktası bulunmadığından bu akış önizleme modundadır.',
          isError: false,
        ),
        if (_step == 1) ...[
          PzField(
            label: 'E-posta adresi',
            icon: Icons.mail_outline,
            controller: _idCtrl,
            hint: 'ornek@mail.com',
            keyboard: TextInputType.emailAddress,
          ),
          PzButton(text: 'Devam et', onTap: _sendCode),
        ],
        if (_step == 2) ...[
          TextField(
            controller: _codeCtrl,
            keyboardType: TextInputType.number,
            maxLength: 6,
            textAlign: TextAlign.center,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: 10,
              color: Pz.textOf(context),
            ),
            decoration: InputDecoration(
              counterText: '',
              hintText: '••••••',
              hintStyle: const TextStyle(
                fontSize: 28,
                letterSpacing: 10,
                color: Color(0xFF94A3B8),
              ),
              filled: true,
              fillColor: Pz.cardOf(context),
              contentPadding: const EdgeInsets.symmetric(vertical: 18),
              border: _border(Pz.lineOf(context)),
              enabledBorder: _border(Pz.lineOf(context)),
              focusedBorder: _border(Pz.blue),
            ),
          ),
          const SizedBox(height: 16),
          PzButton(text: 'Kodu doğrula', onTap: _verify),
          Center(
            child: TextButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Kod tekrar gönderildi.')),
              ),
              child: const Text(
                'Kodu tekrar gönder',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Pz.blue,
                ),
              ),
            ),
          ),
        ],
        if (_step == 3) ...[
          PzField(
            label: 'Yeni şifre',
            icon: Icons.lock_outline,
            controller: _pwCtrl,
            hint: 'En az 6 karakter',
            secure: true,
          ),
          PzField(
            label: 'Yeni şifre (tekrar)',
            icon: Icons.lock_outline,
            controller: _pw2Ctrl,
            hint: 'Yeni şifre tekrar',
            secure: true,
          ),
          PzButton(text: 'Şifreyi güncelle', onTap: _save),
        ],
        if (_err.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Center(
              child: Text(
                _err,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: Pz.err),
              ),
            ),
          ),
      ],
    );
  }
}
