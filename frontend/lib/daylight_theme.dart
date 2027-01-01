import 'package:flutter/material.dart';

abstract final class Daylight {
  static const background = Color(0xfff5f9fc);
  static const secondary = Color(0xffedf4f8);
  static const card = Color(0xffffffff);
  static const sky = Color(0xff78b9df);
  static const softSky = Color(0xffe4f1fa);
  static const blue = Color(0xff438fbf);
  static const sunshine = Color(0xfff5d27c);
  static const softYellow = Color(0xfffff4d8);
  static const green = Color(0xffa9cdae);
  static const softGreen = Color(0xffe8f2e7);
  static const peach = Color(0xfff4c7ad);
  static const text = Color(0xff293b4a);
  static const secondaryText = Color(0xff718394);
  static const muted = Color(0xff9aaab7);
  static const border = Color(0xffe2eaf0);
  static const shadow = Color(0x14293b4a);
  static const radius = 22.0;

  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: const ColorScheme.light(
      primary: blue, onPrimary: card,
      secondary: sky, onSecondary: text,
      primaryContainer: softSky, onPrimaryContainer: text,
      surface: card, onSurface: text,
    ),
    scaffoldBackgroundColor: background,
    appBarTheme: const AppBarTheme(
      backgroundColor: card, foregroundColor: text, elevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      color: card, elevation: 2, shadowColor: shadow, surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: const BorderSide(color: border),
      ),
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(color: text, fontSize: 30, fontWeight: FontWeight.w700, letterSpacing: -0.8),
      titleLarge: TextStyle(color: text, fontSize: 21, fontWeight: FontWeight.w600),
      bodyMedium: TextStyle(color: secondaryText, fontSize: 14, height: 1.45),
    ),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
      backgroundColor: blue, foregroundColor: card,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    )),
  );
}
