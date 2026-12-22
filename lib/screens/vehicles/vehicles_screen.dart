import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/theme/pz_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/pz_widgets.dart';
import '../../models/vehicle.dart';
import '../../models/vehicle_maintenance.dart';
import '../../services/api_client.dart';
import 'vehicle_maintenance_sheet.dart';

void showVehicleQrDialog(BuildContext context, String plate) {
  final state = PzScope.read(context);
  final cleanPlate =
      plate.trim().replaceAll(RegExp(r'[\s-]+'), '').toUpperCase();
  final display = formatPlateDisplay(plate);
  final qrPayload = '${state.apiBaseUrl}/qr/$cleanPlate';

  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Center(
        child: Text(
          'ParkZone Dijital Cam QR Etiketi',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 17,
            color: Pz.textOf(context),
          ),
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
                QrImageView(
                  data: qrPayload,
                  version: QrVersions.auto,
                  size: 190,
                  backgroundColor: Colors.white,
                  errorCorrectionLevel: QrErrorCorrectLevel.M,
                  eyeStyle: const QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: Pz.navy,
                  ),
                  dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: Pz.navy,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Pz.blue,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    display,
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
          const SizedBox(height: 10),
          Text(
            qrPayload,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: Pz.subOf(context),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Telefon kamerasıyla okutulabilir gerçek QR kod. Diğer sürücüler kişisel bilgilerin gizli kalacak şekilde sana anonim bildirim gönderebilir.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Pz.subOf(context),
              height: 1.4,
            ),
          ),
        ],
      ),
      actions: [
        TextButton.icon(
          onPressed: () {
            Clipboard.setData(ClipboardData(text: qrPayload));
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('QR bağlantısı kopyalandı.')),
            );
          },
          icon: const Icon(Icons.copy, size: 16),
          label: const Text('Kopyala'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'Kapat',
            style: TextStyle(fontWeight: FontWeight.bold, color: Pz.blue),
          ),
        ),
      ],
    ),
  );
}

class VehiclesScreen extends StatefulWidget {
  const VehiclesScreen({super.key});

  @override
  State<VehiclesScreen> createState() => _VehiclesScreenState();
}

