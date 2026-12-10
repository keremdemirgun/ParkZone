import 'package:flutter/material.dart';

import '../../core/theme/pz_theme.dart';
import '../../core/widgets/pz_widgets.dart';
import 'welcome_auth_screen.dart';

enum LegalKind { kvkk, privacy, terms }

class _LegalSection {
  final String title;
  final String body;
  const _LegalSection(this.title, this.body);
}

const String kLegalDate = 'Yürürlük tarihi: 10.11.2026';

const List<_LegalSection> _kvkkText = [
  _LegalSection('1. Veri Sorumlusu', '''
6698 sayılı Kişisel Verilerin Korunması Kanunu ("KVKK") uyarınca kişisel verileriniz; veri sorumlusu sıfatıyla ParkZone tarafından aşağıda açıklanan kapsamda işlenebilecektir.

Adres: Akçaburgaz Mahallesi, Hadımköy İstanbul Cd. No:2/A Esenyurt / İstanbul
E-posta: kvkk@ParkZone.com'''),
  _LegalSection('2. İşlenen Kişisel Veriler', '''
• Kimlik bilgileri: ad, soyad, kullanıcı adı
• İletişim bilgileri: e-posta adresi
• Araç bilgileri: plaka ve araç açıklaması
• Konum bilgileri: kaydettiğiniz park yeri ve izin vermeniz halinde anlık konumunuz
• İşlem güvenliği bilgileri: şifre (şifrelenmiş olarak), oturum token'ları
• İletişim kayıtları: anonim park bildirimleri ve durum kayıtları'''),
  _LegalSection('3. Kişisel Verilerin İşlenme Amaçları', '''
• Üyelik hesabınızın oluşturulması ve yönetilmesi
• Park yerinizin kaydedilmesi ve haritada gösterilmesi
• Plaka üzerinden aracın sahibine kişisel bilgiler ifşa edilmeden anonim bildirim ile ulaşılması
• Hesap güvenliğinin sağlanması ve kötüye kullanımın (spam bildirimlerin) önlenmesi
• Hukuki yükümlülüklerin yerine getirilmesi'''),
  _LegalSection('4. Gizlilik ve Anonimlik İlkesi', '''
Araç plakası sorgulamalarında ve anonim park bildirimlerinde adınız, soyadınız, kullanıcı adınız ve e-posta adresiniz diğer sürücülerle kesinlikle paylaşılmaz. İletişim yalnızca plaka eşleşmesi üzerinden anonim olarak sağlanır.'''),
  _LegalSection('5. KVKK Madde 11 Kapsamındaki Haklarınız', '''
Veri sahibi olarak kişisel verilerinizin işlenip işlenmediğini öğrenme, bilgi talep etme, düzeltilmesini veya silinmesini isteme haklarına sahipsiniz. Taleplerinizi kayıtlı e-posta adresinizden kvkk@ParkZone.com adresine iletebilirsiniz.'''),
];

const List<_LegalSection> _privacyText = [
  _LegalSection('1. Amaç', '''
Bu Gizlilik Politikası, ParkZone uygulamasını kullanırken hangi bilgilerin toplandığını, nasıl kullanıldığını ve nasıl korunduğunu açıklar.'''),
  _LegalSection('2. Topladığımız Bilgiler', '''
Hesap oluştururken verdiğiniz ad, soyad, kullanıcı adı, e-posta ve plaka bilgileri; kullanım sırasında oluşan park yeri kayıtları ve anonim bildirim kayıtları işlenir. Konum bilgisi yalnızca siz izin verdiğinizde alınır.'''),
  _LegalSection('3. Diğer Kullanıcılara Görünürlük', '''
Adınız, soyadınız, kullanıcı adınız ve e-posta adresiniz diğer kullanıcılara gösterilmez. Bir sürücü size ulaşmak istediğinde bildirim yalnızca plakanız üzerinden anonim olarak iletilir.'''),
  _LegalSection('4. Güvenlik', '''
Şifreleriniz geri döndürülemez biçimde hashlenerek saklanır ve API oturumlarınız JWT ile korunur.'''),
];

const List<_LegalSection> _termsText = [
  _LegalSection('1. Hizmetin Kapsamı', '''
ParkZone; kullanıcıların park yerlerini kaydetmesine ve plaka üzerinden araç sahibine kişisel bilgileri paylaşmadan anonim bildirim göndermesine imkan veren bir platformdur.'''),
  _LegalSection('2. Hesap ve Doğru Bilgi', '''
Yalnızca size ait veya kullanma hakkınız bulunan aracın plakasını kaydedebilirsiniz. Aynı araca kısa süre içinde art arda bildirim gönderilmesi anti-spam kurallarıyla sınırlandırılır.'''),
  _LegalSection('3. Kullanım Kuralları', '''
• Diğer kullanıcılara hakaret, tehdit veya spam içerikli bildirim göndermek yasaktır.
• Araç kullanırken uygulamayı kullanmayınız; trafik kurallarına uymak sizin sorumluluğunuzdadır.'''),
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
        title: const Text(
          'Onay vermeden devam edilemez',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
        ),
        content: const Text(
          "Hesap oluşturmak için KVKK Aydınlatma Metni'ni okuyup onaylaman gerekiyor. Onay vermek istemezsen karşılama ekranına dönersin.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Metne dön',
              style: TextStyle(fontWeight: FontWeight.bold, color: Pz.blue),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const WelcomeAuthScreen()),
                (route) => false,
              );
            },
            child: const Text(
              'Karşılama ekranına dön',
              style: TextStyle(fontWeight: FontWeight.bold, color: Pz.err),
            ),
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
                      child: PzBackButton(onTap: () => Navigator.pop(context)),
                    ),
                  Expanded(
                    child: Text(
                      _title,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Pz.textOf(context),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 6, 24, 12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  kLegalDate,
                  style: TextStyle(fontSize: 12, color: Pz.subOf(context)),
                ),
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
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: Pz.textOf(context),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            s.body.trim(),
                            style: TextStyle(
                              fontSize: 13.5,
                              height: 1.55,
                              color: Pz.subOf(context),
                            ),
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
                            const Icon(
                              Icons.keyboard_double_arrow_down,
                              size: 18,
                              color: Pz.blue,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Onaylamak için metni sonuna kadar kaydır',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: Pz.subOf(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                    InkWell(
                      onTap: _atEnd
                          ? () => setState(() => _checked = !_checked)
                          : null,
                      child: Opacity(
                        opacity: _atEnd ? 1 : 0.45,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              _checked
                                  ? Icons.check_box
                                  : Icons.check_box_outline_blank,
                              size: 26,
                              color: _checked ? Pz.blue : Pz.subOf(context),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 3),
                                child: Text(
                                  "KVKK Aydınlatma Metni'ni okudum, anladım ve onaylıyorum.",
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Pz.textOf(context),
                                    height: 1.4,
                                  ),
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
                        onTap: _checked
                            ? () => Navigator.pop(context, true)
                            : () {},
                      ),
                    ),
                    TextButton(
                      onPressed: _decline,
                      child: Text(
                        'Kabul etmiyorum',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: Pz.subOf(context),
                        ),
                      ),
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
