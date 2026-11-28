import 'package:flutter/material.dart';

class AppTheme {
  // 🎨 Colores basados en el escudo de la EET 3100
  static const Color primaryColor = Color(0xFF041E88);   // Verde institucional limpio
  static const Color accentColor = Color(0xFFE67E22);    // Naranja tecnológico/industrial
  static const Color backgroundColor = Color(0xFFF8F9FA); // Gris muy claro (descansa la vista)
  static const Color surfaceColor = Colors.white;
  static const Color textMain = Color(0xFF2C3E50);       // Azul oscuro para textos principales
  static const Color linkColor = Color(0xFF1565C0);      // Azul para enlaces

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true, // Habilita Material 3 para componentes más modernos
      primaryColor: primaryColor,
      scaffoldBackgroundColor: backgroundColor,// color de fondo
      colorScheme: const ColorScheme.light(
        primary: primaryColor,
        secondary: accentColor,
        background: backgroundColor,
        surface: surfaceColor,
      ),

      //  Estilo de la barra superior (AppBar)
      /*appBarTheme: const AppBarTheme(
        backgroundColor: primaryColor,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),*/
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFD3D4D8), // gris claro institucional
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: Colors.black,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: IconThemeData(color: Colors.black), // ícono de menú en negro
      ),


      //  Botones Principales (Inscribir, Escanear, etc.)
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          foregroundColor: Colors.white,
          backgroundColor: primaryColor,
          elevation: 2,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16), // Bordes suaves y modernos
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
      ),

      //  Botón Flotante (FAB)
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: accentColor,
        foregroundColor: Colors.white,
        shape: CircleBorder(), // Redondito clásico o embanderado
      ),

      //  Estilo para todos los Input de Texto (¡Fundamental para tus formularios!)
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceColor,
        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        labelStyle: const TextStyle(color: textMain, fontWeight: FontWeight.w500),
        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
        // Borde cuando no está seleccionado
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
        ),
        // Borde cuando el alumno hace clic para escribir
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        // Borde si hay un error de validación
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.redAccent, width: 2),
        ),
      ),

      //  Tipografía general de la App
      textTheme: const TextTheme(
        headlineMedium: TextStyle(color: textMain, fontSize: 24, fontWeight: FontWeight.bold),
        bodyLarge: TextStyle(color: textMain, fontSize: 16, fontWeight: FontWeight.normal),
        bodyMedium: TextStyle(color: Color(0xFF7F8C8D), fontSize: 14), // Gris para aclaraciones
      ),
    );
  }
}