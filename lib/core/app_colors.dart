import 'package:flutter/material.dart';

/// Single source of truth for every colour used in the app.
abstract final class AppColors {
  static const background = Color(0xFF080E1D);
  static const card = Color(0xFF171F34);
  static const border = Color(0xFF252E47);
  static const lime = Color(0xFFB9FF38);
  static const limeSoft = Color(0x26B9FF38); // lime @ 15 %
  static const limeGlow = Color(0x59B9FF38); // lime @ 35 %
  static const textPrimary = Colors.white;
  static const textSecondary = Color(0xFF8E97AD);
  static const muted = Color(0xFF5B6580);
  static const toggleOff = Color(0xFF3A435C);
  static const danger = Color(0xFFFF6B6B);
}
