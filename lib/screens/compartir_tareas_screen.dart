import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';

class CompartirTareasScreen extends StatefulWidget {
  final Map<String, dynamic> userData;
  const CompartirTareasScreen({super.key, required this.userData});

  @override
  State<CompartirTareasScreen> createState() => _CompartirTareasScreenState();
}

class _CompartirTareasScreenState extends State<CompartirTareasScreen> {
  final _firestoreService = FirestoreService();
  String? _padreSeleccionadoEmail;
  List<Map<String, dynamic>> _listaPadres = [];

  @override
  void initState() {
    super.initState();
    _cargarPadres();
  }

  void _cargarPadres() async {
    var padres = await _firestoreService.obtenerListaPadres();
    setState(() => _listaPadres = padres);
  }

  void _compartirTarea(Map<String, dynamic> tarea) async {
    if (_padreSeleccionadoEmail == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Selecciona un padre de familia primero")));
      return;
    }

    bool exito = await _firestoreService.guardarTareaCompartida(
      tareaOriginal: tarea,
      padreEmail: _padreSeleccionadoEmail!,
      profesorEmail: widget.userData['email'],
    );

    if (exito && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Compartido exitosamente ✅")));
    }
  }

  @override
  Widget build(BuildContext context) {
    DateTime hoy = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);

    return Scaffold(
      appBar: AppBar(title: const Text("COMPARTIR"), backgroundColor: const Color(0xFFF5F5F5), foregroundColor: const Color(0xFFFFA500)),
      body: Column(
        children: [
          // Selector de Padre de familia
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: "Seleccionar Padre", border: OutlineInputBorder()),
              items: _listaPadres.map((p) => DropdownMenuItem(value: p['email'] as String, child: Text("${p['nombre']} (${p['email']})"))).toList(),
              onChanged: (val) => setState(() => _padreSeleccionadoEmail = val),
            ),
          ),
          const Divider(),
          const Text("Tareas Disponibles para Compartir:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          
          // Lista de tareas del profesor que NO estén vencidas
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestoreService.obtenerEventosProfesor(widget.userData['email']),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                // Filtramos las vencidas
                var tareasVigentes = snapshot.data!.docs.map((d) => d.data() as Map<String, dynamic>).where((t) {
                  DateTime fechaTarea = DateTime.parse(t['fecha']);
                  return !fechaTarea.isBefore(hoy);
                }).toList();

                if (tareasVigentes.isEmpty) return const Center(child: Text("No hay tareas vigentes creadas."));

                return ListView.builder(
                  itemCount: tareasVigentes.length,
                  itemBuilder: (context, index) {
                    var tarea = tareasVigentes[index];
                    return ListTile(
                      leading: const Icon(Icons.send, color: Color(0xFFFFA500)),
                      title: Text("${tarea['tipo']} - ${tarea['fecha']}"),
                      subtitle: Text(tarea['descripcion']),
                      trailing: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFFA500)),
                        onPressed: () => _compartirTarea(tarea),
                        child: const Text("Compartir", style: TextStyle(color: Colors.white)),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}