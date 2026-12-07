// kelas untuk bikin global variabel custom tema
import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryColor = Color(0xFFFF6200);
  static const Color dangerColor = Color(0xFF991B1B);
  static const Color successColor = Color(0xFF065F46);
  static const Color warningColor = Color(0xFF92400E);
  static const Color infoColor = Color(0xFF1E40AF);
  static const Color blackColor = Color(0xFF24211F);
  static const Color placeholderColor = Color(0xFF716C67);
  static const Color backgroundColor = Color(0xFFF4F4F4);
  static const Color borderColor = Color(0xFFCFCFCF);

  // getter lightTheme, jadi sama aja kayak ngebuat getter di kelas ThemeData
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: primaryColor,
      ),
      scaffoldBackgroundColor: Color(0xFFFFFFFF),

      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFF),
        foregroundColor: blackColor,
        centerTitle: true,
        elevation: 0,
      ),

      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppTheme.blackColor, // Warna garis kursor berkedip
        selectionColor: AppTheme.blackColor.withValues(
          alpha: 0.15,
        ), // Warna sorotan teks saat di-block (abu-abu lembut, bukan oranye)
        selectionHandleColor:
            AppTheme.blackColor, // Warna tetesan air pemilih di bawah kursor
      ),

      inputDecorationTheme: InputDecorationTheme(
        hintStyle: TextStyle(
          color: AppTheme.placeholderColor,
          fontFamily: 'Onest',
          fontSize: 14,
        ),

        contentPadding: EdgeInsets.symmetric(vertical: 15, horizontal: 20),

        filled: true,
        fillColor: AppTheme.backgroundColor,

        // border default
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: AppTheme.borderColor, width: 1),
        ),
        // border focused
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: AppTheme.borderColor, width: 1),
        ),
        // border error
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: AppTheme.dangerColor, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: AppTheme.dangerColor, width: 1),
        ),

        errorStyle: TextStyle(
          color: Colors.red,
          fontWeight: FontWeight.w500,
          fontFamily: 'Poppins',
        ),
      ),
    );
  }
}

extension CustomColorScheme on ColorScheme {
  Color get primary => AppTheme.primaryColor;
  Color get black => AppTheme.blackColor;
}
