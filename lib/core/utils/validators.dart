class Validators {
  Validators._();

  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) return 'Enter a name';
    return null;
  }

  static String? phone(String? value) {
    if (!RegExp(r'^[0-9]{10}$').hasMatch(value?.trim() ?? '')) {
      return 'Enter a 10 digit phone number';
    }
    return null;
  }

  static String? age(String? value) {
    final age = int.tryParse(value?.trim() ?? '');
    if (age == null || age < 1 || age > 120) return 'Enter a valid age';
    return null;
  }
}
