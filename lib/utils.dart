import 'package:intl/intl.dart';
import 'package:flutter/material.dart';

class Utils {
  // Formatea fechas a formato legible (ejemplo: 24 Jun 2025)
  static String formatDate(DateTime date) {
    final DateFormat formatter = DateFormat('dd MMM yyyy');
    return formatter.format(date);
  }

  // Formatea hora en formato 24h o 12h con AM/PM
  static String formatTime(DateTime date) {
    final DateFormat formatter = DateFormat('hh:mm a');
    return formatter.format(date);
  }

  // Validación de correo electrónico simple
  static String? validateEmail(String? email) {
    if (email == null || email.isEmpty) return 'Campo obligatorio';
    final regex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
    if (!regex.hasMatch(email)) return 'Correo inválido';
    return null;
  }

  // Validación de contraseña (mínimo 6 caracteres)
  static String? validatePassword(String? password) {
    if (password == null || password.isEmpty) return 'Campo obligatorio';
    if (password.length < 6) return 'Debe tener al menos 6 caracteres';
    return null;
  }

  // Validar que un campo no esté vacío y tenga longitud mínima
  static String? validateRequired(String? value, {int minLength = 1}) {
    if (value == null || value.trim().isEmpty) return 'Campo obligatorio';
    if (value.trim().length < minLength) return 'Debe tener al menos $minLength caracteres';
    return null;
  }

  // Colores para categorías (puedes personalizar)
  static const List<Color> categoryColors = [
    Color(0xFF00C49A), // teal
    Color(0xFF0088FE), // blue
    Color(0xFFFFBB28), // yellow
    Color(0xFFFF8042), // orange
    Color(0xFFAA336A), // purple
  ];

  // Mostrar Snackbar simple
  static void showSnackBar(BuildContext context, String message, {Color backgroundColor = Colors.black87}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: backgroundColor),
    );
  }

  // Convertir un número a moneda con formato local
  static String formatCurrency(double amount) {
    final formatter = NumberFormat.currency(locale: 'es_MX', symbol: '\$');
    return formatter.format(amount);
  }
}
