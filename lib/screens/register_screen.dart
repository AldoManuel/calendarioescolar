import 'package:flutter/material.dart';
import '../services/firestore_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nombreController = TextEditingController();
  final _alumnoController = TextEditingController();
  String _rolSeleccionado = 'profesor'; // Corregido para que coincida con tus colecciones
  bool _isLoading = false;
  final _firestoreService = FirestoreService();

  void _registrar() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty || _nombreController.text.isEmpty) {
      _msg("Error", "Completa todos los campos obligatorios");
      return;
    }
    if (_rolSeleccionado == 'padre' && _alumnoController.text.isEmpty) {
      _msg("Error", "Ingresa el nombre del alumno");
      return;
    }

    setState(() => _isLoading = true);
    var res = await _firestoreService.registrarUsuario(
      email: _emailController.text,
      password: _passwordController.text,
      nombre: _nombreController.text,
      rol: _rolSeleccionado,
      nombreAlumno: _alumnoController.text,
    );
    setState(() => _isLoading = false);

    if (res['exito']) {
      // Espera a que el usuario presione el botón de la alerta antes de regresar
      await showDialog(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text("Éxito"),
          content: Text(res['mensaje']),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text("OK"),
            )
          ],
        ),
      );
      if (mounted) Navigator.pop(context); // Regresa de forma automática al login
    } else {
      _msg("Error", res['mensaje']);
    }
  }

  void _msg(String t, String m) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(t),
        content: Text(m),
        actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text("OK"))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Registro de Usuario"), backgroundColor: const Color(0xFF4C9966), foregroundColor: Colors.white),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(controller: _nombreController, decoration: const InputDecoration(labelText: "Nombre Completo", border: OutlineInputBorder())),
            const SizedBox(height: 15),
            TextField(controller: _emailController, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: "Correo Electrónico", border: OutlineInputBorder())),
            const SizedBox(height: 15),
            TextField(controller: _passwordController, obscureText: true, decoration: const InputDecoration(labelText: "Contraseña", border: OutlineInputBorder())),
            const SizedBox(height: 15),
            
            DropdownButtonFormField<String>(
              value: _rolSeleccionado,
              decoration: const InputDecoration(labelText: "Rol", border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(value: 'profesor', child: Text("Profesor")),
                DropdownMenuItem(value: 'padre', child: Text("Padre de Familia")),
              ],
              onChanged: (val) => setState(() => _rolSeleccionado = val!),
            ),
            const SizedBox(height: 15),

            if (_rolSeleccionado == 'padre') ...[
              TextField(controller: _alumnoController, decoration: const InputDecoration(labelText: "Nombre del Alumno", border: OutlineInputBorder())),
              const SizedBox(height: 15),
            ],

            const SizedBox(height: 20),
            _isLoading 
              ? const Center(child: CircularProgressIndicator())
              : ElevatedButton(
                  onPressed: _registrar,
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF33804C), padding: const EdgeInsets.symmetric(vertical: 15)),
                  child: const Text("REGISTRARME", style: TextStyle(color: Colors.white)),
                ),
          ],
        ),
      ),
    );
  }
}