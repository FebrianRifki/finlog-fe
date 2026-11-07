/// Local form validators mirroring the backend validation rules documented in
/// `API_DOCUMENTATION.md`.
abstract class FormValidators {
  FormValidators._();

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? required(String? value, {String label = 'Field ini'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi';
    }
    return null;
  }

  static String? maxLength(
    String? value, {
    required int max,
    String label = 'Field ini',
  }) {
    if (value != null && value.trim().length > max) {
      return '$label maksimal $max karakter';
    }
    return null;
  }

  static String? email(String? value) {
    final requiredError = required(value, label: 'Email');
    if (requiredError != null) {
      return requiredError;
    }
    if (!_emailPattern.hasMatch(value!.trim())) {
      return 'Format email tidak valid';
    }
    return null;
  }

  static String? password(String? value) {
    final requiredError = required(value, label: 'Kata sandi');
    if (requiredError != null) {
      return requiredError;
    }
    if (value!.length < 8) {
      return 'Kata sandi minimal 8 karakter';
    }
    return null;
  }

  static String? passwordConfirmation(String? value, String password) {
    final requiredError = required(value, label: 'Konfirmasi kata sandi');
    if (requiredError != null) {
      return requiredError;
    }
    if (value != password) {
      return 'Konfirmasi kata sandi tidak cocok';
    }
    return null;
  }

  static String? name(String? value, {String label = 'Nama'}) {
    final requiredError = required(value, label: label);
    if (requiredError != null) {
      return requiredError;
    }
    return maxLength(value, max: 255, label: label);
  }

  /// Backend amounts are unsigned integers (smallest currency unit).
  ///
  /// Amount fields use [ThousandsInputFormatter], so a valid value is either a
  /// plain digit run or a digit run with dot thousands separators.
  static String? amount(String? value, {String label = 'Jumlah'}) {
    final requiredError = required(value, label: label);
    if (requiredError != null) {
      return requiredError;
    }

    final raw = value!.trim();
    if (!RegExp(r'^\d+$|^\d{1,3}(\.\d{3})+$').hasMatch(raw)) {
      return '$label harus berupa angka bulat';
    }

    final parsed = int.tryParse(raw.replaceAll('.', ''));
    if (parsed == null) {
      return '$label harus berupa angka bulat';
    }
    if (parsed < 0) {
      return '$label tidak boleh negatif';
    }
    return null;
  }

  static String? date(String? value, {String label = 'Tanggal'}) {
    final requiredError = required(value, label: label);
    if (requiredError != null) {
      return requiredError;
    }
    if (DateTime.tryParse(value!.trim()) == null) {
      return 'Format $label tidak valid (YYYY-MM-DD)';
    }
    return null;
  }

  static String? monthPeriod(String? value) {
    final requiredError = required(value, label: 'Periode');
    if (requiredError != null) {
      return requiredError;
    }
    if (!RegExp(r'^\d{4}-\d{2}(-\d{2})?$').hasMatch(value!.trim())) {
      return 'Format periode harus YYYY-MM atau YYYY-MM-DD';
    }
    return null;
  }
}
