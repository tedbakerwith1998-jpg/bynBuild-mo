import 'package:flutter/material.dart';

const Color kSeed = Color(0xFF5B4BE0);
const Color kInk = Color(0xFF1B1733);

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: kSeed);
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: const Color(0xFFF4F2FF),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      foregroundColor: kInk,
      titleTextStyle: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: kInk,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
  );
}

const LinearGradient kBackGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFEDE9FF), Color(0xFFF8F6FF), Color(0xFFFFFFFF)],
);

const LinearGradient kPrimaryGradient = LinearGradient(
  begin: Alignment.topRight,
  end: Alignment.bottomLeft,
  colors: [Color(0xFF6C4CE0), Color(0xFF3F8DF5)],
);

const LinearGradient kGoldGradient = LinearGradient(
  begin: Alignment.topRight,
  end: Alignment.bottomLeft,
  colors: [Color(0xFFFFB443), Color(0xFFF06C3C)],
);
