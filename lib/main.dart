import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'add_category.dart';
import 'add_expense_form.dart';
import 'bienvenida_app.dart';
import 'dashboard.dart';
import 'firebase_options.dart';
import 'introduccion.dart';
import 'login_screen.dart';
import 'main_app.dart';
import 'register_screen.dart';
import 'terms_screen.dart'; // Usa tu archivo de términos

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await initializeDateFormatting('es', null);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Future<bool> _checkTerminos() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('terminosAceptados') ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wallet Wizard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      initialRoute: '/bienvenida',
      routes: {
        '/bienvenida': (context) => const BienvenidaApp(),
        '/introduccion': (context) => const IntroduccionApp(),
        '/' : (context) => const AuthWrapper(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/main_app': (context) => const MainApp(),
        '/dashboard': (context) => const Dashboard(),
        '/add_expense_form': (context) => const AddExpenseScreen(),
        '/add_category': (context) => const AddCategoryScreen(),
        '/terms': (context) => const TermsScreen(),
      },
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData) {
          return const Dashboard();
        }

        // Si no está autenticado, muestra la pantalla de login
        return const LoginScreen();
      },
    );
  }
}