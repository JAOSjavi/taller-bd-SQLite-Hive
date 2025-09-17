import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/rutina_calentamiento.dart';
import '../services/preferencias_service.dart';

class RutinasCompartidasScreen extends StatefulWidget {
  const RutinasCompartidasScreen({super.key});

  @override
  State<RutinasCompartidasScreen> createState() =>
      _RutinasCompartidasScreenState();
}

class _RutinasCompartidasScreenState extends State<RutinasCompartidasScreen> {
  final PreferenciasService _preferenciasService = PreferenciasService();
  List<RutinaCalentamiento> _rutinas = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarRutinas();
  }

  Future<void> _cargarRutinas() async {
    setState(() => _cargando = true);
    try {
      final rutinas = await _preferenciasService.obtenerRutinasCalentamiento();
      setState(() {
        _rutinas = rutinas;
        _cargando = false;
      });
    } catch (e) {
      setState(() => _cargando = false);
      _mostrarError('Error al cargar rutinas: $e');
    }
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje), backgroundColor: Colors.red),
    );
  }

  Future<void> _descargarRutinas() async {
    try {
      // Simular descarga de rutinas desde la nube
      await Future.delayed(const Duration(seconds: 1));
      await _cargarRutinas();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Rutinas sincronizadas'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      _mostrarError('Error al sincronizar rutinas: $e');
    }
  }

  Future<void> _limpiarRutinas() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Limpiar Rutinas'),
        content: const Text(
          '¿Estás seguro de que quieres eliminar todas las rutinas compartidas?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Limpiar'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      try {
        await _preferenciasService.resetearRutinasCalentamiento();
        await _cargarRutinas();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Rutinas reseteadas'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        _mostrarError('Error al resetear rutinas: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rutinas de Calentamiento'),
        actions: [
          IconButton(
            icon: const Icon(Icons.cloud_download),
            onPressed: _descargarRutinas,
            tooltip: 'Descargar desde la nube',
          ),
          if (_rutinas.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear_all),
              onPressed: _limpiarRutinas,
              tooltip: 'Limpiar todas',
            ),
        ],
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _rutinas.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.share, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No hay rutinas de calentamiento',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Las rutinas de calentamiento se cargan automáticamente',
                    style: TextStyle(color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _cargarRutinas,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _rutinas.length,
                itemBuilder: (context, index) {
                  final rutina = _rutinas[index];
                  return _buildRutinaCard(rutina);
                },
              ),
            ),
    );
  }

  Widget _buildRutinaCard(RutinaCalentamiento rutina) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: _getColorNivel(rutina.nivel),
          child: Text(
            rutina.nivel[0].toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          rutina.nombre,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${rutina.duracionMinutos} min • ${rutina.ejercicios.length} ejercicios',
            ),
            Row(
              children: [
                Icon(
                  rutina.esPredefinida ? Icons.star : Icons.person,
                  color: rutina.esPredefinida ? Colors.amber : Colors.blue,
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(rutina.esPredefinida ? 'Predefinida' : 'Personalizada'),
                const Spacer(),
                Text(
                  DateFormat('dd/MM/yyyy').format(rutina.fechaCreacion),
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (rutina.descripcion.isNotEmpty) ...[
                  const Text(
                    'Descripción:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(rutina.descripcion),
                  const SizedBox(height: 12),
                ],
                const Text(
                  'Ejercicios:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ...rutina.ejercicios.asMap().entries.map((entry) {
                  final index = entry.key;
                  final ejercicio = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Text(ejercicio)),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _buildChipNivel(rutina.nivel),
                    const Spacer(),
                    ElevatedButton.icon(
                      onPressed: () {
                        _mostrarDetallesRutina(rutina);
                      },
                      icon: const Icon(Icons.info_outline),
                      label: const Text('Ver Detalles'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChipNivel(String nivel) {
    Color color;
    switch (nivel.toLowerCase()) {
      case 'principiante':
        color = Colors.green;
        break;
      case 'intermedio':
        color = Colors.orange;
        break;
      case 'avanzado':
        color = Colors.red;
        break;
      default:
        color = Colors.grey;
    }

    return Chip(
      label: Text(
        nivel.toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
      backgroundColor: color,
    );
  }

  Color _getColorNivel(String nivel) {
    switch (nivel.toLowerCase()) {
      case 'principiante':
        return Colors.green;
      case 'intermedio':
        return Colors.orange;
      case 'avanzado':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _mostrarDetallesRutina(RutinaCalentamiento rutina) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(rutina.nombre),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Duración: ${rutina.duracionMinutos} minutos'),
              Text('Nivel: ${rutina.nivel}'),
              Text(
                'Tipo: ${rutina.esPredefinida ? 'Predefinida' : 'Personalizada'}',
              ),
              Text(
                'Fecha: ${DateFormat('dd/MM/yyyy').format(rutina.fechaCreacion)}',
              ),
              if (rutina.descripcion.isNotEmpty) ...[
                const SizedBox(height: 8),
                const Text(
                  'Descripción:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(rutina.descripcion),
              ],
              const SizedBox(height: 8),
              const Text(
                'Ejercicios:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              ...rutina.ejercicios.asMap().entries.map((entry) {
                final index = entry.key;
                final ejercicio = entry.value;
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text('${index + 1}. $ejercicio'),
                );
              }),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}
