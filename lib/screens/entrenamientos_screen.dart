import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/entrenamiento.dart';
import '../services/entrenamiento_service.dart';
import 'agregar_entrenamiento_screen.dart';

class EntrenamientosScreen extends StatefulWidget {
  const EntrenamientosScreen({super.key});

  @override
  State<EntrenamientosScreen> createState() => _EntrenamientosScreenState();
}

class _EntrenamientosScreenState extends State<EntrenamientosScreen> {
  final EntrenamientoService _entrenamientoService = EntrenamientoService();
  List<Entrenamiento> _entrenamientos = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarEntrenamientos();
  }

  Future<void> _cargarEntrenamientos() async {
    setState(() => _cargando = true);
    try {
      final entrenamientos = await _entrenamientoService
          .obtenerTodosLosEntrenamientos();
      setState(() {
        _entrenamientos = entrenamientos;
        _cargando = false;
      });
    } catch (e) {
      setState(() => _cargando = false);
      _mostrarError('Error al cargar entrenamientos: $e');
    }
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje), backgroundColor: Colors.red),
    );
  }

  Future<void> _eliminarEntrenamiento(Entrenamiento entrenamiento) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Entrenamiento'),
        content: Text(
          '¿Estás seguro de que quieres eliminar "${entrenamiento.nombre}"?',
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
        await _entrenamientoService.eliminarEntrenamiento(entrenamiento.id!);
        await _cargarEntrenamientos();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Entrenamiento eliminado'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        _mostrarError('Error al eliminar entrenamiento: $e');
      }
    }
  }

  Future<void> _marcarCompletado(Entrenamiento entrenamiento) async {
    final entrenamientoActualizado = entrenamiento.copyWith(
      completado: !entrenamiento.completado,
    );
    try {
      await _entrenamientoService.actualizarEntrenamiento(
        entrenamientoActualizado,
      );
      await _cargarEntrenamientos();
    } catch (e) {
      _mostrarError('Error al actualizar entrenamiento: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Entrenamientos'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _cargarEntrenamientos,
            tooltip: 'Actualizar',
          ),
        ],
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _entrenamientos.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.fitness_center, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No hay entrenamientos registrados',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Toca el botón + para agregar tu primer entrenamiento',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _cargarEntrenamientos,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _entrenamientos.length,
                itemBuilder: (context, index) {
                  final entrenamiento = _entrenamientos[index];
                  return _buildEntrenamientoCard(entrenamiento);
                },
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final resultado = await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (context) => const AgregarEntrenamientoScreen(),
            ),
          );
          if (resultado == true) {
            await _cargarEntrenamientos();
          }
        },
        child: const Icon(Icons.add),
        tooltip: 'Agregar Entrenamiento',
      ),
    );
  }

  Widget _buildEntrenamientoCard(Entrenamiento entrenamiento) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getColorTipo(entrenamiento.tipo),
          child: Icon(_getIconoTipo(entrenamiento.tipo), color: Colors.white),
        ),
        title: Text(
          entrenamiento.nombre,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            decoration: entrenamiento.completado
                ? TextDecoration.lineThrough
                : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${entrenamiento.duracionMinutos} min • ${entrenamiento.rounds} rounds • ${entrenamiento.tipo}',
            ),
            Text('Intensidad: ${entrenamiento.intensidad.toInt()}/10'),
            Text(
              'Fecha: ${DateFormat('dd/MM/yyyy HH:mm').format(entrenamiento.fecha)}',
            ),
            if (entrenamiento.notas.isNotEmpty)
              Text('Notas: ${entrenamiento.notas}'),
            Row(
              children: [
                if (entrenamiento.completado)
                  const Icon(Icons.check_circle, color: Colors.green, size: 16),
                if (entrenamiento.sincronizado)
                  const Icon(Icons.cloud_done, color: Colors.blue, size: 16),
                const Spacer(),
                Text(
                  entrenamiento.completado ? 'Completado' : 'Pendiente',
                  style: TextStyle(
                    color: entrenamiento.completado
                        ? Colors.green
                        : Colors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'toggle':
                _marcarCompletado(entrenamiento);
                break;
              case 'delete':
                _eliminarEntrenamiento(entrenamiento);
                break;
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'toggle',
              child: Row(
                children: [
                  Icon(entrenamiento.completado ? Icons.undo : Icons.check),
                  const SizedBox(width: 8),
                  Text(
                    entrenamiento.completado
                        ? 'Marcar pendiente'
                        : 'Marcar completado',
                  ),
                ],
              ),
            ),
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

  Color _getColorTipo(String tipo) {
    switch (tipo.toLowerCase()) {
      case 'sparring':
        return Colors.red;
      case 'saco':
        return Colors.orange;
      case 'sombra':
        return Colors.blue;
      case 'condicionamiento':
        return Colors.green;
      default:
        return Colors.grey;
    }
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
