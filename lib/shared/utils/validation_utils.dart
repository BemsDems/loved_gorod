/// Универсальный класс для локальной валидации полей ввода на UI.
class ValidationUtils {
  ValidationUtils._();

  /// Валидация Email
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Введите email';
    }
    // Простая проверка формата через RegExp
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Некорректный формат email';
    }
    return null;
  }

  /// Валидация Пароля
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Введите пароль';
    }
    if (value.length < 6) {
      return 'Пароль должен быть не менее 6 символов';
    }
    return null;
  }

  /// Валидация Имени
  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Введите имя';
    }
    if (value.trim().length < 2) {
      return 'Имя слишком короткое';
    }
    return null;
  }
}
