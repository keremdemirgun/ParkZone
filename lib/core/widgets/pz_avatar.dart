import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/vehicle_avatar.dart';
import '../theme/pz_theme.dart';
import 'pz_widgets.dart';

/// Displays either the user's chosen profile photo or their selected vehicle
/// body-type icon.
class PzAvatarWidget extends StatelessWidget {
  final double size;
  final bool isCircle;
  final Color? backgroundColor;
  final Color? iconColor;
  final Color? borderColor;
  final double borderWidth;

  const PzAvatarWidget({
    super.key,
    this.size = 54,
    this.isCircle = true,
    this.backgroundColor,
    this.iconColor,
    this.borderColor,
    this.borderWidth = 2,
  });

  @override
  Widget build(BuildContext context) {
    final state = PzScope.of(context);
    final path = state.profileImagePath;
    final hasFile = path != null && path.isNotEmpty && (kIsWeb || File(path).existsSync());
    final radius = isCircle ? size / 2 : size * 0.32;
    final bodyType = state.avatarBodyType;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor ?? bodyType.color.withValues(alpha: 0.18),
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle ? null : BorderRadius.circular(radius),
        border: borderColor != null
            ? Border.all(color: borderColor!, width: borderWidth)
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: hasFile
            ? (kIsWeb
                ? Image.network(
                    path,
                    width: size,
                    height: size,
                    fit: BoxFit.cover,
                  )
                : Image.file(
                    File(path),
                    width: size,
                    height: size,
                    fit: BoxFit.cover,
                  ))
            : Center(
                child: Icon(
                  bodyType.icon,
                  color: iconColor ?? Colors.white,
                  size: size * 0.54,
                ),
              ),
      ),
    );
  }
}

Future<void> showAvatarPickerSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _AvatarPickerSheet(),
  );
}

class _AvatarPickerSheet extends StatefulWidget {
  const _AvatarPickerSheet();

  @override
  State<_AvatarPickerSheet> createState() => _AvatarPickerSheetState();
}

class _AvatarPickerSheetState extends State<_AvatarPickerSheet> {
  final _picker = ImagePicker();
  bool _picking = false;

  Future<void> _pickImage(ImageSource source) async {
    setState(() => _picking = true);
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 640,
        maxHeight: 640,
        imageQuality: 85,
      );
      if (file == null || !mounted) return;
      await PzScope.read(context).setProfileImagePath(file.path);
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil fotoğrafı güncellendi.')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Fotoğraf seçilemedi. Galeri/kamera iznini kontrol et.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _selectBodyType(VehicleBodyType type) async {
    final state = PzScope.read(context);
    await state.setAvatarBodyType(type);
    await state.setProfileImagePath(null);
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${type.labelTr} ikonu seçildi.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = PzScope.of(context);
    final selectedType = state.avatarBodyType;
    final hasPhoto = state.profileImagePath != null &&
        state.profileImagePath!.isNotEmpty &&
        (kIsWeb || File(state.profileImagePath!).existsSync());

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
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
              'Profil Resmi & Araç İkonu',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: Pz.textOf(context),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'İstersen kendi fotoğrafını yükle, istersen aracının kasa modeline uygun ikonu kullan.',
              style: TextStyle(
                fontSize: 13.5,
                color: Pz.subOf(context),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed:
                        _picking ? null : () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined, size: 19),
                    label: const Text('Galeriden Seç'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed:
                        _picking ? null : () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt_outlined, size: 19),
                    label: const Text('Fotoğraf Çek'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (hasPhoto) ...[
              const SizedBox(height: 8),
              Center(
                child: TextButton.icon(
                  onPressed: () async {
                    await PzScope.read(context).setProfileImagePath(null);
                    if (context.mounted) Navigator.pop(context);
                  },
                  icon: const Icon(Icons.delete_outline,
                      color: Pz.err, size: 18),
                  label: const Text(
                    'Fotoğrafı kaldır ve ikona dön',
                    style: TextStyle(color: Pz.err),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 18),
            Text(
              'Araç Kasa Modelleri',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: Pz.textOf(context),
              ),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: VehicleBodyType.values.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.05,
              ),
              itemBuilder: (context, index) {
                final type = VehicleBodyType.values[index];
                final active = !hasPhoto && selectedType == type;
                return InkWell(
                  onTap: () => _selectBodyType(type),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    decoration: BoxDecoration(
                      color: active
                          ? type.color.withValues(alpha: 0.14)
                          : Pz.cardOf(context),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: active ? type.color : Pz.lineOf(context),
                        width: active ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: type.color,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(type.icon, color: Colors.white, size: 22),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          type.labelTr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: active ? type.color : Pz.textOf(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
