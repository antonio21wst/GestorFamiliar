// lib/theme/my_theme.dart
import 'package:flutter/material.dart';

// 1. Define tu paleta de colores para fácil acceso
class AppColors {
  static const Color principal = Color(0xFF6BAA9E);
  static const Color headers = Color(0xFF7FB8B3);
  static const Color cardBackground = Color(0xFFCFEAE6);
  static const Color background = Color(0xFFF8FAFA);
  static const Color text = Color(0xFF333333);
  static const Color textLight = Color(0xFFFFFFFF); // Texto para botones
}

// 2. Define el ThemeData principal
final ThemeData myAppTheme = ThemeData(
  // 3. Colores base
  primaryColor: AppColors.principal,
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.principal,
    primary: AppColors.principal,
    background: AppColors.background,
    surface: Colors.white, // Fondo de tarjetas/diálogos por defecto
  ),

  // 4. Fondo general de la App
  scaffoldBackgroundColor: AppColors.background,

  // 5. Tipografía (color de texto por defecto)
  fontFamily: 'Roboto', // Puedes cambiar esto por la fuente que prefieras
  textTheme: const TextTheme(
    bodyMedium: TextStyle(color: AppColors.text, fontSize: 16),
    bodyLarge: TextStyle(color: AppColors.text, fontSize: 18),
    titleLarge: TextStyle(
      color: AppColors.headers,
      fontWeight: FontWeight.bold,
      fontSize: 22,
    ), // Títulos en las vistas
    headlineMedium: TextStyle(
      color: AppColors.headers,
      fontWeight: FontWeight.bold,
      fontSize: 24,
    ), // Títulos en Login/Registro
  ),

  // 6. AppBar (Encabezados)
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.white, // Fondo blanco para un look limpio
    foregroundColor:
        AppColors.headers, // Color del texto del título (azul verdoso)
    elevation: 0, // Sin sombra
    titleTextStyle: TextStyle(
      color: AppColors.headers,
      fontSize: 20,
      fontWeight: FontWeight.bold,
    ),
    iconTheme: IconThemeData(
      color: AppColors.principal,
    ), // Iconos (como el de logout)
  ),

  // 7. Botones
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: AppColors.principal, // Verde principal
    foregroundColor: AppColors.textLight, // Icono en blanco
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.principal, // Verde principal
      foregroundColor: AppColors.textLight, // Texto del botón
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.0), // Botones redondeados
      ),
    ),
  ),

  // 8. Barra de Navegación
  bottomNavigationBarTheme: BottomNavigationBarThemeData(
    backgroundColor: Colors.white, // Fondo blanco
    selectedItemColor: AppColors.principal, // Ícono activo (Verde)
    unselectedItemColor: Colors.grey[400], // Íconos inactivos
    type: BottomNavigationBarType.fixed,
    showUnselectedLabels: false,
  ),

  // 9. Estilo de Tarjetas (Fondo Verde Claro)
  cardTheme: CardThemeData(
    color: AppColors.cardBackground, // Fondo de tarjeta
    elevation: 0, // Sin sombra
    margin: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 16.0),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
  ),

  // 10. Estilo de campos de texto (Login/Chat)
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10.0),
      borderSide: BorderSide.none, // Sin borde
    ),
    hintStyle: TextStyle(color: Colors.grey[400]),
  ),
);
