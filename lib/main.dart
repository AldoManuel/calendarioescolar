import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/login_screen.dart';
import 'screens/main_screen.dart';

void main() async {
  // Garantiza que los canales nativos estén listos
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializa Firebase de forma global
  await Firebase.initializeApp();

  // Verifica si el usuario marcó "Recordarme" anteriormente
  SharedPreferences prefs = await SharedPreferences.getInstance();
  bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
  
  Map<String, dynamic>? usuarioGuardado;
  if (isLoggedIn) {
    usuarioGuardado = {
      'email': prefs.getString('userEmail'),
      'nombre': prefs.getString('userNombre'),
      'rol': prefs.getString('userRol'),
    };
  }

  runApp(CalendarioEscolarApp(usuarioInicial: usuarioGuardado));
}

class CalendarioEscolarApp extends StatelessWidget {
  final Map<String, dynamic>? usuarioInicial;
  
  const CalendarioEscolarApp({super.key, this.usuarioInicial});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calendario Escolar',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4C9966)),
        useMaterial3: true,
      ),
      // Si ya está logueado va directo a MainScreen, si no, a LoginScreen
      home: usuarioInicial == null 
          ? const LoginScreen() 
          : MainScreen(userData: usuarioInicial!),
    );
  }
}