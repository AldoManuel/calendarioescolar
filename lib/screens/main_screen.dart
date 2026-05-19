import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_screen.dart';
import 'calendar_screen.dart';
import 'tareas_pendientes_screen.dart'; // Nueva vista creada abajo
import 'compartir_tareas_screen.dart';   // Nueva vista creada abajo

class MainScreen extends StatelessWidget {
  final Map<String, dynamic> userData;
  const MainScreen({super.key, required this.userData});

  void _cerrarSesion(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    bool esProfesor = userData['rol'] == 'profesor';

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAF5),
      appBar: AppBar(
        title: const Text("CALENDARIO ESCOLAR", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFFF5F5F5),
        foregroundColor: const Color(0xFF33804C),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () => _cerrarSesion(context),
            icon: const Icon(Icons.logout, color: Colors.redAccent),
            tooltip: "Cerrar Sesión",
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // VER CALENDARIO
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF33994C),
                minimumSize: const Size.fromHeight(85),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => CalendarScreen(userData: userData)));
              },
              child: const Text("VER CALENDARIO", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
            const SizedBox(height: 15),

            // TAREAS PENDIENTES
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00AAE4),
                minimumSize: const Size.fromHeight(85),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => TareasPendientesScreen(userData: userData)));
              },
              child: const Text("TAREAS PENDIENTES", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
            const SizedBox(height: 15),

            // COMPARTIR TAREAS (Visible únicamente para profesores)
            if (esProfesor)
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFA500),
                  minimumSize: const Size.fromHeight(85),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => CompartirTareasScreen(userData: userData)));
                },
                child: const Text("COMPARTIR TAREAS", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
          ],
        ),
      ),
    );
  }
}