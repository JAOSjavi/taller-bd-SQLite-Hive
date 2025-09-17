import '../models/progreso.dart';
import '../database/database_helper.dart';

class ProgresoService {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> crearProgreso(Progreso progreso) async {
    return await _dbHelper.insertProgreso(progreso);
  }

  Future<List<Progreso>> obtenerTodoElProgreso() async {
    return await _dbHelper.getAllProgreso();
  }

  Future<Progreso?> obtenerProgreso(int id) async {
    return await _dbHelper.getProgreso(id);
  }

  Future<int> actualizarProgreso(Progreso progreso) async {
    return await _dbHelper.updateProgreso(progreso);
  }

  Future<int> eliminarProgreso(int id) async {
    return await _dbHelper.deleteProgreso(id);
  }

  Future<List<Progreso>> obtenerProgresoNoSincronizado() async {
    return await _dbHelper.getProgresoNoSincronizado();
  }

  Future<void> marcarComoSincronizado(int id) async {
    await _dbHelper.marcarProgresoSincronizado(id);
  }

  // Métodos de utilidad
  Future<Progreso?> obtenerUltimoProgreso() async {
    final todo = await obtenerTodoElProgreso();
    if (todo.isNotEmpty) {
      return todo.first; // Ya está ordenado por fecha DESC
    }
    return null;
  }

  Future<List<Progreso>> obtenerProgresoUltimosDias(int dias) async {
    final todo = await obtenerTodoElProgreso();
    final fechaLimite = DateTime.now().subtract(Duration(days: dias));

    return todo.where((p) => p.fecha.isAfter(fechaLimite)).toList();
  }

  Future<Map<String, double>> obtenerEvolucionPeso() async {
    final todo = await obtenerTodoElProgreso();
    final Map<String, double> evolucion = {};

    for (final progreso in todo) {
      final fecha = '${progreso.fecha.day}/${progreso.fecha.month}';
      evolucion[fecha] = progreso.peso;
    }

    return evolucion;
  }

  Future<Map<String, int>> obtenerEvolucionEjercicios() async {
    final todo = await obtenerTodoElProgreso();
    final Map<String, int> evolucion = {};

    for (final progreso in todo) {
      final fecha = '${progreso.fecha.day}/${progreso.fecha.month}';
      evolucion[fecha] =
          progreso.flexiones + progreso.abdominales + progreso.saltos;
    }

    return evolucion;
  }

  Future<double> obtenerPromedioPeso() async {
    final todo = await obtenerTodoElProgreso();
    if (todo.isEmpty) return 0.0;

    final suma = todo.fold(0.0, (sum, p) => sum + p.peso);
    return suma / todo.length;
  }

  Future<int> obtenerMejorFlexiones() async {
    final todo = await obtenerTodoElProgreso();
    if (todo.isEmpty) return 0;

    return todo.map((p) => p.flexiones).reduce((a, b) => a > b ? a : b);
  }

  Future<int> obtenerMejorAbdominales() async {
    final todo = await obtenerTodoElProgreso();
    if (todo.isEmpty) return 0;

    return todo.map((p) => p.abdominales).reduce((a, b) => a > b ? a : b);
  }

  Future<int> obtenerMejorSaltos() async {
    final todo = await obtenerTodoElProgreso();
    if (todo.isEmpty) return 0;

    return todo.map((p) => p.saltos).reduce((a, b) => a > b ? a : b);
  }
}
