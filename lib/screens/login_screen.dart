import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/firestore_service.dart';
import 'main_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _recordarme = false;
  bool _isLoading = false;
  final _firestoreService = FirestoreService();

  void _iniciarSesion() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      _mostrarAlerta("Error", "Por favor, llena todos los campos.");
      return;
    }

    setState(() => _isLoading = true);

    var usuario = await _firestoreService.loginUsuario(
      _emailController.text,
      _passwordController.text,
    );

    setState(() => _isLoading = false);

    if (usuario != null) {
      // Guardar sesión local si activó "Recordarme" (Sustituye a JsonStore)
      if (_recordarme) {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', true);
        await prefs.setString('userEmail', usuario['email']);
        await prefs.setString('userNombre', usuario['nombre']);
        await prefs.setString('userRol', usuario['rol']);
      }

      // Navegar a la pantalla principal
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => MainScreen(userData: usuario)),
      );
    } else {
      _mostrarAlerta("Error de Autenticación", "Correo o contraseña incorrectos.");
    }
  }

  void _mostrarAlerta(String titulo, String mensaje) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(titulo),
        content: Text(mensaje),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("OK"))
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                "CALENDARIO ESCOLAR",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Color(0xFF33804C)),
              ),
              const SizedBox(height: 10),
              const Text("Iniciar Sesión", textAlign: TextAlign.center, style: TextStyle(fontSize: 20, color: Colors.grey)),
              const SizedBox(height: 40),
              
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: "Email", border: OutlineInputBorder(), fillColor: Colors.white, filled: true),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: "Contraseña", border: OutlineInputBorder(), fillColor: Colors.white, filled: true),
              ),
              
              Row(
                children: [
                  Checkbox(
                    value: _recordarme,
                    activeColor: const Color(0xFF33804C),
                    onChanged: (val) => setState(() => _recordarme = val ?? false),
                  ),
                  const Text("Recordarme"),
                ],
              ),
              const SizedBox(height: 20),
              
              _isLoading 
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: _iniciarSesion,
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4C9966), padding: const EdgeInsets.symmetric(vertical: 15)),
                    child: const Text("INICIAR SESIÓN", style: TextStyle(color: Colors.white, fontSize: 16)),
                  ),
              
              TextButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const RegisterScreen())),
                child: const Text("¿No tienes cuenta? Regístrate aquí", style: TextStyle(color: Colors.blueGrey)),
              )
            ],
          ),
        ),
      ),
    );
  }
}