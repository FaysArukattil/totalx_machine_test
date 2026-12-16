class Validators {
  Validators._();

  static final _nameChars = RegExp(r"^[a-zA-Z0-9\s.'-]+$");
  static final _hasLetter = RegExp(r'[a-zA-Z]');
  static final _phoneRegex = RegExp(r'^[0-9]{10}$');
  static final _ageRegex = RegExp(r'^[1-9][0-9]{0,2}$');

  static String? name(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Enter a name';
    if (trimmed.length < 2) return 'Name must be at least 2 characters';
    if (!_hasLetter.hasMatch(trimmed)) {
      return 'Name cannot be numbers only';
    }
    if (!_nameChars.hasMatch(trimmed)) {
      return 'Enter a valid name';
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
