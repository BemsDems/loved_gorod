import 'package:flutter/material.dart';
import 'package:loved_gorod/shared/theme/theme_extensions.dart';

extension ContextTheme on BuildContext {
  CustomColorsExtensions get customColors =>
      Theme.of(this).extension<CustomColorsExtensions>()!;
}
