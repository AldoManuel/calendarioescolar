import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';

class TareasPendientesScreen extends StatelessWidget {
  final Map<String, dynamic> userData;
  TareasPendientesScreen({super.key, required this.userData});

  final _firestoreService = FirestoreService();

  Color _obtenerColor(String tipo) {
    if (tipo == 'Evento') return Colors.red;
    if (tipo == 'Examen') return Colors.green;
    return Colors.blue; // Tarea
  }

  @override
  Widget build(BuildContext context) {
    bool esProfesor = userData['rol'] == 'profesor';
    Stream<QuerySnapshot> streamDatos = esProfesor
        ? _firestoreService.obtenerEventosProfesor(userData['email'])
        : _firestoreService.obtenerTareasPadre(userData['email']);

    DateTime hoy = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);

    return Scaffold(
      appBar: AppBar(title: const Text("TAREAS PENDIENTES"), backgroundColor: const Color(0xFFF5F5F5), foregroundColor: const Color(0xFF00AAE4)),
      body: StreamBuilder<QuerySnapshot>(
        stream: streamDatos,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No hay tareas pendientes", style: TextStyle(fontSize: 18, color: Colors.grey)));
          }

          var listaBase = snapshot.data!.docs;
          List<Map<String, dynamic>> listaMostrar = [];

          for (var doc in listaBase) {
            var tarea = doc.data() as Map<String, dynamic>;
            DateTime fechaTarea = DateTime.parse(tarea['fecha']);
            bool estaVencida = fechaTarea.isBefore(hoy);

            if (esProfesor) {
              // El profesor ve todas. Si está vencida, agregamos una bandera local.
              tarea['vencida'] = estaVencida;
              listaMostrar.add(tarea);
            } else {
              // El padre NO ve las vencidas.
              if (!estaVencida) {
                listaMostrar.add(tarea);
              }
            }
          }

          if (listaMostrar.isEmpty) {
            return const Center(child: Text("No hay tareas pendientes", style: TextStyle(fontSize: 18, color: Colors.grey)));
          }

          return ListView.builder(
            itemCount: listaMostrar.length,
            itemBuilder: (context, index) {
              var tarea = listaMostrar[index];
              bool vencida = tarea['vencida'] ?? false;
              
              // Reglas visuales
              Color colorBorde = vencida ? Colors.green : _obtenerColor(tarea['tipo']);
              String subtitulo = "${tarea['fecha']} a las ${tarea['hora']}";
              if (!esProfesor) subtitulo += "\nProfesor: ${tarea['profesor_email']}";

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                shape: RoundedRectangleBorder(side: BorderSide(color: colorBorde, width: 2), borderRadius: BorderRadius.circular(8)),
                child: ListTile(
                  leading: Icon(
                    vencida ? Icons.check_circle : Icons.assignment, 
                    color: colorBorde, size: 30
                  ),
                  title: Text(
                    vencida ? "Completada - ${tarea['tipo']}" : tarea['tipo'], 
                    style: TextStyle(fontWeight: FontWeight.bold, color: colorBorde)
                  ),
                  subtitle: Text("${tarea['descripcion']}\n$subtitulo"),
                  isThreeLine: !esProfesor,
                ),
              );
            },
          );
        },
      ),
    );
  }
}