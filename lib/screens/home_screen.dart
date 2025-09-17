import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/progreso.dart';
import '../services/entrenamiento_service.dart';
import '../services/progreso_service.dart';
import '../services/sincronizacion_service.dart';
import 'entrenamientos_screen.dart';
import 'progreso_screen.dart';
import 'rutinas_compartidas_screen.dart';
import 'preferencias_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final EntrenamientoService _entrenamientoService = EntrenamientoService();
  final ProgresoService _progresoService = ProgresoService();
  final SincronizacionService _sincronizacionService = SincronizacionService();

  List<dynamic> _entrenamientosRecientes = [];
  Progreso? _ultimoProgreso;
  Map<String, dynamic> _estadoSincronizacion = {};
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    setState(() => _cargando = true);

    try {
      final entrenamientos = await _entrenamientoService
          .obtenerTodosLosEntrenamientos();
      final ultimoProgreso = await _progresoService.obtenerUltimoProgreso();
      final estadoSync = await _sincronizacionService
          .obtenerEstadoSincronizacion();

      setState(() {
        _entrenamientosRecientes = entrenamientos.take(3).toList();
        _ultimoProgreso = ultimoProgreso;
        _estadoSincronizacion = estadoSync;
        _cargando = false;
      });
    } catch (e) {
      setState(() => _cargando = false);
      _mostrarError('Error al cargar datos: $e');
    }
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje), backgroundColor: Colors.red),
    );
  }

  Future<void> _sincronizar() async {
    try {
      await _sincronizacionService.sincronizacionCompleta();
      await _cargarDatos();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sincronización completada'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      _mostrarError('Error en sincronización: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🥊 Mi Entrenamiento de Boxeo'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync),
            onPressed: _sincronizar,
            tooltip: 'Sincronizar',
          ),
        ],
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _cargarDatos,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildEstadoSincronizacion(),
                    const SizedBox(height: 20),
                    _buildResumenEntrenamientos(),
                    const SizedBox(height: 20),
                    _buildUltimoProgreso(),
                    const SizedBox(height: 20),
                    _buildEntrenamientosRecientes(),
                    const SizedBox(height: 20),
                    _buildMenuOpciones(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildEstadoSincronizacion() {
    final ultimaSync =
        _estadoSincronizacion['ultimaSincronizacion'] as DateTime?;
    final pendientes =
        _estadoSincronizacion['entrenamientosPendientes'] as int? ?? 0;
    final progresoPendiente =
        _estadoSincronizacion['progresoPendiente'] as int? ?? 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  pendientes > 0 || progresoPendiente > 0
                      ? Icons.cloud_upload
                      : Icons.cloud_done,
                  color: pendientes > 0 || progresoPendiente > 0
                      ? Colors.orange
                      : Colors.green,
                ),
                const SizedBox(width: 8),
                Text(
                  'Estado de Sincronización',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              ultimaSync != null
                  ? 'Última sync: ${DateFormat('dd/MM HH:mm').format(ultimaSync)}'
                  : 'Nunca sincronizado',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (pendientes > 0 || progresoPendiente > 0) ...[
              const SizedBox(height: 4),
              Text(
                'Pendientes: $pendientes entrenamientos, $progresoPendiente progreso',
                style: const TextStyle(color: Colors.orange),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildResumenEntrenamientos() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Resumen de Entrenamientos',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildEstadistica(
                  'Total',
                  _entrenamientosRecientes.length.toString(),
                ),
                _buildEstadistica('Esta semana', '0'), // TODO: calcular
                _buildEstadistica(
                  'Completados',
                  _entrenamientosRecientes
                      .where((e) => e.completado)
                      .length
                      .toString(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEstadistica(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  Widget _buildUltimoProgreso() {
    if (_ultimoProgreso == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Último Progreso',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              const Text('No hay registros de progreso'),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Último Progreso',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildEstadistica('Peso', '${_ultimoProgreso!.peso} kg'),
                _buildEstadistica(
                  'Flexiones',
                  _ultimoProgreso!.flexiones.toString(),
                ),
                _buildEstadistica(
                  'Abdominales',
                  _ultimoProgreso!.abdominales.toString(),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Fecha: ${DateFormat('dd/MM/yyyy').format(_ultimoProgreso!.fecha)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEntrenamientosRecientes() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Entrenamientos Recientes',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const EntrenamientosScreen(),
                      ),
                    );
                  },
                  child: const Text('Ver todos'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_entrenamientosRecientes.isEmpty)
              const Text('No hay entrenamientos registrados')
            else
              ...(_entrenamientosRecientes.map(
                (entrenamiento) => ListTile(
                  leading: Icon(_getIconoTipo(entrenamiento.tipo)),
                  title: Text(entrenamiento.nombre),
                  subtitle: Text(
                    '${entrenamiento.duracionMinutos} min - ${entrenamiento.tipo}',
                  ),
                  trailing: entrenamiento.completado
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : const Icon(Icons.radio_button_unchecked),
                ),
              )),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuOpciones() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Opciones', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.fitness_center),
              title: const Text('Mis Entrenamientos'),
              subtitle: const Text('Gestionar entrenamientos locales'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const EntrenamientosScreen(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.trending_up),
              title: const Text('Mi Progreso'),
              subtitle: const Text('Ver estadísticas y progreso'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ProgresoScreen(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.fitness_center),
              title: const Text('Rutinas de Calentamiento'),
              subtitle: const Text('Ver rutinas de calentamiento disponibles'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const RutinasCompartidasScreen(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Preferencias'),
              subtitle: const Text('Configurar modo oscuro y rutina diaria'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PreferenciasScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIconoTipo(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'sparring':
        return Icons.sports_mma;
      case 'saco':
        return Icons.sports;
      case 'sombra':
        return Icons.person;
      case 'condicionamiento':
        return Icons.fitness_center;
      default:
        return Icons.sports;
    }
  }
}
