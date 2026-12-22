import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/pz_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/pz_widgets.dart';
import '../../models/vehicle.dart';
import '../../models/vehicle_maintenance.dart';

Future<void> showVehicleMaintenanceSheet(
  BuildContext context,
  VehicleModel vehicle,
) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _VehicleMaintenanceSheet(vehicle: vehicle),
  );
}

class _VehicleMaintenanceSheet extends StatefulWidget {
  final VehicleModel vehicle;
  const _VehicleMaintenanceSheet({required this.vehicle});

  @override
  State<_VehicleMaintenanceSheet> createState() =>
      _VehicleMaintenanceSheetState();
}

class _VehicleMaintenanceSheetState extends State<_VehicleMaintenanceSheet> {
  final _brandCtrl = TextEditingController();
  final _yearCtrl = TextEditingController();
  final _kmCtrl = TextEditingController();
  final _nextKmCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  DateTime? _lastServiceDate;
  DateTime? _nextServiceDate;
  DateTime? _inspectionDate;
  DateTime? _insuranceDate;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final existing =
        PzScope.read(context).getMaintenance(widget.vehicle.id);
    if (existing != null) {
      _brandCtrl.text = existing.brandModel ?? '';
      _yearCtrl.text = existing.year?.toString() ?? '';
      _kmCtrl.text = existing.currentKm?.toString() ?? '';
      _nextKmCtrl.text = existing.nextServiceKm?.toString() ?? '';
      _notesCtrl.text = existing.notes ?? '';
      _lastServiceDate = existing.lastServiceDate;
      _nextServiceDate = existing.nextServiceDate;
      _inspectionDate = existing.inspectionDate;
      _insuranceDate = existing.insuranceDate;
    }
  }

  @override
  void dispose() {
    _brandCtrl.dispose();
    _yearCtrl.dispose();
    _kmCtrl.dispose();
    _nextKmCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate({
    required DateTime? initial,
    required ValueChanged<DateTime> onSelected,
  }) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial ?? now,
      firstDate: DateTime(now.year - 10),
      lastDate: DateTime(now.year + 10),
      locale: const Locale('tr', 'TR'),
    );
    if (picked != null && mounted) {
      setState(() => onSelected(picked));
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final record = VehicleMaintenance(
      vehicleId: widget.vehicle.id,
      brandModel: _brandCtrl.text.trim(),
      year: int.tryParse(_yearCtrl.text.trim()),
      currentKm: int.tryParse(_kmCtrl.text.trim()),
      nextServiceKm: int.tryParse(_nextKmCtrl.text.trim()),
      lastServiceDate: _lastServiceDate,
      nextServiceDate: _nextServiceDate,
      inspectionDate: _inspectionDate,
      insuranceDate: _insuranceDate,
      notes: _notesCtrl.text.trim(),
    );
    await PzScope.read(context).saveMaintenance(record);
    if (!mounted) return;
    Navigator.pop(context);
    final alerts = record.getUpcomingAlerts(plate: widget.vehicle.plate);
    final msg = alerts.isNotEmpty
        ? 'Kaydedildi! Hatırlatma: ${alerts.first.message}'
        : 'Araç bakım bilgileri kaydedildi. Vakti gelmeden 1 hafta önce uyarı alacaksın.';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Widget _dateTile({
    required String label,
    required IconData icon,
    required DateTime? date,
    required VoidCallback onTap,
    required VoidCallback onClear,
  }) {
    final hasDate = date != null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: Pz.cardOf(context),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Pz.lineOf(context)),
          ),
          child: Row(
            children: [
              Icon(icon, color: Pz.blue, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Pz.subOf(context),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hasDate ? formatDateTr(date) : 'Tarih seç',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: hasDate ? Pz.textOf(context) : Pz.subOf(context),
                      ),
                    ),
                  ],
                ),
              ),
              if (hasDate)
                IconButton(
                  onPressed: onClear,
                  icon: const Icon(Icons.close, size: 18),
                  tooltip: 'Temizle',
                )
              else
                Icon(Icons.calendar_today_outlined,
                    size: 18, color: Pz.subOf(context)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      padding: EdgeInsets.fromLTRB(24, 16, 24, 24 + bottomInset),
      decoration: BoxDecoration(
        color: Pz.bgOf(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Column(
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
            const SizedBox(height: 16),
            Text(
              'Araç Bilgisi & Bakım Takibi',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: Pz.textOf(context),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${formatPlateDisplay(widget.vehicle.plate)} • Tarihlerden 1 hafta önce hatırlatma gösterilir.',
              style: TextStyle(fontSize: 13, color: Pz.subOf(context)),
            ),
            const SizedBox(height: 16),
            PzField(
              label: 'Marka / Model',
              icon: Icons.directions_car_outlined,
              controller: _brandCtrl,
              hint: 'Örn: Volkswagen Golf 1.5 TSI',
              caps: TextCapitalization.words,
            ),
            Row(
              children: [
                Expanded(
                  child: PzField(
                    label: 'Model Yılı',
                    icon: Icons.calendar_month_outlined,
                    controller: _yearCtrl,
                    hint: '2021',
                    keyboard: TextInputType.number,
                    formatters: [FilteringTextInputFormatter.digitsOnly],
                    maxLength: 4,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PzField(
                    label: 'Güncel KM',
                    icon: Icons.speed_outlined,
                    controller: _kmCtrl,
                    hint: '85000',
                    keyboard: TextInputType.number,
                    formatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ),
              ],
            ),
            _dateTile(
              label: 'Son Bakım Tarihi',
              icon: Icons.build_outlined,
              date: _lastServiceDate,
              onTap: () => _pickDate(
                initial: _lastServiceDate,
                onSelected: (d) {
                  _lastServiceDate = d;
                  // Sonraki bakım tarihi girilmediyse otomatik 1 yıl sonrasını öner
                  _nextServiceDate ??= DateTime(d.year + 1, d.month, d.day);
                },
              ),
              onClear: () => setState(() => _lastServiceDate = null),
            ),
            _dateTile(
              label: 'Sonraki Bakım Tarihi (1 hafta önce uyarır)',
              icon: Icons.event_available_outlined,
              date: _nextServiceDate,
              onTap: () => _pickDate(
                initial: _nextServiceDate,
                onSelected: (d) => _nextServiceDate = d,
              ),
              onClear: () => setState(() => _nextServiceDate = null),
            ),
            PzField(
              label: 'Sonraki Bakım KM (opsiyonel)',
              icon: Icons.av_timer_outlined,
              controller: _nextKmCtrl,
              hint: '100000',
              keyboard: TextInputType.number,
              formatters: [FilteringTextInputFormatter.digitsOnly],
            ),
            _dateTile(
              label: 'Muayene Bitiş Tarihi',
              icon: Icons.fact_check_outlined,
              date: _inspectionDate,
              onTap: () => _pickDate(
                initial: _inspectionDate,
                onSelected: (d) => _inspectionDate = d,
              ),
              onClear: () => setState(() => _inspectionDate = null),
            ),
            _dateTile(
              label: 'Sigorta / Kasko Bitiş Tarihi',
              icon: Icons.shield_outlined,
              date: _insuranceDate,
              onTap: () => _pickDate(
                initial: _insuranceDate,
                onSelected: (d) => _insuranceDate = d,
              ),
              onClear: () => setState(() => _insuranceDate = null),
            ),
            PzField(
              label: 'Bakım Notları',
              icon: Icons.notes_outlined,
              controller: _notesCtrl,
              hint: 'Yağ, hava/polen filtresi, fren balatası...',
              maxLines: 2,
              caps: TextCapitalization.sentences,
            ),
            const SizedBox(height: 6),
            PzButton(
              text: 'Bakım Bilgilerini Kaydet',
              loading: _saving,
              onTap: _save,
            ),
          ],
        ),
      ),
    );
  }
}
