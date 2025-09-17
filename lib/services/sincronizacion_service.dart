import '../models/entrenamiento.dart';
import '../models/progreso.dart';
import '../database/database_helper.dart';
import '../database/hive_service.dart';

class SincronizacionService {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final HiveService _hiveService = HiveService();

  // Sincronizar datos locales hacia la nube
  Future<void> sincronizarHaciaNube() async {
    try {
      // Obtener datos no sincronizados
      final entrenamientosNoSync = await _dbHelper
          .getEntrenamientosNoSincronizados();
      final progresoNoSync = await _dbHelper.getProgresoNoSincronizado();

      // Simular subida de entrenamientos
      for (final entrenamiento in entrenamientosNoSync) {
        await _simularSubidaEntrenamiento(entrenamiento);
        await _dbHelper.marcarEntrenamientoSincronizado(entrenamiento.id!);
      }

      // Simular subida de progreso
      for (final progreso in progresoNoSync) {
        await _simularSubidaProgreso(progreso);
        await _dbHelper.marcarProgresoSincronizado(progreso.id!);
      }

      // Marcar última sincronización
      final preferencias = await _hiveService.obtenerPreferencias();
      await _hiveService.guardarPreferencias(
        preferencias.copyWith(ultimaActualizacion: DateTime.now()),
      );

      print('Sincronización hacia la nube completada');
    } catch (e) {
      print('Error en sincronización hacia la nube: $e');
      rethrow;
    }
  }

  // Sincronizar datos desde la nube hacia local
  Future<void> sincronizarDesdeNube() async {
    try {
      // Simular descarga de preferencias desde la nube
      await _simularDescargaPreferencias();

      print('Preferencias sincronizadas desde la nube');

      // Marcar última sincronización
      await _hiveService.guardarPreferencias(
        (await _hiveService.obtenerPreferencias()).copyWith(
          ultimaActualizacion: DateTime.now(),
        ),
      );
    } catch (e) {
      print('Error en sincronización desde la nube: $e');
      rethrow;
    }
  }

  // Sincronización completa (bidireccional)
  Future<void> sincronizacionCompleta() async {
    try {
      print('Iniciando sincronización completa...');

      // Primero subir datos locales
      await sincronizarHaciaNube();

      // Luego descargar datos de la nube
      await sincronizarDesdeNube();

      print('Sincronización completa finalizada');
    } catch (e) {
      print('Error en sincronización completa: $e');
      rethrow;
    }
  }

  // Obtener estado de sincronización
  Future<Map<String, dynamic>> obtenerEstadoSincronizacion() async {
    final preferencias = await _hiveService.obtenerPreferencias();
    final entrenamientosNoSync = await _dbHelper
        .getEntrenamientosNoSincronizados();
    final progresoNoSync = await _dbHelper.getProgresoNoSincronizado();
    final rutinasCalentamiento = await _hiveService
        .obtenerRutinasCalentamiento();

    return {
      'ultimaSincronizacion': preferencias.ultimaActualizacion,
      'entrenamientosPendientes': entrenamientosNoSync.length,
      'progresoPendiente': progresoNoSync.length,
      'rutinasCalentamiento': rutinasCalentamiento.length,
      'necesitaSincronizacion':
          entrenamientosNoSync.isNotEmpty || progresoNoSync.isNotEmpty,
    };
  }

  // Métodos privados para simular comunicación con la nube
  Future<void> _simularSubidaEntrenamiento(Entrenamiento entrenamiento) async {
    // Simular delay de red
    await Future.delayed(const Duration(milliseconds: 500));
    print('Subiendo entrenamiento: ${entrenamiento.nombre}');
  }

  Future<void> _simularSubidaProgreso(Progreso progreso) async {
    // Simular delay de red
    await Future.delayed(const Duration(milliseconds: 300));
    print(
      'Subiendo progreso del ${progreso.fecha.day}/${progreso.fecha.month}',
    );
  }

  Future<void> _simularDescargaPreferencias() async {
    // Simular delay de red
    await Future.delayed(const Duration(milliseconds: 800));
    print('Descargando preferencias desde la nube...');

    // Simular actualización de preferencias desde la nube
    final preferenciasActuales = await _hiveService.obtenerPreferencias();
    // En un caso real, aquí se descargarían las preferencias del servidor
    // Por ahora solo actualizamos la fecha de última sincronización
    await _hiveService.guardarPreferencias(
      preferenciasActuales.copyWith(ultimaActualizacion: DateTime.now()),
    );
  }

  // Verificar si hay datos pendientes de sincronización
  Future<bool> hayDatosPendientes() async {
    final entrenamientosNoSync = await _dbHelper
        .getEntrenamientosNoSincronizados();
    final progresoNoSync = await _dbHelper.getProgresoNoSincronizado();

    return entrenamientosNoSync.isNotEmpty || progresoNoSync.isNotEmpty;
  }

  // Obtener resumen de datos pendientes
  Future<String> obtenerResumenPendientes() async {
    final entrenamientosNoSync = await _dbHelper
        .getEntrenamientosNoSincronizados();
    final progresoNoSync = await _dbHelper.getProgresoNoSincronizado();

    if (entrenamientosNoSync.isEmpty && progresoNoSync.isEmpty) {
      return 'Todo sincronizado';
    }

    final List<String> pendientes = [];
    if (entrenamientosNoSync.isNotEmpty) {
      pendientes.add('${entrenamientosNoSync.length} entrenamientos');
    }
    if (progresoNoSync.isNotEmpty) {
      pendientes.add('${progresoNoSync.length} registros de progreso');
    }

    return 'Pendientes: ${pendientes.join(', ')}';
  }
}
