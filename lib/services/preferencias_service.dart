import '../models/preferencias_usuario.dart';
import '../models/rutina_calentamiento.dart';
import '../database/hive_service.dart';

class PreferenciasService {
  final HiveService _hiveService = HiveService();

  // Métodos para Preferencias Generales
  Future<PreferenciasUsuario> obtenerPreferencias() async {
    return await _hiveService.obtenerPreferencias();
  }

  Future<void> actualizarPreferencias(PreferenciasUsuario preferencias) async {
    await _hiveService.guardarPreferencias(preferencias);
  }

  // Métodos para Modo Oscuro
  Future<bool> obtenerModoOscuro() async {
    final preferencias = await obtenerPreferencias();
    return preferencias.modoOscuro;
  }

  Future<void> cambiarModoOscuro(bool modoOscuro) async {
    await _hiveService.actualizarModoOscuro(modoOscuro);
  }

  // Métodos para Rutina Diaria
  Future<String> obtenerRutinaDiaria() async {
    final preferencias = await obtenerPreferencias();
    return preferencias.rutinaDiaria;
  }

  Future<void> cambiarRutinaDiaria(String rutinaId) async {
    await _hiveService.actualizarRutinaDiaria(rutinaId);
  }

  Future<RutinaCalentamiento?> obtenerRutinaDiariaCompleta() async {
    final rutinaId = await obtenerRutinaDiaria();
    return await _hiveService.obtenerRutinaCalentamiento(rutinaId);
  }

  // Métodos para Duración de Calentamiento
  Future<int> obtenerDuracionCalentamiento() async {
    final preferencias = await obtenerPreferencias();
    return preferencias.duracionCalentamiento;
  }

  Future<void> cambiarDuracionCalentamiento(int duracion) async {
    await _hiveService.actualizarDuracionCalentamiento(duracion);
  }

  // Métodos para Notificaciones
  Future<bool> obtenerNotificacionesActivas() async {
    final preferencias = await obtenerPreferencias();
    return preferencias.notificacionesActivas;
  }

  Future<String> obtenerHoraNotificacion() async {
    final preferencias = await obtenerPreferencias();
    return preferencias.horaNotificacion;
  }

  Future<void> cambiarNotificaciones(bool activas, String hora) async {
    await _hiveService.actualizarNotificaciones(activas, hora);
  }

  // Métodos para Rutinas de Calentamiento
  Future<List<RutinaCalentamiento>> obtenerRutinasCalentamiento() async {
    return await _hiveService.obtenerRutinasCalentamiento();
  }

  Future<RutinaCalentamiento?> obtenerRutinaCalentamiento(String id) async {
    return await _hiveService.obtenerRutinaCalentamiento(id);
  }

  Future<void> guardarRutinaCalentamiento(RutinaCalentamiento rutina) async {
    await _hiveService.guardarRutinaCalentamiento(rutina);
  }

  Future<void> eliminarRutinaCalentamiento(String id) async {
    await _hiveService.eliminarRutinaCalentamiento(id);
  }

  // Métodos de utilidad
  Future<List<RutinaCalentamiento>> obtenerRutinasPorNivel(String nivel) async {
    final todas = await obtenerRutinasCalentamiento();
    return todas.where((r) => r.nivel == nivel).toList();
  }

  Future<List<RutinaCalentamiento>> obtenerRutinasPredefinidas() async {
    final todas = await obtenerRutinasCalentamiento();
    return todas.where((r) => r.esPredefinida).toList();
  }

  Future<List<RutinaCalentamiento>> obtenerRutinasPersonalizadas() async {
    final todas = await obtenerRutinasCalentamiento();
    return todas.where((r) => !r.esPredefinida).toList();
  }

  // Métodos para resetear configuraciones
  Future<void> resetearPreferencias() async {
    await _hiveService.resetearPreferencias();
  }

  Future<void> resetearRutinasCalentamiento() async {
    await _hiveService.resetearRutinasCalentamiento();
  }

  // Método para obtener resumen de preferencias
  Future<Map<String, dynamic>> obtenerResumenPreferencias() async {
    final preferencias = await obtenerPreferencias();
    final rutinaDiaria = await obtenerRutinaDiariaCompleta();
    final totalRutinas = await obtenerRutinasCalentamiento();

    return {
      'modoOscuro': preferencias.modoOscuro,
      'rutinaDiaria': rutinaDiaria?.nombre ?? 'No configurada',
      'duracionCalentamiento': preferencias.duracionCalentamiento,
      'notificacionesActivas': preferencias.notificacionesActivas,
      'horaNotificacion': preferencias.horaNotificacion,
      'totalRutinas': totalRutinas.length,
      'rutinasPredefinidas': totalRutinas.where((r) => r.esPredefinida).length,
      'rutinasPersonalizadas': totalRutinas
          .where((r) => !r.esPredefinida)
          .length,
    };
  }
}
