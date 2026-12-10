import 'package:flutter/services.dart';

class UpperCaseFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return newValue.copyWith(text: newValue.text.toUpperCase());
  }
}

/// Formats a normalized plate like 34ABC123 into a readable display string if standard TR pattern,
/// otherwise returns the uppercase normalized string.
String formatPlateDisplay(String plate) {
  final clean = plate.trim().replaceAll(RegExp(r'[\s-]+'), '').toUpperCase();
  final trMatch = RegExp(r'^(\d{2})([A-Z]{1,3})(\d{2,5})$').firstMatch(clean);
  if (trMatch != null) {
    return '${trMatch.group(1)} ${trMatch.group(2)} ${trMatch.group(3)}';
  }
  return clean;
}

String formatRelativeTime(DateTime dateTime) {
  final local = dateTime.toLocal();
  final diff = DateTime.now().difference(local);

  if (diff.inSeconds < 45) return 'Az önce';
  if (diff.inMinutes < 60) return '${diff.inMinutes} dk önce';
  if (diff.inHours < 24) return '${diff.inHours} sa önce';
  if (diff.inDays < 7) return '${diff.inDays} gün önce';

  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(local.day)}.${two(local.month)}.${local.year} ${two(local.hour)}:${two(local.minute)}';
}
