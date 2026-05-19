import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';

class CalendarScreen extends StatefulWidget {
  final Map<String, dynamic> userData;
  const CalendarScreen({super.key, required this.userData});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  final _firestoreService = FirestoreService();
  Map<DateTime, List<dynamic>> _eventosDelMes = {};

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  // Convierte un string "YYYY-MM-DD" a un DateTime puro para el calendario
  DateTime _parsearFecha(String fechaStr) {
    DateTime dt = DateTime.parse(fechaStr);
    return DateTime.utc(dt.year, dt.month, dt.day);
  }

  void _alTocarDia(DateTime selectedDay, DateTime focusedDay) {
    setState(() {
      _selectedDay = selectedDay;
      _focusedDay = focusedDay;
    });

    if (widget.userData['rol'] == 'profesor') {
      _mostrarPopupAgregarEvento(selectedDay);
    }
  }

  void _mostrarPopupAgregarEvento(DateTime dia) {
    final descController = TextEditingController();
    final horaController = TextEditingController();
    String tipoSeleccionado = 'Tarea'; // Valor por defecto

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text("Nuevo registro para ${dia.day}/${dia.month}/${dia.year}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              
              // Selector de Tipo
              DropdownButtonFormField<String>(
                value: tipoSeleccionado,
                decoration: const InputDecoration(labelText: "Tipo de actividad", border: OutlineInputBorder()),
                items: const [
                  DropdownMenuItem(value: 'Tarea', child: Text("Tarea", style: TextStyle(color: Colors.blue))),
                  DropdownMenuItem(value: 'Evento', child: Text("Evento", style: TextStyle(color: Colors.red))),
                  DropdownMenuItem(value: 'Examen', child: Text("Examen", style: TextStyle(color: Colors.green))),
                ],
                onChanged: (val) => setModalState(() => tipoSeleccionado = val!),
              ),
              const SizedBox(height: 15),

              TextField(controller: horaController, decoration: const InputDecoration(labelText: "Hora (Ej: 14:00)", border: OutlineInputBorder())),
              const SizedBox(height: 15),
              TextField(controller: descController, decoration: const InputDecoration(labelText: "Descripción", border: OutlineInputBorder())),
              const SizedBox(height: 20),

              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF33994C)),
                onPressed: () async {
                  if (descController.text.isNotEmpty && horaController.text.isNotEmpty) {
                    String fechaStr = "${dia.year}-${dia.month.toString().padLeft(2, '0')}-${dia.day.toString().padLeft(2, '0')}";
                    await _firestoreService.guardarEventoProfesor(
                      titulo: tipoSeleccionado,
                      descripcion: descController.text,
                      fecha: fechaStr,
                      hora: horaController.text,
                      profesorEmail: widget.userData['email'],
                    );
                    if (mounted) Navigator.pop(context);
                  }
                },
                child: const Text("GUARDAR", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Escuchamos la colección según el rol
    Stream<QuerySnapshot> streamEventos = widget.userData['rol'] == 'profesor' 
        ? _firestoreService.obtenerEventosProfesor(widget.userData['email'])
        : _firestoreService.obtenerTareasPadre(widget.userData['email']);

    return Scaffold(
      appBar: AppBar(title: const Text("CALENDARIO"), backgroundColor: const Color(0xFFF5F5F5), foregroundColor: const Color(0xFF33804C)),
      body: StreamBuilder<QuerySnapshot>(
        stream: streamEventos,
        builder: (context, snapshot) {
          // Mapeamos los datos de Firestore al calendario
          if (snapshot.hasData) {
            _eventosDelMes.clear();
            for (var doc in snapshot.data!.docs) {
              var data = doc.data() as Map<String, dynamic>;
              DateTime fecha = _parsearFecha(data['fecha']);
              if (_eventosDelMes[fecha] == null) _eventosDelMes[fecha] = [];
              _eventosDelMes[fecha]!.add(data);
            }
          }

          return TableCalendar(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: _alTocarDia,
            eventLoader: (day) => _eventosDelMes[DateTime.utc(day.year, day.month, day.day)] ?? [],
            calendarBuilders: CalendarBuilders(
              markerBuilder: (context, date, events) {
                if (events.isEmpty) return const SizedBox();
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: events.map((e) {
                    var act = e as Map<String, dynamic>;
                    Color dotColor = Colors.blue; // Tarea por defecto
                    if (act['tipo'] == 'Evento') dotColor = Colors.red;
                    if (act['tipo'] == 'Examen') dotColor = Colors.green;
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 1.5),
                      width: 7, height: 7,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: dotColor),
                    );
                  }).toList(),
                );
              },
            ),
          );
        },
      ),
    );
  }
}