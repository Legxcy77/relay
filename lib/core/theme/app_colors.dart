import 'package:flutter/material.dart';

/// Editorial Dark Minimalism color tokens for Relay.
/// Inspired by precision developer tooling: flat 1px borders, obsidian surfaces,
/// and surgical indigo-purple reserved strictly for primary actions & active state.
abstract final class AppColors {
  static const Color background = Color(0xFF08090A);
  static const Color surface = Color(0xFF0F1011);
  static const Color surfaceElevated = Color(0xFF18191C);
  static const Color surfaceSubtle = Color(0xFF1F2024);

  static const Color border = Color(0xFF2E2E32);
  static const Color borderSubtle = Color(0xFF222327);

  static const Color inkPrimary = Color(0xFFF7F8F8);
  static const Color inkSecondary = Color(0xFFD0D6E0);
  static const Color inkMuted = Color(0xFF8A8F98);
  static const Color inkDim = Color(0xFF62666D);

  // Surgical primary accent (used sparingly for active tab, send CTA, focus)
  static const Color accent = Color(0xFF5E6AD2);
  static const Color accentHover = Color(0xFF4E5ACB);
  static const Color accentSoft = Color(0x265E6AD2);

  // Semantic status indicators
  static const Color statusDone = Color(0xFF22C55E);
  static const Color statusDoneBg = Color(0x1F22C55E);
  static const Color statusProgress = Color(0xFFF59E0B);
  static const Color statusProgressBg = Color(0x1FF59E0B);
  static const Color statusTodo = Color(0xFF8A8F98);
  static const Color statusAlert = Color(0xFFEF4444);
  static const Color statusAlertBg = Color(0x1FEF4444);
}
