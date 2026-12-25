import 'package:flutter/material.dart';

/// Lightweight, app-wide UI preferences (persisted in memory for the session).
class UiSettings extends ChangeNotifier {
  bool ambientEffects = true;
  bool animations = true;

  void toggleAmbient() {
    ambientEffects = !ambientEffects;
    notifyListeners();
  }

  void toggleAnimations() {
    animations = !animations;
    notifyListeners();
  }
}
