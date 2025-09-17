class Progreso {
  final int? id;
  final DateTime fecha;
  final double peso;
  final int flexiones;
  final int abdominales;
  final int saltos;
  final String observaciones;
  final bool sincronizado;

  Progreso({
    this.id,
    required this.fecha,
    required this.peso,
    required this.flexiones,
    required this.abdominales,
    required this.saltos,
    this.observaciones = '',
    this.sincronizado = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fecha': fecha.millisecondsSinceEpoch,
      'peso': peso,
      'flexiones': flexiones,
      'abdominales': abdominales,
      'saltos': saltos,
      'observaciones': observaciones,
      'sincronizado': sincronizado ? 1 : 0,
    };
  }

  factory Progreso.fromMap(Map<String, dynamic> map) {
    return Progreso(
      id: map['id'],
      fecha: DateTime.fromMillisecondsSinceEpoch(map['fecha']),
      peso: map['peso'].toDouble(),
      flexiones: map['flexiones'],
      abdominales: map['abdominales'],
      saltos: map['saltos'],
      observaciones: map['observaciones'] ?? '',
      sincronizado: map['sincronizado'] == 1,
    );
  }

  Progreso copyWith({
    int? id,
    DateTime? fecha,
    double? peso,
    int? flexiones,
    int? abdominales,
    int? saltos,
    String? observaciones,
    bool? sincronizado,
  }) {
    return Progreso(
      id: id ?? this.id,
      fecha: fecha ?? this.fecha,
      peso: peso ?? this.peso,
      flexiones: flexiones ?? this.flexiones,
      abdominales: abdominales ?? this.abdominales,
      saltos: saltos ?? this.saltos,
      observaciones: observaciones ?? this.observaciones,
      sincronizado: sincronizado ?? this.sincronizado,
    );
  }

  @override
  String toString() {
    return 'Progreso(id: $id, fecha: $fecha, peso: $peso, flexiones: $flexiones, abdominales: $abdominales, saltos: $saltos, observaciones: $observaciones, sincronizado: $sincronizado)';
  }
}
