import '../models/entrenamiento.dart';
import '../database/database_helper.dart';

class EntrenamientoService {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> crearEntrenamiento(Entrenamiento entrenamiento) async {
    return await _dbHelper.insertEntrenamiento(entrenamiento);
  }

  Future<List<Entrenamiento>> obtenerTodosLosEntrenamientos() async {
    return await _dbHelper.getAllEntrenamientos();
  }

  Future<Entrenamiento?> obtenerEntrenamiento(int id) async {
    return await _dbHelper.getEntrenamiento(id);
  }

  Future<int> actualizarEntrenamiento(Entrenamiento entrenamiento) async {
    return await _dbHelper.updateEntrenamiento(entrenamiento);
  }

  Future<int> eliminarEntrenamiento(int id) async {
    return await _dbHelper.deleteEntrenamiento(id);
  }

  Future<List<Entrenamiento>> obtenerEntrenamientosNoSincronizados() async {
    return await _dbHelper.getEntrenamientosNoSincronizados();
  }

  Future<void> marcarComoSincronizado(int id) async {
    await _dbHelper.marcarEntrenamientoSincronizado(id);
  }

  // Métodos de utilidad
  Future<List<Entrenamiento>> obtenerEntrenamientosPorTipo(String tipo) async {
    final todos = await obtenerTodosLosEntrenamientos();
    return todos.where((e) => e.tipo == tipo).toList();
  }

  Future<List<Entrenamiento>> obtenerEntrenamientosPorFecha(
    DateTime fecha,
  ) async {
    final todos = await obtenerTodosLosEntrenamientos();
    return todos
        .where(
          (e) =>
              e.fecha.year == fecha.year &&
              e.fecha.month == fecha.month &&
              e.fecha.day == fecha.day,
        )
        .toList();
  }

  Future<Map<String, int>> obtenerEstadisticasPorTipo() async {
    final todos = await obtenerTodosLosEntrenamientos();
    final Map<String, int> estadisticas = {};

    for (final entrenamiento in todos) {
      estadisticas[entrenamiento.tipo] =
          (estadisticas[entrenamiento.tipo] ?? 0) + 1;
    }

    return estadisticas;
  }

  Future<double> obtenerPromedioIntensidad() async {
    final todos = await obtenerTodosLosEntrenamientos();
    if (todos.isEmpty) return 0.0;

    final suma = todos.fold(0.0, (sum, e) => sum + e.intensidad);
    return suma / todos.length;
  }

  Future<int> obtenerTotalMinutosEntrenados() async {
    final todos = await obtenerTodosLosEntrenamientos();
    return todos.fold<int>(0, (sum, e) => sum + e.duracionMinutos);
  }
}
