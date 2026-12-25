import 'package:flutter/material.dart';

class AppColors {
  static const primaryDark = Color(0xFF0F1F18);
  static const primary = Color(0xFF1F4D3A);
  static const primaryMid = Color(0xFF2C6A50);
  static const lime = Color(0xFFC8F169);
  static const limeSoft = Color(0xFFE6F7A8);
  static const background = Color(0xFFF3F7F2);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceGlass = Color(0xCCFFFFFF);
  static const text = Color(0xFF16231D);
  static const textSecondary = Color(0xFF6E7C75);
  static const border = Color(0xFFDDE7DF);
  static const success = Color(0xFF36A66B);
  static const warning = Color(0xFFE5A43B);
  static const error = Color(0xFFD9534F);

  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0E1D17), Color(0xFF1E4A39), Color(0xFF2D6A52)],
  );

  static const limeGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFD9F57A), Color(0xFFB7E454)],
  );

  static const cardSheen = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFFFFF), Color(0xFFF2F8F4)],
  );
}
