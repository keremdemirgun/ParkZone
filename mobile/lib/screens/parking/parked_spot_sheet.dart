import 'package:flutter/material.dart';

import '../../core/theme/pz_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/pz_widgets.dart';
import '../../models/parked_spot.dart';

class ParkedSpotSheet extends StatefulWidget {
  final double currentLat;
  final double currentLng;
  final String currentAddress;
  final VoidCallback? onFocusParkedSpot;

  const ParkedSpotSheet({
    super.key,
    required this.currentLat,
    required this.currentLng,
    required this.currentAddress,
    this.onFocusParkedSpot,
  });

  @override
  State<ParkedSpotSheet> createState() => _ParkedSpotSheetState();
}

class _ParkedSpotSheetState extends State<ParkedSpotSheet> {
  final _noteCtrl = TextEditingController();
  String? _selectedPlate;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = PzScope.read(context);
      final spot = state.parkedSpot;
      if (spot?.note != null) {
        _noteCtrl.text = spot!.note!;
      }
      setState(() {
        _selectedPlate = spot?.plate ?? state.primaryPlate;
      });
    });
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveCurrentSpot() async {
    setState(() => _saving = true);
    final state = PzScope.read(context);
    final spot = ParkedSpot(
      latitude: widget.currentLat,
      longitude: widget.currentLng,
      address: widget.currentAddress.isEmpty
          ? '${widget.currentLat.toStringAsFixed(5)}, ${widget.currentLng.toStringAsFixed(5)}'
          : widget.currentAddress,
      note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
      plate: _selectedPlate,
      savedAt: DateTime.now(),
    );
    await state.saveParkedSpot(spot);
    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Park yerin kaydedildi.')),
    );
  }

  Future<void> _clearSpot() async {
    await PzScope.read(context).clearParkedSpot();
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Park yeri kaydı temizlendi.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = PzScope.of(context);
    final spot = state.parkedSpot;
    final vehicles = state.vehicles;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(24, 16, 24, 24 + bottomInset),
      decoration: BoxDecoration(
        color: Pz.bgOf(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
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
              'Park Yerim',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Pz.textOf(context),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Aracını park ettiğin konumu kaydet, dilediğinde haritada tek dokunuşla bul.',
              style: TextStyle(fontSize: 13.5, color: Pz.subOf(context)),
            ),
            const SizedBox(height: 18),
            if (spot != null) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Pz.cardOf(context),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Pz.blue.withValues(alpha: 0.35)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Pz.blue.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.local_parking,
                            color: Pz.blue,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Kayıtlı Park Konumu',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: Pz.textOf(context),
                                ),
                              ),
                              Text(
                                formatRelativeTime(spot.savedAt),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Pz.subOf(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (spot.plate != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Pz.blue,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              formatPlateDisplay(spot.plate!),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      spot.address,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: Pz.textOf(context),
                      ),
                    ),
                    if (spot.note != null && spot.note!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Not: ${spot.note}',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Pz.subOf(context),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              widget.onFocusParkedSpot?.call();
                            },
                            icon: const Icon(Icons.my_location, size: 18),
                            label: const Text('Haritada Göster'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton.icon(
                          onPressed: _clearSpot,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Pz.err,
                            side: const BorderSide(color: Pz.err),
                          ),
                          icon: const Icon(Icons.delete_outline, size: 18),
                          label: const Text('Temizle'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            if (vehicles.isNotEmpty) ...[
              Text(
                'Araç Seç (opsiyonel)',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Pz.textOf(context),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final v in vehicles)
                    ChoiceChip(
                      label: Text(formatPlateDisplay(v.plate)),
                      selected: _selectedPlate == v.plate,
                      onSelected: (selected) {
                        setState(() {
                          _selectedPlate = selected ? v.plate : null;
                        });
                      },
                    ),
                ],
              ),
              const SizedBox(height: 14),
            ],
            PzField(
              label: 'Park Notu (opsiyonel)',
              icon: Icons.edit_note,
              controller: _noteCtrl,
              hint: 'Örn: B2 katı, yeşil kolon yanı',
              maxLength: 120,
            ),
            PzButton(
              text: spot == null
                  ? 'Mevcut Konumu Park Yeri Yap'
                  : 'Mevcut Konumla Güncelle',
              loading: _saving,
              onTap: _saveCurrentSpot,
            ),
          ],
        ),
      ),
    );
  }
}