class _VehiclesScreenState extends State<VehiclesScreen> {
  bool _refreshing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  Future<void> _refresh() async {
    setState(() {
      _refreshing = true;
      _error = null;
    });
    try {
      await PzScope.read(context).refreshVehicles();
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Araçlar yüklenirken hata oluştu.');
      }
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  Future<void> _openAddDialog() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _AddVehicleSheet(),
    );
  }

  Future<void> _confirmDelete(VehicleModel vehicle) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Aracı sil?',
          style: TextStyle(fontWeight: FontWeight.w800, color: Pz.err),
        ),
        content: Text(
          '${formatPlateDisplay(vehicle.plate)} plakalı araç kaydını hesabından kaldırmak istiyor musun?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Sil',
              style: TextStyle(color: Pz.err, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      final msg = await PzScope.read(context).deleteVehicle(vehicle.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = PzScope.of(context);
    final vehicles = state.vehicles;
    final alerts = state.upcomingMaintenanceAlerts;

    return Scaffold(
      backgroundColor: Pz.bgOf(context),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 96),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  PzBackButton(onTap: () => Navigator.pop(context)),
                  IconButton(
                    onPressed: _refreshing ? null : _refresh,
                    tooltip: 'Yenile',
                    icon: _refreshing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(Icons.refresh, color: Pz.textOf(context)),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'Araçlarım',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                  color: Pz.textOf(context),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Kayıtlı plakalarına gelen tüm anonim park bildirimlerini alırsın. Ayrıca araç bilgilerini ve bakım tarihlerini girip 1 hafta önceden hatırlatma alabilirsin.',
                style: TextStyle(
                  fontSize: 14.5,
                  color: Pz.subOf(context),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 18),
              if (alerts.isNotEmpty) ...[
                for (final alert in alerts)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: (alert.isOverdue ? Pz.err : Pz.warning)
                          .withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: (alert.isOverdue ? Pz.err : Pz.warning)
                            .withValues(alpha: 0.5),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.notifications_active_outlined,
                          color: alert.isOverdue ? Pz.err : Pz.warning,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${formatPlateDisplay(alert.plate)} • ${alert.category}',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: Pz.textOf(context),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${alert.message} (${formatDateTr(alert.dueDate)})',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: Pz.subOf(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 6),
              ],
              if (_error != null) PzStatusBanner(message: _error!),
              if (vehicles.isEmpty && !_refreshing)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Pz.cardOf(context),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: Pz.lineOf(context)),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.directions_car_outlined,
                        size: 52,
                        color: Pz.blue,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Henüz kayıtlı aracın yok',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Pz.textOf(context),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Aracının plakasını ekleyerek hatalı park veya acil durumlarda anonim bildirim alabilirsin.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.5,
                          color: Pz.subOf(context),
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 18),
                      PzButton(
                        text: 'İlk Aracını Ekle',
                        onTap: _openAddDialog,
                      ),
                    ],
                  ),
                )
              else
                for (final vehicle in vehicles)
                  _VehicleCard(
                    vehicle: vehicle,
                    maintenance: state.getMaintenance(vehicle.id),
                    onQrTap: () => showVehicleQrDialog(context, vehicle.plate),
                    onMaintenanceTap: () =>
                        showVehicleMaintenanceSheet(context, vehicle),
                    onDeleteTap: () => _confirmDelete(vehicle),
                  ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddDialog,
        backgroundColor: Pz.blue,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text(
          'Araç Ekle',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _VehicleCard extends StatelessWidget {
  final VehicleModel vehicle;
  final VehicleMaintenance? maintenance;
  final VoidCallback onQrTap;
  final VoidCallback onMaintenanceTap;
  final VoidCallback onDeleteTap;

  const _VehicleCard({
    required this.vehicle,
    required this.maintenance,
    required this.onQrTap,
    required this.onMaintenanceTap,
    required this.onDeleteTap,
  });

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
    final alerts =
        maintenance?.getUpcomingAlerts(plate: vehicle.plate) ?? const [];
    final hasAlert = alerts.isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Pz.cardOf(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: hasAlert ? Pz.warning : Pz.lineOf(context),
          width: hasAlert ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.2 : 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // TR License Plate Badge
              Container(
                height: 40,
                decoration: BoxDecoration(
                  color: dark ? const Color(0xFF0F172A) : Colors.white,
                  border: Border.all(
                    color: dark ? Pz.darkAccent : Pz.darkBlue,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 24,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: Pz.darkBlue,
                        borderRadius: BorderRadius.horizontal(
                          left: Radius.circular(6),
                        ),
                      ),
                      child: const Text(
                        'TR',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        formatPlateDisplay(vehicle.plate),
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                          letterSpacing: 0.6,
                          color: Pz.textOf(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: onQrTap,
                tooltip: 'QR Etiketi',
                icon: Icon(Icons.qr_code_2, color: Pz.accentOf(context)),
              ),
              IconButton(
                onPressed: onDeleteTap,
                tooltip: 'Aracı Sil',
                icon: const Icon(Icons.delete_outline, color: Pz.err),
              ),
            ],
          ),
          if (vehicle.label != null || vehicle.createdAt != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                if (vehicle.label != null)
                  Expanded(
                    child: Text(
                      vehicle.label!,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Pz.textOf(context),
                      ),
                    ),
                  ),
                if (vehicle.createdAt != null)
                  Text(
                    'Kayıt: ${formatRelativeTime(vehicle.createdAt!)}',
                    style: TextStyle(fontSize: 12, color: Pz.subOf(context)),
                  ),
              ],
            ),
          ],
          if (maintenance != null &&
              (maintenance!.brandModel != null ||
                  maintenance!.lastServiceDate != null ||
                  maintenance!.nextServiceDate != null)) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: dark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Pz.lineOf(context)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (maintenance!.brandModel != null)
                    Text(
                      '${maintenance!.brandModel!}${maintenance!.year != null ? ' (${maintenance!.year})' : ''}${maintenance!.currentKm != null ? ' • ${maintenance!.currentKm} km' : ''}',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Pz.textOf(context),
                      ),
                    ),
                  if (maintenance!.lastServiceDate != null)
                    Text(
                      'Son bakım: ${formatDateTr(maintenance!.lastServiceDate!)}',
                      style: TextStyle(fontSize: 12, color: Pz.subOf(context)),
                    ),
                  if (maintenance!.nextServiceDate != null)
                    Text(
                      'Sonraki bakım: ${formatDateTr(maintenance!.nextServiceDate!)}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: hasAlert ? Pz.warning : Pz.accentOf(context),
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onMaintenanceTap,
              icon: const Icon(Icons.build_outlined, size: 18),
              label: Text(
                maintenance == null
                    ? 'Bakım & Araç Bilgisi Ekle'
                    : 'Bakım Bilgilerini Düzenle',
              ),
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddVehicleSheet extends StatefulWidget {
  const _AddVehicleSheet();

  @override
  State<_AddVehicleSheet> createState() => _AddVehicleSheetState();
}

class _AddVehicleSheetState extends State<_AddVehicleSheet> {
  final _form = GlobalKey<FormState>();
  final _plateCtrl = TextEditingController();
  final _labelCtrl = TextEditingController();

  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _plateCtrl.dispose();
    _labelCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await PzScope.read(context).addVehicle(
        plate: _plateCtrl.text,
        label: _labelCtrl.text.trim().isEmpty ? null : _labelCtrl.text,
      );
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Araç başarıyla eklendi.')),
      );
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Araç eklenirken bir hata oluştu.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(24, 16, 24, 24 + bottomInset),
      decoration: BoxDecoration(
        color: Pz.bgOf(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Pz.lineOf(context),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Yeni Araç Ekle',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Pz.textOf(context),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Plaka otomatik olarak standart formata (boşluk ve tire olmadan büyük harf) dönüştürülür.',
                style: TextStyle(fontSize: 13, color: Pz.subOf(context)),
              ),
              const SizedBox(height: 16),
              if (_error != null) PzStatusBanner(message: _error!),
              PzField(
                label: 'Araç Plakası',
                icon: Icons.directions_car_outlined,
                controller: _plateCtrl,
                hint: '06 XYZ 99',
                caps: TextCapitalization.characters,
                formatters: [UpperCaseFormatter()],
                validator: (v) => PzValidators.validatePlate(v, required: true),
              ),
              PzField(
                label: 'Araç Açıklaması (opsiyonel)',
                icon: Icons.sell_outlined,
                controller: _labelCtrl,
                hint: 'Siyah Hatchback',
                caps: TextCapitalization.sentences,
                validator: (v) => (v ?? '').trim().length > 100
                    ? 'Araç etiketi en fazla 100 karakter olabilir.'
                    : null,
              ),
              const SizedBox(height: 6),
              PzButton(
                text: 'Aracı Kaydet',
                loading: _loading,
                onTap: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
