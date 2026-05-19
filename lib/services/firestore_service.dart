import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Cifrado SHA-256 idéntico al de tu backend de Python
  String _hashPassword(String password) {
    var bytes = utf8.encode(password);
    return sha256.convert(bytes).toString();
  }

  // Login buscando secuencialmente en tus colecciones reales
  Future<Map<String, dynamic>?> loginUsuario(String email, String password) async {
    try {
      String hashedPassword = _hashPassword(password);
      String emailClean = email.toLowerCase().trim();

      // 1. Intentar buscar en la colección 'profesores'
      QuerySnapshot profSnapshot = await _db
          .collection('profesores')
          .where('email', isEqualTo: emailClean)
          .limit(1)
          .get();

      if (profSnapshot.docs.isNotEmpty) {
        var userData = profSnapshot.docs.first.data() as Map<String, dynamic>;
        if (userData['password'] == hashedPassword) {
          userData['rol'] = 'profesor'; // Asegura la consistencia del rol
          return userData;
        }
      }

      // 2. Si no se encuentra, buscar en la colección 'padres'
      QuerySnapshot padreSnapshot = await _db
          .collection('padres')
          .where('email', isEqualTo: emailClean)
          .limit(1)
          .get();

      if (padreSnapshot.docs.isNotEmpty) {
        var userData = padreSnapshot.docs.first.data() as Map<String, dynamic>;
        if (userData['password'] == hashedPassword) {
          userData['rol'] = 'padre'; // Asegura la consistencia del rol
          return userData;
        }
      }

      return null;
    } catch (e) {
      print("Error en login: $e");
      return null;
    }
  }

  // Registro segmentado por tus colecciones originales
  Future<Map<String, dynamic>> registrarUsuario({
    required String email,
    required String password,
    required String nombre,
    required String rol, // 'profesor' o 'padre'
    String? nombreAlumno,
  }) async {
    try {
      String emailClean = email.toLowerCase().trim();
      String coleccion = (rol == 'profesor') ? 'profesores' : 'padres';

      // Verificar existencia en la colección destino
      QuerySnapshot check = await _db
          .collection(coleccion)
          .where('email', isEqualTo: emailClean)
          .limit(1)
          .get();

      if (check.docs.isNotEmpty) {
        return {'exito': false, 'mensaje': 'El correo ya se encuentra registrado'};
      }

      String hashedPassword = _hashPassword(password);

      Map<String, dynamic> nuevoUsuario = {
        'email': emailClean,
        'password': hashedPassword,
        'nombre': nombre,
        'rol': rol,
      };

      if (rol == 'padre') {
        nuevoUsuario['nombre_alumno'] = nombreAlumno ?? '';
      }

      // Formato de ID de documento idéntico al que usabas en Kivy
      String docId = emailClean.replaceAll('@', '_').replaceAll('.', '_');
      await _db.collection(coleccion).doc(docId).set(nuevoUsuario);

      return {'exito': true, 'mensaje': 'Usuario registrado con éxito'};
    } catch (e) {
      return {'exito': false, 'mensaje': e.toString()};
    }
  }

  // [NUEVO] Obtener eventos creados por un profesor específico
  Stream<QuerySnapshot> obtenerEventosProfesor(String email) {
    return _db.collection('evento_profesores').where('profesor_email', isEqualTo: email).snapshots();
  }

  // [NUEVO] Guardar evento con Tipo y Hora
  Future<void> guardarEventoProfesor({
    required String titulo, // Será Tarea, Evento o Examen
    required String descripcion,
    required String fecha,
    required String hora,
    required String profesorEmail,
  }) async {
    await _db.collection('evento_profesores').add({
      'tipo': titulo,
      'descripcion': descripcion,
      'fecha': fecha,
      'hora': hora,
      'profesor_email': profesorEmail,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  // [NUEVO] Obtener la lista de padres para la pantalla de compartir
  Future<List<Map<String, dynamic>>> obtenerListaPadres() async {
    var snapshot = await _db.collection('padres').get();
    return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
  }

  // [NUEVO] Compartir tarea vinculándola a un padre
  Future<bool> guardarTareaCompartida({
    required Map<String, dynamic> tareaOriginal,
    required String padreEmail,
    required String profesorEmail,
  }) async {
    try {
      await _db.collection('eventos_compartidos').add({
        'tipo': tareaOriginal['tipo'],
        'descripcion': tareaOriginal['descripcion'],
        'fecha': tareaOriginal['fecha'],
        'hora': tareaOriginal['hora'],
        'profesor_email': profesorEmail,
        'padre_email': padreEmail,
        'timestamp': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  // [NUEVO] Obtener tareas compartidas a un padre en específico
  Stream<QuerySnapshot> obtenerTareasPadre(String emailPadre) {
    return _db.collection('eventos_compartidos').where('padre_email', isEqualTo: emailPadre).snapshots();
  }
}