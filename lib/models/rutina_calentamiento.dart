import 'package:hive/hive.dart';

part 'rutina_calentamiento.g.dart';

@HiveType(typeId: 1)
class RutinaCalentamiento extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String nombre;

  @HiveField(2)
  String descripcion;

  @HiveField(3)
  List<String> ejercicios;

  @HiveField(4)
  int duracionMinutos;

  @HiveField(5)
  String nivel; // 'principiante', 'intermedio', 'avanzado'

  @HiveField(6)
  bool esPredefinida;

  @HiveField(7)
  DateTime fechaCreacion;

  RutinaCalentamiento({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.ejercicios,
    required this.duracionMinutos,
    required this.nivel,
    this.esPredefinida = true,
    DateTime? fechaCreacion,
  }) : fechaCreacion = fechaCreacion ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'ejercicios': ejercicios,
      'duracionMinutos': duracionMinutos,
      'nivel': nivel,
      'esPredefinida': esPredefinida,
      'fechaCreacion': fechaCreacion.millisecondsSinceEpoch,
    };
  }

  factory RutinaCalentamiento.fromJson(Map<String, dynamic> json) {
    return RutinaCalentamiento(
      id: json['id'],
      nombre: json['nombre'],
      descripcion: json['descripcion'],
      ejercicios: List<String>.from(json['ejercicios']),
      duracionMinutos: json['duracionMinutos'],
      nivel: json['nivel'],
      esPredefinida: json['esPredefinida'] ?? true,
      fechaCreacion: DateTime.fromMillisecondsSinceEpoch(json['fechaCreacion']),
    );
  }

  @override
  String toString() {
    return 'RutinaCalentamiento(id: $id, nombre: $nombre, descripcion: $descripcion, ejercicios: $ejercicios, duracionMinutos: $duracionMinutos, nivel: $nivel, esPredefinida: $esPredefinida, fechaCreacion: $fechaCreacion)';
  }
}
