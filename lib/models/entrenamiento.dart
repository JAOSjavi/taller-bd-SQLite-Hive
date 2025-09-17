class Entrenamiento {
  final int? id;
  final String nombre;
  final DateTime fecha;
  final int duracionMinutos;
  final String tipo; // 'sparring', 'saco', 'sombra', 'condicionamiento'
  final int rounds;
  final String notas;
  final double intensidad; // 1-10
  final bool completado;
  final bool sincronizado; // true si ya está en la nube

  Entrenamiento({
    this.id,
    required this.nombre,
    required this.fecha,
    required this.duracionMinutos,
    required this.tipo,
    required this.rounds,
    this.notas = '',
    required this.intensidad,
    this.completado = false,
    this.sincronizado = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'fecha': fecha.millisecondsSinceEpoch,
      'duracionMinutos': duracionMinutos,
      'tipo': tipo,
      'rounds': rounds,
      'notas': notas,
      'intensidad': intensidad,
      'completado': completado ? 1 : 0,
      'sincronizado': sincronizado ? 1 : 0,
    };
  }

  factory Entrenamiento.fromMap(Map<String, dynamic> map) {
    return Entrenamiento(
      id: map['id'],
      nombre: map['nombre'],
      fecha: DateTime.fromMillisecondsSinceEpoch(map['fecha']),
      duracionMinutos: map['duracionMinutos'],
      tipo: map['tipo'],
      rounds: map['rounds'],
      notas: map['notas'] ?? '',
      intensidad: map['intensidad'].toDouble(),
      completado: map['completado'] == 1,
      sincronizado: map['sincronizado'] == 1,
    );
  }

  Entrenamiento copyWith({
    int? id,
    String? nombre,
    DateTime? fecha,
    int? duracionMinutos,
    String? tipo,
    int? rounds,
    String? notas,
    double? intensidad,
    bool? completado,
    bool? sincronizado,
  }) {
    return Entrenamiento(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      fecha: fecha ?? this.fecha,
      duracionMinutos: duracionMinutos ?? this.duracionMinutos,
      tipo: tipo ?? this.tipo,
      rounds: rounds ?? this.rounds,
      notas: notas ?? this.notas,
      intensidad: intensidad ?? this.intensidad,
      completado: completado ?? this.completado,
      sincronizado: sincronizado ?? this.sincronizado,
    );
  }

  @override
  String toString() {
    return 'Entrenamiento(id: $id, nombre: $nombre, fecha: $fecha, duracionMinutos: $duracionMinutos, tipo: $tipo, rounds: $rounds, notas: $notas, intensidad: $intensidad, completado: $completado, sincronizado: $sincronizado)';
  }
}
