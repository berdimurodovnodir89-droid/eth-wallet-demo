import 'package:flutter/material.dart';

// ======================= RANGLAR =======================
class AppColors {
  static const bg = Color(0xFF0A0814);
  static const bg2 = Color(0xFF140B28);
  static const purple = Color(0xFF8B3BFF);
  static const purpleLight = Color(0xFFB366FF);
  static const purpleDark = Color(0xFF5B21B6);
  static const card = Color(0xFF1A1030);
  static const cardLight = Color(0xFF241640);
  static const text = Color(0xFFF3EEFF);
  static const textDim = Color(0xFF9B8FC7);
  static const green = Color(0xFF3DDc84);
  static const danger = Color(0xFFFF5C7A);
}

const kDemoLabel = 'NAMUNA (DEMO)';

ThemeData buildTheme() {
  const scheme = ColorScheme.dark(
    primary: AppColors.purple,
    secondary: AppColors.purpleLight,
    surface: AppColors.card,
    onPrimary: Colors.white,
    onSurface: AppColors.text,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.bg,
    fontFamily: 'Roboto',
    textTheme: const TextTheme(
      bodyMedium: TextStyle(color: AppColors.text),
      bodySmall: TextStyle(color: AppColors.textDim),
    ),
  );
}

// Umumiy fon gradienti
BoxDecoration appBackground() => const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.bg2, AppColors.bg],
      ),
    );

// Binafsha "shisha" karta ko'rinishi
BoxDecoration glass({double radius = 20}) => BoxDecoration(
      color: Colors.white.withOpacity(0.05),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: Colors.white.withOpacity(0.08)),
    );

BoxDecoration purpleCard({double radius = 20}) => BoxDecoration(
      gradient: const LinearGradient(
        colors: [AppColors.purple, AppColors.purpleDark],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(radius),
      boxShadow: [
        BoxShadow(color: AppColors.purple.withOpacity(0.35), blurRadius: 24, offset: const Offset(0, 8)),
      ],
    );

// Hamma joyda ko'rinadigan DEMO yorlig'i
class DemoBadge extends StatelessWidget {
  const DemoBadge({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.purple.withOpacity(0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.purpleLight.withOpacity(0.5)),
      ),
      child: const Text(kDemoLabel,
          style: TextStyle(color: AppColors.purpleLight, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 0.5)),
    );
  }
}
