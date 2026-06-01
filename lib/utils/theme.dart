import 'package:flutter/material.dart';

class AppColors {
  static const primary      = Color(0xFF1A3299);
  static const primaryDark  = Color(0xFF0F1B4D);
  static const accent       = Color(0xFF2D50E0);
  static const accentLight  = Color(0xFFEBF0FF);
  static const success      = Color(0xFF0FCB85);
  static const successLight = Color(0xFFE8F8F2);
  static const error        = Color(0xFFFF5252);
  static const errorLight   = Color(0xFFFFF0F0);
  static const warning      = Color(0xFFFFB020);
  static const warningLight = Color(0xFFFFF8E8);
  static const info         = Color(0xFF5B7FFF);
  static const infoLight    = Color(0xFFEBF0FF);
  static const surface      = Color(0xFFF5F6FA);
  static const card         = Color(0xFFFFFFFF);
  static const border       = Color(0xFFE8EAF2);
  static const textDark     = Color(0xFF111627);
  static const textBody     = Color(0xFF3D4466);
  static const textGrey     = Color(0xFF9BA3BE);
  static const white        = Color(0xFFFFFFFF);

  static Color? get approvedBg => null;
}

class AppText {
  static const h1     = TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textDark);
  static const h2     = TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textDark);
  static const h3     = TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textDark);
  static const body   = TextStyle(fontSize: 14, color: AppColors.textBody);
  static const small  = TextStyle(fontSize: 13, color: AppColors.textBody);
  static const caption= TextStyle(fontSize: 12, color: AppColors.textGrey);
  static const label  = TextStyle(fontSize: 12, fontWeight: FontWeight.w600);
  static const button = TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.white);
}

ThemeData get appTheme {
  var themeData = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary, primary: AppColors.accent),
  scaffoldBackgroundColor: AppColors.surface,
  appBarTheme: const AppBarTheme(
    backgroundColor: AppColors.card, foregroundColor: AppColors.textDark,
    elevation: 0, surfaceTintColor: Colors.transparent, titleTextStyle: AppText.h2,
    shape: Border(bottom: BorderSide(color: AppColors.border, width: 0.5)),
  ),
   cardTheme: const CardThemeData(
        elevation: 0,
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true, fillColor: AppColors.card,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    border:        OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.accent, width: 1.5)),
    errorBorder:   OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.error)),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(
    backgroundColor: AppColors.accent, foregroundColor: AppColors.white,
    textStyle: AppText.button, elevation: 0,
    minimumSize: const Size(double.infinity, 50),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
  )),
  navigationBarTheme: const NavigationBarThemeData(
    backgroundColor: AppColors.card, indicatorColor: AppColors.accentLight, elevation: 0, height: 64),
  dividerTheme: const DividerThemeData(color: AppColors.border, thickness: 0.5, space: 0),
);
  return themeData;
}

// ─── Status Badge ─────────────────────────────────────────────────────────
class StatusBadge extends StatelessWidget {
  final String status;
  const StatusBadge(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    final cfg = _config(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: cfg.$1,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: cfg.$2.withOpacity(0.4), width: 0.5),
      ),
      child: Text(cfg.$3, style: AppText.label.copyWith(color: cfg.$2, fontSize: 11)),
    );
  }

  static (Color, Color, String) _config(String status) => switch (status) {
    'approved' => (AppColors.successLight, Color(0xFF064D32), '✓ Approved'),
    'rejected' => (AppColors.errorLight,   AppColors.error,   '✕ Rejected'),
    'revised'  => (AppColors.infoLight,    AppColors.accent,  '↻ Revised'),
    _          => (AppColors.warningLight, Color(0xFF5A3800), '⏳ Pending'),
  };
}

// ─── User Status Badge ────────────────────────────────────────────────────
class UserStatusBadge extends StatelessWidget {
  final String status;
  const UserStatusBadge(this.status, {super.key});
  @override
  Widget build(BuildContext context) {
    final (bg, fg, label) = switch (status) {
      'banned'   => (AppColors.errorLight,   AppColors.error,           'Banned'),
      'inactive' => (AppColors.warningLight, const Color(0xFF5A3800),   'Inactive'),
      _          => (AppColors.successLight, const Color(0xFF064D32),   'Active'),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(100),
          border: Border.all(color: fg.withOpacity(0.3))),
      child: Text(label, style: AppText.label.copyWith(color: fg, fontSize: 11)),
    );
  }
}
