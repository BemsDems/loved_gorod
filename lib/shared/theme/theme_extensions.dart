import 'package:flutter/material.dart';

class CustomColorsExtensions extends ThemeExtension<CustomColorsExtensions> {
  const CustomColorsExtensions._({
    required this.bgBody,
    required this.bgSurface,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.primary,
    required this.primaryLight,
    required this.primaryLighter,
    required this.statusNew,
    required this.bgStatusNew,
    required this.statusInProgress,
    required this.bgStatusInProgress,
    required this.statusResolved,
    required this.bgStatusResolved,
    required this.error,
  });

  final Color bgBody;
  final Color bgSurface;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color primary;
  final Color primaryLight;
  final Color primaryLighter;
  
  // Status colors
  final Color statusNew;
  final Color bgStatusNew;
  final Color statusInProgress;
  final Color bgStatusInProgress;
  final Color statusResolved;
  final Color bgStatusResolved;
  
  final Color error;

  static final light = CustomColorsExtensions._(
    bgBody: Colors.grey.shade50,
    bgSurface: Colors.white,
    textPrimary: Colors.black87,
    textSecondary: Colors.grey.shade600,
    border: Colors.grey.shade300,
    primary: const Color.fromRGBO(103, 58, 183, 1), // deepPurple
    primaryLight: Colors.deepPurple.shade300,
    primaryLighter: Colors.deepPurple.shade200,
    statusNew: Colors.red.shade700,
    bgStatusNew: Colors.red.shade50,
    statusInProgress: Colors.orange.shade800,
    bgStatusInProgress: Colors.orange.shade50,
    statusResolved: Colors.green.shade700,
    bgStatusResolved: Colors.green.shade50,
    error: Colors.red.shade600,
  );

  @override
  CustomColorsExtensions copyWith({
    Color? bgBody,
    Color? bgSurface,
    Color? textPrimary,
    Color? textSecondary,
    Color? border,
    Color? primary,
    Color? primaryLight,
    Color? primaryLighter,
    Color? statusNew,
    Color? bgStatusNew,
    Color? statusInProgress,
    Color? bgStatusInProgress,
    Color? statusResolved,
    Color? bgStatusResolved,
    Color? error,
  }) =>
      CustomColorsExtensions._(
        bgBody: bgBody ?? this.bgBody,
        bgSurface: bgSurface ?? this.bgSurface,
        textPrimary: textPrimary ?? this.textPrimary,
        textSecondary: textSecondary ?? this.textSecondary,
        border: border ?? this.border,
        primary: primary ?? this.primary,
        primaryLight: primaryLight ?? this.primaryLight,
        primaryLighter: primaryLighter ?? this.primaryLighter,
        statusNew: statusNew ?? this.statusNew,
        bgStatusNew: bgStatusNew ?? this.bgStatusNew,
        statusInProgress: statusInProgress ?? this.statusInProgress,
        bgStatusInProgress: bgStatusInProgress ?? this.bgStatusInProgress,
        statusResolved: statusResolved ?? this.statusResolved,
        bgStatusResolved: bgStatusResolved ?? this.bgStatusResolved,
        error: error ?? this.error,
      );

  @override
  CustomColorsExtensions lerp(
    covariant ThemeExtension<CustomColorsExtensions>? other,
    double t,
  ) {
    if (other is! CustomColorsExtensions) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return CustomColorsExtensions._(
      bgBody: l(bgBody, other.bgBody),
      bgSurface: l(bgSurface, other.bgSurface),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      border: l(border, other.border),
      primary: l(primary, other.primary),
      primaryLight: l(primaryLight, other.primaryLight),
      primaryLighter: l(primaryLighter, other.primaryLighter),
      statusNew: l(statusNew, other.statusNew),
      bgStatusNew: l(bgStatusNew, other.bgStatusNew),
      statusInProgress: l(statusInProgress, other.statusInProgress),
      bgStatusInProgress: l(bgStatusInProgress, other.bgStatusInProgress),
      statusResolved: l(statusResolved, other.statusResolved),
      bgStatusResolved: l(bgStatusResolved, other.bgStatusResolved),
      error: l(error, other.error),
    );
  }
}
