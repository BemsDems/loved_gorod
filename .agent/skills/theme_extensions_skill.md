---
description: Реализация масштабируемой дизайн-системы через ThemeExtension в Flutter.
---
# Паттерн: Custom Theme Extensions

## 1. Описание и назначение
Паттерн позволяет создавать проектно-специфичные дизайн-токены (цвета, типографику), которые не укладываются в стандартные слоты `ColorScheme` и `TextTheme` Material 3. `ThemeExtension` даёт строгую семантику цветам и типографике, доступных из любого виджета через `Theme.of(context)`.

## 2. Строгие правила (Constraints)
- **ПРАВИЛО:** Все проектные цвета объявляются в `ThemeExtension` — с семантическими именами (`textPrimary`, `bgBody`, `actionHover`).
- **ПРАВИЛО:** Стандартные слоты `ColorScheme` (например, `surface`, `primary`) маппятся из значений `ThemeExtension` для совместимости со стандартными Material-виджетами.
- **ПРАВИЛО:** Каждый `ThemeExtension` обязан реализовывать `copyWith()` и `lerp()` — иначе hot-reload и смена темы будут работать некорректно.
- **ПРАВИЛО:** В UI-виджетах цвета получаются только через `Theme.of(context).extension<CustomColorsExtensions>()!`. Не из переменных, не хардкодом.
- **ЗАПРЕЩЕНО:** Использовать `Color(0xFF...)` напрямую в виджетах (`lib/features/.../presentation/...`).
- **ЗАПРЕЩЕНО:** Впихивать семантически несовместимые дизайн-токены в стандартные слоты `ColorScheme` (например, использовать `onSurface` для цвета кнопки ховера).

## 3. Эталонный код (Reference Implementation)

### CustomColorsExtensions (lib/shared/theme/theme_extensions.dart)
```dart
import 'package:flutter/material.dart';

class CustomColorsExtensions extends ThemeExtension<CustomColorsExtensions> {
  const CustomColorsExtensions._({
    required this.textPrimary,
    required this.actionHover,
    required this.bgBody,
  });

  final Color textPrimary;
  final Color actionHover;
  final Color bgBody;

  // Светлая тема — единственный источник истины о значениях токенов
  static const light = CustomColorsExtensions._(
    textPrimary: Color(0xDE4C4E64),
    actionHover: Color(0x0D4C4E64),
    bgBody: Color(0xFFF6F7FF),
  );

  @override
  CustomColorsExtensions copyWith({
    Color? textPrimary,
    Color? actionHover,
    Color? bgBody,
  }) =>
      CustomColorsExtensions._(
        textPrimary: textPrimary ?? this.textPrimary,
        actionHover: actionHover ?? this.actionHover,
        bgBody: bgBody ?? this.bgBody,
      );

  @override
  CustomColorsExtensions lerp(
    covariant ThemeExtension<CustomColorsExtensions>? other,
    double t,
  ) {
    if (other is! CustomColorsExtensions) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return CustomColorsExtensions._(
      textPrimary: l(textPrimary, other.textPrimary),
      actionHover: l(actionHover, other.actionHover),
      bgBody: l(bgBody, other.bgBody),
    );
  }
}
```

### CustomTheme (lib/shared/theme/custom_theme.dart)
```dart
import 'package:flutter/material.dart';
import 'package:your_project/shared/theme/theme_extensions.dart';

class CustomTheme {
  static ThemeData light() {
    final colors = CustomColorsExtensions.light;

    return ThemeData(
      extensions: [colors],
      colorScheme: ColorScheme.light(
        primary: const Color(0xFF666CFF),
        surface: colors.bgBody, // Маппинг кастомного токена в стандартный слот
      ),
    );
  }
}
```

## 4. Пример использования (Usage Example)
Подключение темы в `MaterialApp`:
```dart
// main.dart
MaterialApp.router(
  theme: CustomTheme.light(),
  ...
)
```

Доступ к токенам в виджетах:
```dart
@override
Widget build(BuildContext context) {
  final colors = Theme.of(context).extension<CustomColorsExtensions>()!;

  return Container(
    color: colors.bgBody,          // Фон страницы
    child: Text(
      'Hello',
      style: TextStyle(color: colors.textPrimary), // Цвет текста
    ),
  );
}
```

## 5. Инструкция для ИИ (How to apply)
1. Создай `lib/shared/theme/theme_extensions.dart` с классом `CustomColorsExtensions extends ThemeExtension<CustomColorsExtensions>`.
2. Объяви каждый дизайн-токен как `final Color` с семантическим именем.
3. Реализуй `copyWith()` (с nullable-параметрами) и `lerp()` (через `Color.lerp`).
4. Создай `lib/shared/theme/custom_theme.dart` → класс `CustomTheme` со статическим методом `light()`.
5. В `ThemeData` передай extension через `extensions: [colors]` и замапь ближайшие значения в `ColorScheme`.
6. В виджетах никогда не используй хардкодные цвета — только `Theme.of(context).extension<CustomColorsExtensions>()!.tokenName`.
