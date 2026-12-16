class Validators {
  Validators._();

  static final _nameChars = RegExp(r"^[a-zA-Z\s.'-]+$");
  static final _hasLetter = RegExp(r'[a-zA-Z]');
  static final _phoneRegex = RegExp(r'^[6-9][0-9]{9}$');
  static final _ageRegex = RegExp(r'^[1-9][0-9]{0,2}$');

  static String? name(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Enter a name';
    if (trimmed.length < 2) return 'Name must be at least 2 characters';
    if (!_nameChars.hasMatch(trimmed) || !_hasLetter.hasMatch(trimmed)) {
      return 'Enter a valid name (letters only)';
    }
    return null;
  }

  static String? phone(String? value) {
    final trimmed = value?.trim() ?? '';
    if (!_phoneRegex.hasMatch(trimmed)) {
      return 'Enter a valid 10-digit mobile number';
    }
    return null;
  }

  static String? age(String? value) {
    final trimmed = value?.trim() ?? '';
    if (!_ageRegex.hasMatch(trimmed)) return 'Enter a valid age (1-120)';
    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed < 1 || parsed > 120) {
      return 'Enter a valid age (1-120)';
    }
    return null;
  }
}
