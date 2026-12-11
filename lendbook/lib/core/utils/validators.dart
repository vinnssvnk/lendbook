class Validators{

  Validators._();

  static final _emailRegExp = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? name(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return "Введіть ім'я";
    if (text.length < 2) return "Ім'я надто коротке";
    return null;
  }

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Введіть email';
    if (!_emailRegExp.hasMatch(text)) return 'Некоректний формат email';
    return null;
  }

  static String? newPassword(String? value) {
    if (value == null || value.isEmpty) return 'Введіть пароль';
    if (value.length < 8) return 'Пароль має містити щонайменше 8 символів';
    final hasLetter = RegExp(r'\p{L}', unicode: true).hasMatch(value);
    final hasDigit = RegExp(r'\d').hasMatch(value);
    if (!hasLetter || !hasDigit) return 'Пароль має містити літери та цифри';
    return null;
  }

  static String? passwordRequired(String? value) {
    if (value == null || value.isEmpty) return 'Введіть пароль';
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) return 'Повторіть пароль';
    if (value != password) return 'Паролі не збігаються';
    return null;
  }

  static String? httpsUrl(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final uri = Uri.tryParse(text);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      return 'Вкажіть посилання, що починається з https://';
    }
    return null;
  }
}
