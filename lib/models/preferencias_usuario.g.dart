// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'preferencias_usuario.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PreferenciasUsuarioAdapter extends TypeAdapter<PreferenciasUsuario> {
  @override
  final int typeId = 0;

  @override
  PreferenciasUsuario read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PreferenciasUsuario(
      modoOscuro: fields[0] as bool,
      rutinaDiaria: fields[1] as String,
      duracionCalentamiento: fields[2] as int,
      notificacionesActivas: fields[3] as bool,
      horaNotificacion: fields[4] as String,
      idioma: fields[5] as String,
      sonidoActivado: fields[6] as bool,
      ultimaActualizacion: fields[7] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, PreferenciasUsuario obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.modoOscuro)
      ..writeByte(1)
      ..write(obj.rutinaDiaria)
      ..writeByte(2)
      ..write(obj.duracionCalentamiento)
      ..writeByte(3)
      ..write(obj.notificacionesActivas)
      ..writeByte(4)
      ..write(obj.horaNotificacion)
      ..writeByte(5)
      ..write(obj.idioma)
      ..writeByte(6)
      ..write(obj.sonidoActivado)
      ..writeByte(7)
      ..write(obj.ultimaActualizacion);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PreferenciasUsuarioAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
