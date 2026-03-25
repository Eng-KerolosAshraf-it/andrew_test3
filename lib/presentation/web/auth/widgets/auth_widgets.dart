import 'package:flutter/material.dart';
import 'package:engineering_platform/core/constants/colors.dart';
import 'package:engineering_platform/core/state/language_state.dart';
import 'package:engineering_platform/core/state/theme_state.dart';

// ── Language Toggle ───────────────────────────────────────
class LangToggle extends StatelessWidget {
  final String label;
  final String code;
  final bool isActive;

  const LangToggle({
    super.key,
    required this.label,
    required this.code,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => languageNotifier.value = code,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? Colors.white : Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(label,
          style: TextStyle(
            color: isActive ? Colors.black : Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          )),
      ),
    );
  }
}

// ── Theme Toggle ──────────────────────────────────────────
class AuthThemeToggle extends StatelessWidget {
  final bool isDark;

  const AuthThemeToggle({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => authThemeNotifier.value = isDark ? ThemeMode.light : ThemeMode.dark,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          isDark ? Icons.light_mode : Icons.dark_mode,
          color: Colors.white,
          size: 20,
        ),
      ),
    );
  }
}

// ── Social Button ─────────────────────────────────────────
class SocialButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool isDark;

  const SocialButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon,
        color: icon == Icons.facebook ? const Color(0xFF1877F2) : Colors.red),
      label: Text(label,
        style: TextStyle(color: isDark ? Colors.white70 : Colors.black87, fontSize: 13)),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 12),
        side: BorderSide(color: isDark ? Colors.white10 : Colors.grey.shade300),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        backgroundColor: isDark ? Colors.white.withValues(alpha: 0.05) : null,
      ),
    );
  }
}
