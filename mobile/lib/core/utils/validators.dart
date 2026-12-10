/// Validation and normalization helpers mirroring backend/src/utils/validation.js.
class PzValidators {
  static final RegExp _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  static final RegExp _usernameRegex = RegExp(r'^[a-zA-Z0-9_.-]{3,50}$');
  static final RegExp _plateRegex = RegExp(r'^[A-Z0-9]{5,12}$');

  /// Normalizes a license plate by removing whitespace/dashes and uppercasing.
  static String normalizePlate(String plate) {
    return plate.trim().replaceAll(RegExp(r'[\s-]+'), '').toUpperCase();
  }

  static bool isValidPlate(String plate) {
    final normalized = normalizePlate(plate);
    return _plateRegex.hasMatch(normalized);
  }

  static bool isValidEmail(String email) {
    return _emailRegex.hasMatch(email.trim());
  }

  static bool isValidUsername(String username) {
    return _usernameRegex.hasMatch(username.trim());
  }

  static bool isValidPassword(String password) {
    return password.length >= 6;
  }

  static String? validateUsername(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Kullanıcı adı zorunludur.';
    if (!isValidUsername(v)) {
      return "3-50 karakter; harf, rakam, '.', '_', '-' kullanılabilir.";
    }
    return null;
  }

  static String? validateEmail(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'E-posta adresi zorunludur.';
    if (!isValidEmail(v)) return 'Geçerli bir e-posta adresi gir.';
    return null;
  }

  static String? validatePassword(String? value) {
    final v = value ?? '';
    if (v.length < 6) return 'Şifren en az 6 karakter olmalı.';
    return null;
  }

  static String? validateRequiredName(String? value, String label) {
    if ((value ?? '').trim().isEmpty) return '$label alanı zorunludur.';
    return null;
  }

  static String? validatePlate(String? value, {bool required = true}) {
    final raw = (value ?? '').trim();
    if (raw.isEmpty) {
      return required ? 'Plaka bilgisi zorunludur.' : null;
    }
    if (!isValidPlate(raw)) {
      return 'Geçerli bir plaka gir (5-12 harf/rakam, örn. 34 ABC 123).';
    }
    return null;
  }
}
