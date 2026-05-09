import 'package:flutter/material.dart';

class CdbColors {
  const CdbColors._();

  static const brand = Color(0xFF9B0FC9);
  static const brandIntense = Color(0xFF6106A0);
  static const violetDark = Color(0xFF300C57);
  static const premiumDark = Color(0xFF190F34);
  static const accentPink = Color(0xFFF557D3);
  static const neonPink = Color(0xFFE32BCD);

  static const income = Color(0xFF059669);
  static const expense = Color(0xFFDC2626);
  static const savings = brand;
  static const warning = Color(0xFFD97706);
  static const settled = Color(0xFF0F766E);
  static const scheduled = brandIntense;

  static const white = Color(0xFFFFFFFF);
  static const black = Color(0xFF000000);
  static const neutral = Color(0xFFE5E5E5);
  static const textMuted = Color(0xFF6B7280);
  static const page = Color(0xFF190F34);
  static const panel = Color(0xFFFFFFFF);
  static const panelTint = Color(0xFFFFF7FF);
  static const panelViolet = Color(0xFFF3D8FF);
  static const field = Color(0xFFF8E8FF);
  static const subtlePurple = Color(0xFFE9C6FF);
  static const purpleBorder = Color(0xFFD58AF4);
  static const textStrong = Color(0xFF1F1233);
  static const textSoft = Color(0xFF3A2A4B);
  static const line = Color(0xFFE5E5E5);

  static const brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [violetDark, brand, accentPink],
  );

  static const appBackgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [premiumDark, violetDark, brandIntense, brand],
    stops: [0.0, 0.38, 0.74, 1.0],
  );

  static const panelGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFFFFF), panelTint, Color(0xFFFFECFB)],
  );

  static const chipGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [subtlePurple, Color(0xFFFFD7F5)],
  );

  static const darkPage = Color(0xFF080A16);
  static const darkPanel = Color(0xFF141827);
  static const darkPanelSoft = Color(0xFF1C2032);
  static const darkField = Color(0xFF24283A);
  static const darkLine = Color(0xFF34384A);
  static const darkTextStrong = Color(0xFFF7F3FF);
  static const darkTextMuted = Color(0xFFB8AEC8);

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color pageOf(BuildContext context) =>
      isDark(context) ? darkPage : page;
  static Color panelOf(BuildContext context) =>
      isDark(context) ? darkPanel : panel;
  static Color panelSoftOf(BuildContext context) =>
      isDark(context) ? darkPanelSoft : panelTint;
  static Color fieldOf(BuildContext context) =>
      isDark(context) ? darkField : field;
  static Color lineOf(BuildContext context) =>
      isDark(context) ? darkLine : line;
  static Color textStrongOf(BuildContext context) =>
      isDark(context) ? darkTextStrong : textStrong;
  static Color textMutedOf(BuildContext context) =>
      isDark(context) ? darkTextMuted : textMuted;

  static LinearGradient appBackgroundGradientOf(BuildContext context) =>
      isDark(context)
      ? const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF050612), Color(0xFF16142D), Color(0xFF330A56)],
          stops: [0.0, 0.58, 1.0],
        )
      : appBackgroundGradient;

  static LinearGradient panelGradientOf(BuildContext context) => isDark(context)
      ? const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [darkPanel, Color(0xFF181B2F), Color(0xFF241737)],
        )
      : panelGradient;
}
