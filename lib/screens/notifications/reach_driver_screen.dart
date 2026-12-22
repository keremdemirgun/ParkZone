import 'package:flutter/material.dart';

import '../../core/theme/pz_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/pz_widgets.dart';
import '../../models/notification_item.dart';
import '../../models/vehicle.dart';
import '../../services/api_client.dart';
import 'notifications_screen.dart';

class ReachDriverScreen extends StatefulWidget {
  final String? initialLocationNote;
  const ReachDriverScreen({super.key, this.initialLocationNote});

  @override
  State<ReachDriverScreen> createState() => _ReachDriverScreenState();
}

class _ReachDriverScreenState extends State<ReachDriverScreen> {
  final _form = GlobalKey<FormState>();
  final _plateCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();

  NotificationType _selectedType = NotificationType.blocking;
  bool _messageCustomized = false;
  bool _checkingPlate = false;
  bool _sending = false;
  PlateCheckResult? _plateCheck;
  String? _error;
  String? _successMessage;

  @override
  void initState() {
    super.initState();
    _messageCtrl.text = _selectedType.defaultMessage;
    if (widget.initialLocationNote != null &&
        widget.initialLocationNote!.trim().isNotEmpty) {
      _locationCtrl.text = widget.initialLocationNote!.trim();
    }
  }

  @override
  void dispose() {
    _plateCtrl.dispose();
    _locationCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  void _selectType(NotificationType type) {
    setState(() {
      _selectedType = type;
      if (!_messageCustomized || _messageCtrl.text.trim().isEmpty) {
        _messageCtrl.text = type.defaultMessage;
        _messageCustomized = false;
      }
    });
  }

  Future<void> _checkPlate() async {
    final plateErr = PzValidators.validatePlate(_plateCtrl.text, required: true);
    if (plateErr != null) {
      setState(() {
        _error = plateErr;
        _plateCheck = null;
      });
      return;
    }
    setState(() {
      _checkingPlate = true;
      _error = null;
      _plateCheck = null;
      _successMessage = null;
    });

    try {
      final result = await PzScope.read(context).checkPlate(_plateCtrl.text);
      if (!mounted) return;
      setState(() => _plateCheck = result);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Plaka sorgulanırken bir hata oluştu.');
      }
    } finally {
      if (mounted) setState(() => _checkingPlate = false);
    }
  }

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _sending = true;
      _error = null;
      _successMessage = null;
    });

    try {
      final res = await PzScope.read(context).sendNotification(
        plate: _plateCtrl.text,
        type: _selectedType,
        message: _messageCtrl.text,
        locationNote: _locationCtrl.text,
      );
      if (!mounted) return;
      setState(() {
        _successMessage =
            '${res.message} (${formatPlateDisplay(res.notification.plate)})';
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Bildirim gönderilirken bir hata oluştu.');
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  IconData _iconForType(NotificationType type) {
    switch (type) {
      case NotificationType.blocking:
        return Icons.block;
      case NotificationType.wrongPark:
        return Icons.local_parking;
      case NotificationType.lightsOn:
        return Icons.lightbulb_outline;
      case NotificationType.emergency:
        return Icons.warning_amber_rounded;
      case NotificationType.other:
        return Icons.chat_bubble_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return PzPage(
      title: 'Sürücüye Ulaş',
      sub: 'Plakayı girerek araç sahibine kişisel bilgilerin gizli kalacak şekilde anında anonim park bildirimi gönder.',
      onBack: () => Navigator.pop(context),
      trailing: TextButton.icon(
        onPressed: () => pzPush(context, const NotificationsScreen()),
        icon: const Icon(Icons.history, size: 18),
        label: const Text('Geçmiş'),
      ),
      children: [
        if (_error != null) PzStatusBanner(message: _error!),
        if (_successMessage != null) ...[
          PzStatusBanner(
            message: _successMessage!,
            isError: false,
            isSuccess: true,
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: OutlinedButton.icon(
              onPressed: () => pzPush(context, const NotificationsScreen()),
              icon: const Icon(Icons.forum_outlined, size: 18),
              label: const Text('Gönderilen Bildirimleri Gör'),
            ),
          ),
        ],
        Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PzField(
                label: 'Hedef Araç Plakası',
                icon: Icons.directions_car_outlined,
                controller: _plateCtrl,
                hint: '34 ABC 123',
                caps: TextCapitalization.characters,
                formatters: [UpperCaseFormatter()],
                onChanged: (_) {
                  if (_plateCheck != null) {
                    setState(() => _plateCheck = null);
                  }
                },
                validator: (v) =>
                    PzValidators.validatePlate(v, required: true),
              ),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _checkingPlate ? null : _checkPlate,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: _checkingPlate
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.verified_user_outlined, size: 18),
                      label: const Text('Plaka Kayıtlı mı Kontrol Et'),
                    ),
                  ),
                ],
              ),
              if (_plateCheck != null) ...[
                const SizedBox(height: 12),
                PzStatusBanner(
                  isSuccess: _plateCheck!.registered,
                  isError: !_plateCheck!.registered,
                  message: _plateCheck!.registered
                      ? '${formatPlateDisplay(_plateCheck!.plate)} ParkZone sisteminde kayıtlı. Sahip bilgisi gizli tutularak bildirim gönderebilirsin.'
                      : '${formatPlateDisplay(_plateCheck!.plate)} henüz ParkZone sisteminde kayıtlı değil.',
                ),
              ],
              const SizedBox(height: 20),
              Text(
                'Bildirim Tipi',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Pz.textOf(context),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final type in NotificationType.values)
                    ChoiceChip(
                      avatar: Icon(
                        _iconForType(type),
                        size: 16,
                        color: _selectedType == type
                            ? Colors.white
                            : Pz.accentOf(context),
                      ),
                      label: Text(type.titleTr),
                      selected: _selectedType == type,
                      selectedColor: Pz.blue,
                      labelStyle: TextStyle(
                        color: _selectedType == type
                            ? Colors.white
                            : Pz.textOf(context),
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) => _selectType(type),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              PzField(
                label: 'Konum Notu (opsiyonel)',
                icon: Icons.location_on_outlined,
                controller: _locationCtrl,
                hint: 'A Blok otopark çıkışı',
                maxLength: 255,
                validator: (v) => (v ?? '').trim().length > 255
                    ? 'Konum notu en fazla 255 karakter olabilir.'
                    : null,
              ),
              PzField(
                label: 'Mesaj (en fazla 500 karakter)',
                icon: Icons.message_outlined,
                controller: _messageCtrl,
                hint: _selectedType.defaultMessage,
                maxLines: 3,
                maxLength: 500,
                onChanged: (_) => _messageCustomized = true,
                validator: (v) => (v ?? '').trim().length > 500
                    ? 'Mesaj en fazla 500 karakter olabilir.'
                    : null,
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        PzButton(
          text: 'Anonim Bildirim Gönder',
          loading: _sending,
          onTap: _send,
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Pz.cardOf(context),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Pz.lineOf(context)),
          ),
          child: Row(
            children: [
              Icon(Icons.shield_outlined, color: Pz.accentOf(context), size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Gizlilik koruması: Adın, e-postan ve araç bilgilerin karşı sürücüyle paylaşılmaz. Aynı araca 2 dakika içinde tekrar bildirim atılamaz.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Pz.subOf(context),
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
