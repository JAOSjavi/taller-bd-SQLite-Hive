// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rutina_calentamiento.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class RutinaCalentamientoAdapter extends TypeAdapter<RutinaCalentamiento> {
  @override
  final int typeId = 1;

  @override
  RutinaCalentamiento read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return RutinaCalentamiento(
      id: fields[0] as String,
      nombre: fields[1] as String,
      descripcion: fields[2] as String,
      ejercicios: (fields[3] as List).cast<String>(),
      duracionMinutos: fields[4] as int,
      nivel: fields[5] as String,
      esPredefinida: fields[6] as bool,
      fechaCreacion: fields[7] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, RutinaCalentamiento obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.nombre)
      ..writeByte(2)
      ..write(obj.descripcion)
      ..writeByte(3)
      ..write(obj.ejercicios)
      ..writeByte(4)
      ..write(obj.duracionMinutos)
      ..writeByte(5)
      ..write(obj.nivel)
      ..writeByte(6)
      ..write(obj.esPredefinida)
      ..writeByte(7)
      ..write(obj.fechaCreacion);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RutinaCalentamientoAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
