import 'package:hive/hive.dart';

part 'preferencias_usuario.g.dart';

@HiveType(typeId: 0)
class PreferenciasUsuario extends HiveObject {
  @HiveField(0)
  bool modoOscuro;

  @HiveField(1)
  String rutinaDiaria;

  @HiveField(2)
  int duracionCalentamiento; // en minutos

  @HiveField(3)
  bool notificacionesActivas;

  @HiveField(4)
  String horaNotificacion; // formato "HH:mm"

  @HiveField(5)
  String idioma;

  @HiveField(6)
  bool sonidoActivado;

  @HiveField(7)
  DateTime ultimaActualizacion;

  PreferenciasUsuario({
    this.modoOscuro = false,
    this.rutinaDiaria = 'calentamiento_basico',
    this.duracionCalentamiento = 10,
    this.notificacionesActivas = true,
    this.horaNotificacion = '07:00',
    this.idioma = 'es',
    this.sonidoActivado = true,
    DateTime? ultimaActualizacion,
  }) : ultimaActualizacion = ultimaActualizacion ?? DateTime.now();

  PreferenciasUsuario copyWith({
    bool? modoOscuro,
    String? rutinaDiaria,
    int? duracionCalentamiento,
    bool? notificacionesActivas,
    String? horaNotificacion,
    String? idioma,
    bool? sonidoActivado,
    DateTime? ultimaActualizacion,
  }) {
    return PreferenciasUsuario(
      modoOscuro: modoOscuro ?? this.modoOscuro,
      rutinaDiaria: rutinaDiaria ?? this.rutinaDiaria,
      duracionCalentamiento:
          duracionCalentamiento ?? this.duracionCalentamiento,
      notificacionesActivas:
          notificacionesActivas ?? this.notificacionesActivas,
      horaNotificacion: horaNotificacion ?? this.horaNotificacion,
      idioma: idioma ?? this.idioma,
      sonidoActivado: sonidoActivado ?? this.sonidoActivado,
      ultimaActualizacion: ultimaActualizacion ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'modoOscuro': modoOscuro,
      'rutinaDiaria': rutinaDiaria,
      'duracionCalentamiento': duracionCalentamiento,
      'notificacionesActivas': notificacionesActivas,
      'horaNotificacion': horaNotificacion,
      'idioma': idioma,
      'sonidoActivado': sonidoActivado,
      'ultimaActualizacion': ultimaActualizacion.millisecondsSinceEpoch,
    };
  }

  factory PreferenciasUsuario.fromJson(Map<String, dynamic> json) {
    return PreferenciasUsuario(
      modoOscuro: json['modoOscuro'] ?? false,
      rutinaDiaria: json['rutinaDiaria'] ?? 'calentamiento_basico',
      duracionCalentamiento: json['duracionCalentamiento'] ?? 10,
      notificacionesActivas: json['notificacionesActivas'] ?? true,
      horaNotificacion: json['horaNotificacion'] ?? '07:00',
      idioma: json['idioma'] ?? 'es',
      sonidoActivado: json['sonidoActivado'] ?? true,
      ultimaActualizacion: DateTime.fromMillisecondsSinceEpoch(
        json['ultimaActualizacion'] ?? DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }

  @override
  String toString() {
    return 'PreferenciasUsuario(modoOscuro: $modoOscuro, rutinaDiaria: $rutinaDiaria, duracionCalentamiento: $duracionCalentamiento, notificacionesActivas: $notificacionesActivas, horaNotificacion: $horaNotificacion, idioma: $idioma, sonidoActivado: $sonidoActivado, ultimaActualizacion: $ultimaActualizacion)';
  }
}
