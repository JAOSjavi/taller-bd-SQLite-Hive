import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/progreso.dart';
import '../services/progreso_service.dart';
import 'agregar_progreso_screen.dart';

class ProgresoScreen extends StatefulWidget {
  const ProgresoScreen({super.key});

  @override
  State<ProgresoScreen> createState() => _ProgresoScreenState();
}

class _ProgresoScreenState extends State<ProgresoScreen> {
  final ProgresoService _progresoService = ProgresoService();
  List<Progreso> _progreso = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarProgreso();
  }

  Future<void> _cargarProgreso() async {
    setState(() => _cargando = true);
    try {
      final progreso = await _progresoService.obtenerTodoElProgreso();
      setState(() {
        _progreso = progreso;
        _cargando = false;
      });
    } catch (e) {
      setState(() => _cargando = false);
      _mostrarError('Error al cargar progreso: $e');
    }
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje), backgroundColor: Colors.red),
    );
  }

  Future<void> _eliminarProgreso(Progreso progreso) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Registro'),
        content: Text(
          '¿Estás seguro de que quieres eliminar el registro del ${DateFormat('dd/MM/yyyy').format(progreso.fecha)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      try {
        await _progresoService.eliminarProgreso(progreso.id!);
        await _cargarProgreso();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Registro eliminado'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        _mostrarError('Error al eliminar registro: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Progreso'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _cargarProgreso,
            tooltip: 'Actualizar',
          ),
        ],
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _progreso.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.trending_up, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No hay registros de progreso',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Toca el botón + para agregar tu primer registro',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                _buildEstadisticas(),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _cargarProgreso,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _progreso.length,
                      itemBuilder: (context, index) {
                        final progreso = _progreso[index];
                        return _buildProgresoCard(progreso);
                      },
                    ),
                  ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final resultado = await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (context) => const AgregarProgresoScreen(),
            ),
          );
          if (resultado == true) {
            await _cargarProgreso();
          }
        },
        child: const Icon(Icons.add),
        tooltip: 'Agregar Progreso',
      ),
    );
  }

  Widget _buildEstadisticas() {
    if (_progreso.isEmpty) return const SizedBox.shrink();

    final ultimoProgreso = _progreso.first;
    final promedioPeso =
        _progreso.fold(0.0, (sum, p) => sum + p.peso) / _progreso.length;
    final mejorFlexiones = _progreso
        .map((p) => p.flexiones)
        .reduce((a, b) => a > b ? a : b);
    final mejorAbdominales = _progreso
        .map((p) => p.abdominales)
        .reduce((a, b) => a > b ? a : b);

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Estadísticas',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildEstadistica('Peso Actual', '${ultimoProgreso.peso} kg'),
                _buildEstadistica(
                  'Promedio',
                  '${promedioPeso.toStringAsFixed(1)} kg',
                ),
                _buildEstadistica('Mejor Flexiones', mejorFlexiones.toString()),
                _buildEstadistica(
                  'Mejor Abdominales',
                  mejorAbdominales.toString(),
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
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.red,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildProgresoCard(Progreso progreso) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.red,
          child: Text(
            DateFormat('dd').format(progreso.fecha),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          DateFormat('dd/MM/yyyy').format(progreso.fecha),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                _buildMetrica('Peso', '${progreso.peso} kg'),
                const SizedBox(width: 16),
                _buildMetrica('Flexiones', progreso.flexiones.toString()),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                _buildMetrica('Abdominales', progreso.abdominales.toString()),
                const SizedBox(width: 16),
                _buildMetrica('Saltos', progreso.saltos.toString()),
              ],
            ),
            if (progreso.observaciones.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'Notas: ${progreso.observaciones}',
                style: const TextStyle(fontStyle: FontStyle.italic),
              ),
            ],
            const SizedBox(height: 4),
            Row(
              children: [
                if (progreso.sincronizado)
                  const Icon(Icons.cloud_done, color: Colors.blue, size: 16),
                const Spacer(),
                Text(
                  progreso.sincronizado ? 'Sincronizado' : 'Pendiente',
                  style: TextStyle(
                    color: progreso.sincronizado ? Colors.blue : Colors.orange,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'delete') {
              _eliminarProgreso(progreso);
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Eliminar', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }

  Widget _buildMetrica(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.red,
          ),
        ),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}
