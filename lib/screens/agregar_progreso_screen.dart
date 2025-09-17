import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/progreso.dart';
import '../services/progreso_service.dart';

class AgregarProgresoScreen extends StatefulWidget {
  const AgregarProgresoScreen({super.key});

  @override
  State<AgregarProgresoScreen> createState() => _AgregarProgresoScreenState();
}

class _AgregarProgresoScreenState extends State<AgregarProgresoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pesoController = TextEditingController();
  final _flexionesController = TextEditingController();
  final _abdominalesController = TextEditingController();
  final _saltosController = TextEditingController();
  final _observacionesController = TextEditingController();

  DateTime _fechaSeleccionada = DateTime.now();

  final ProgresoService _progresoService = ProgresoService();
  bool _guardando = false;

  @override
  void dispose() {
    _pesoController.dispose();
    _flexionesController.dispose();
    _abdominalesController.dispose();
    _saltosController.dispose();
    _observacionesController.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFecha() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: _fechaSeleccionada,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
    );

    if (fecha != null) {
      setState(() => _fechaSeleccionada = fecha);
    }
  }

  Future<void> _guardarProgreso() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _guardando = true);

    try {
      final progreso = Progreso(
        fecha: _fechaSeleccionada,
        peso: double.parse(_pesoController.text),
        flexiones: int.parse(_flexionesController.text),
        abdominales: int.parse(_abdominalesController.text),
        saltos: int.parse(_saltosController.text),
        observaciones: _observacionesController.text.trim(),
        sincronizado: false,
      );

      await _progresoService.crearProgreso(progreso);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Progreso guardado exitosamente'),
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
        title: const Text('Agregar Progreso'),
        actions: [
          TextButton(
            onPressed: _guardando ? null : _guardarProgreso,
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
              _buildSelectorFecha(),
              const SizedBox(height: 16),
              _buildCampoTexto(
                controller: _pesoController,
                label: 'Peso (kg)',
                hint: 'Ej: 75.5',
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'El peso es obligatorio';
                  }
                  final peso = double.tryParse(value);
                  if (peso == null || peso <= 0) {
                    return 'Ingresa un peso válido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildCampoTexto(
                      controller: _flexionesController,
                      label: 'Flexiones',
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Las flexiones son obligatorias';
                        }
                        final flexiones = int.tryParse(value);
                        if (flexiones == null || flexiones < 0) {
                          return 'Ingresa un número válido';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildCampoTexto(
                      controller: _abdominalesController,
                      label: 'Abdominales',
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Los abdominales son obligatorios';
                        }
                        final abdominales = int.tryParse(value);
                        if (abdominales == null || abdominales < 0) {
                          return 'Ingresa un número válido';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildCampoTexto(
                controller: _saltosController,
                label: 'Saltos',
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Los saltos son obligatorios';
                  }
                  final saltos = int.tryParse(value);
                  if (saltos == null || saltos < 0) {
                    return 'Ingresa un número válido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _buildCampoTexto(
                controller: _observacionesController,
                label: 'Observaciones (opcional)',
                hint: 'Notas sobre tu rendimiento...',
                maxLines: 3,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _guardando ? null : _guardarProgreso,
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
                      : const Text('Guardar Progreso'),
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

  Widget _buildSelectorFecha() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Fecha del registro',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        ListTile(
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
      ],
    );
  }
}
