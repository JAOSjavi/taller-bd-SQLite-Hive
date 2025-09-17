import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/entrenamiento.dart';
import '../services/entrenamiento_service.dart';

class AgregarEntrenamientoScreen extends StatefulWidget {
  const AgregarEntrenamientoScreen({super.key});

  @override
  State<AgregarEntrenamientoScreen> createState() =>
      _AgregarEntrenamientoScreenState();
}

class _AgregarEntrenamientoScreenState
    extends State<AgregarEntrenamientoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _duracionController = TextEditingController();
  final _roundsController = TextEditingController();
  final _notasController = TextEditingController();

  String _tipoSeleccionado = 'sparring';
  double _intensidad = 5.0;
  DateTime _fechaSeleccionada = DateTime.now();
  TimeOfDay _horaSeleccionada = TimeOfDay.now();

  final EntrenamientoService _entrenamientoService = EntrenamientoService();
  bool _guardando = false;

  final List<String> _tiposEntrenamiento = [
    'sparring',
    'saco',
    'sombra',
    'condicionamiento',
  ];

  @override
  void dispose() {
    _nombreController.dispose();
    _duracionController.dispose();
    _roundsController.dispose();
    _notasController.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFecha() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: _fechaSeleccionada,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );

    if (fecha != null) {
      setState(() => _fechaSeleccionada = fecha);
    }
  }

  Future<void> _seleccionarHora() async {
    final hora = await showTimePicker(
      context: context,
      initialTime: _horaSeleccionada,
    );

    if (hora != null) {
      setState(() => _horaSeleccionada = hora);
    }
  }

  Future<void> _guardarEntrenamiento() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _guardando = true);

    try {
      final fechaCompleta = DateTime(
        _fechaSeleccionada.year,
        _fechaSeleccionada.month,
        _fechaSeleccionada.day,
        _horaSeleccionada.hour,
        _horaSeleccionada.minute,
      );

      final entrenamiento = Entrenamiento(
        nombre: _nombreController.text.trim(),
        fecha: fechaCompleta,
        duracionMinutos: int.parse(_duracionController.text),
        tipo: _tipoSeleccionado,
        rounds: int.parse(_roundsController.text),
        notas: _notasController.text.trim(),
        intensidad: _intensidad,
        completado: false,
        sincronizado: false,
      );

      await _entrenamientoService.crearEntrenamiento(entrenamiento);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Entrenamiento guardado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _guardando = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Agregar Entrenamiento'),
        actions: [
          TextButton(
            onPressed: _guardando ? null : _guardarEntrenamiento,
            child: _guardando
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Guardar'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCampoTexto(
                controller: _nombreController,
                label: 'Nombre del entrenamiento',
                hint: 'Ej: Entrenamiento de sparring',
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'El nombre es obligatorio';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _buildSelectorTipo(),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildCampoTexto(
                      controller: _duracionController,
                      label: 'Duración (minutos)',
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'La duración es obligatoria';
                        }
                        final duracion = int.tryParse(value);
                        if (duracion == null || duracion <= 0) {
                          return 'Ingresa una duración válida';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildCampoTexto(
                      controller: _roundsController,
                      label: 'Rounds',
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Los rounds son obligatorios';
                        }
                        final rounds = int.tryParse(value);
                        if (rounds == null || rounds <= 0) {
                          return 'Ingresa un número válido';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildSelectorIntensidad(),
              const SizedBox(height: 16),
              _buildSelectorFechaHora(),
              const SizedBox(height: 16),
              _buildCampoTexto(
                controller: _notasController,
                label: 'Notas (opcional)',
                hint: 'Observaciones sobre el entrenamiento...',
                maxLines: 3,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _guardando ? null : _guardarEntrenamiento,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _guardando
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            SizedBox(width: 12),
                            Text('Guardando...'),
                          ],
                        )
                      : const Text('Guardar Entrenamiento'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCampoTexto({
    required TextEditingController controller,
    required String label,
    String? hint,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: const OutlineInputBorder(),
      ),
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
      maxLines: maxLines,
    );
  }

  Widget _buildSelectorTipo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tipo de entrenamiento',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _tipoSeleccionado,
          decoration: const InputDecoration(border: OutlineInputBorder()),
          items: _tiposEntrenamiento.map((tipo) {
            return DropdownMenuItem(
              value: tipo,
              child: Row(
                children: [
                  Icon(_getIconoTipo(tipo)),
                  const SizedBox(width: 8),
                  Text(tipo.toUpperCase()),
                ],
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() => _tipoSeleccionado = value!);
          },
        ),
      ],
    );
  }

  Widget _buildSelectorIntensidad() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Intensidad: ${_intensidad.toInt()}/10',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        Slider(
          value: _intensidad,
          min: 1,
          max: 10,
          divisions: 9,
          label: _intensidad.toInt().toString(),
          onChanged: (value) {
            setState(() => _intensidad = value);
          },
        ),
      ],
    );
  }

  Widget _buildSelectorFechaHora() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Fecha y hora',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: ListTile(
                leading: const Icon(Icons.calendar_today),
                title: Text(
                  '${_fechaSeleccionada.day}/${_fechaSeleccionada.month}/${_fechaSeleccionada.year}',
                ),
                onTap: _seleccionarFecha,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: const BorderSide(color: Colors.grey),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ListTile(
                leading: const Icon(Icons.access_time),
                title: Text(
                  '${_horaSeleccionada.hour.toString().padLeft(2, '0')}:${_horaSeleccionada.minute.toString().padLeft(2, '0')}',
                ),
                onTap: _seleccionarHora,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: const BorderSide(color: Colors.grey),
                ),
              ),
            ),
          ],
        ),
      ],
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
