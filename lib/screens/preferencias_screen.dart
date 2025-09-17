import 'package:flutter/material.dart';
import '../models/preferencias_usuario.dart';
import '../models/rutina_calentamiento.dart';
import '../services/preferencias_service.dart';

class PreferenciasScreen extends StatefulWidget {
  const PreferenciasScreen({super.key});

  @override
  State<PreferenciasScreen> createState() => _PreferenciasScreenState();
}

class _PreferenciasScreenState extends State<PreferenciasScreen> {
  final PreferenciasService _preferenciasService = PreferenciasService();

  PreferenciasUsuario _preferencias = PreferenciasUsuario();
  List<RutinaCalentamiento> _rutinasCalentamiento = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    setState(() => _cargando = true);
    try {
      final preferencias = await _preferenciasService.obtenerPreferencias();
      final rutinas = await _preferenciasService.obtenerRutinasCalentamiento();

      setState(() {
        _preferencias = preferencias;
        _rutinasCalentamiento = rutinas;
        _cargando = false;
      });
    } catch (e) {
      setState(() => _cargando = false);
      _mostrarError('Error al cargar preferencias: $e');
    }
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje), backgroundColor: Colors.red),
    );
  }

  Future<void> _actualizarPreferencias() async {
    try {
      await _preferenciasService.actualizarPreferencias(_preferencias);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Preferencias guardadas'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      _mostrarError('Error al guardar preferencias: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Preferencias'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _actualizarPreferencias,
            tooltip: 'Guardar cambios',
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
                    _buildSeccionApariencia(),
                    const SizedBox(height: 20),
                    _buildSeccionRutinaDiaria(),
                    const SizedBox(height: 20),
                    _buildSeccionNotificaciones(),
                    const SizedBox(height: 20),
                    _buildSeccionRutinasCalentamiento(),
                    const SizedBox(height: 20),
                    _buildSeccionConfiguracion(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSeccionApariencia() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Apariencia',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Modo Oscuro'),
              subtitle: const Text('Cambiar entre tema claro y oscuro'),
              value: _preferencias.modoOscuro,
              onChanged: (value) {
                setState(() {
                  _preferencias = _preferencias.copyWith(modoOscuro: value);
                });
              },
              secondary: const Icon(Icons.dark_mode),
            ),
            SwitchListTile(
              title: const Text('Sonido Activado'),
              subtitle: const Text('Reproducir sonidos en la aplicación'),
              value: _preferencias.sonidoActivado,
              onChanged: (value) {
                setState(() {
                  _preferencias = _preferencias.copyWith(sonidoActivado: value);
                });
              },
              secondary: const Icon(Icons.volume_up),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeccionRutinaDiaria() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Rutina Diaria',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.fitness_center),
              title: const Text('Rutina de Calentamiento'),
              subtitle: Text(_obtenerNombreRutina(_preferencias.rutinaDiaria)),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: _mostrarSelectorRutina,
            ),
            ListTile(
              leading: const Icon(Icons.timer),
              title: const Text('Duración del Calentamiento'),
              subtitle: Text('${_preferencias.duracionCalentamiento} minutos'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: _mostrarSelectorDuracion,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeccionNotificaciones() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Notificaciones',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Notificaciones Activas'),
              subtitle: const Text('Recibir recordatorios de entrenamiento'),
              value: _preferencias.notificacionesActivas,
              onChanged: (value) {
                setState(() {
                  _preferencias = _preferencias.copyWith(
                    notificacionesActivas: value,
                  );
                });
              },
              secondary: const Icon(Icons.notifications),
            ),
            if (_preferencias.notificacionesActivas)
              ListTile(
                leading: const Icon(Icons.access_time),
                title: const Text('Hora de Notificación'),
                subtitle: Text(_preferencias.horaNotificacion),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: _mostrarSelectorHora,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeccionRutinasCalentamiento() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Rutinas de Calentamiento',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextButton.icon(
                  onPressed: _mostrarRutinasCalentamiento,
                  icon: const Icon(Icons.list),
                  label: const Text('Ver todas'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('${_rutinasCalentamiento.length} rutinas disponibles'),
          ],
        ),
      ),
    );
  }

  Widget _buildSeccionConfiguracion() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Configuración',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.language),
              title: const Text('Idioma'),
              subtitle: Text(_preferencias.idioma.toUpperCase()),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: _mostrarSelectorIdioma,
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.refresh, color: Colors.orange),
              title: const Text('Resetear Preferencias'),
              subtitle: const Text('Volver a la configuración por defecto'),
              onTap: _resetearPreferencias,
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Resetear Rutinas'),
              subtitle: const Text('Eliminar todas las rutinas personalizadas'),
              onTap: _resetearRutinas,
            ),
          ],
        ),
      ),
    );
  }

  String _obtenerNombreRutina(String id) {
    final rutina = _rutinasCalentamiento.firstWhere(
      (r) => r.id == id,
      orElse: () => RutinaCalentamiento(
        id: id,
        nombre: 'Rutina no encontrada',
        descripcion: '',
        ejercicios: [],
        duracionMinutos: 0,
        nivel: 'principiante',
      ),
    );
    return rutina.nombre;
  }

  Future<void> _mostrarSelectorRutina() async {
    final rutinaSeleccionada = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Seleccionar Rutina de Calentamiento'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: _rutinasCalentamiento.length,
            itemBuilder: (context, index) {
              final rutina = _rutinasCalentamiento[index];
              return ListTile(
                title: Text(rutina.nombre),
                subtitle: Text(
                  '${rutina.duracionMinutos} min • ${rutina.nivel}',
                ),
                trailing: _preferencias.rutinaDiaria == rutina.id
                    ? const Icon(Icons.check, color: Colors.green)
                    : null,
                onTap: () => Navigator.pop(context, rutina.id),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );

    if (rutinaSeleccionada != null) {
      setState(() {
        _preferencias = _preferencias.copyWith(
          rutinaDiaria: rutinaSeleccionada,
        );
      });
    }
  }

  Future<void> _mostrarSelectorDuracion() async {
    final duracionSeleccionada = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Duración del Calentamiento'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(6, (index) {
            final duracion = (index + 1) * 5; // 5, 10, 15, 20, 25, 30
            return ListTile(
              title: Text('$duracion minutos'),
              trailing: _preferencias.duracionCalentamiento == duracion
                  ? const Icon(Icons.check, color: Colors.green)
                  : null,
              onTap: () => Navigator.pop(context, duracion),
            );
          }),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );

    if (duracionSeleccionada != null) {
      setState(() {
        _preferencias = _preferencias.copyWith(
          duracionCalentamiento: duracionSeleccionada,
        );
      });
    }
  }

  Future<void> _mostrarSelectorHora() async {
    final horaActual = _preferencias.horaNotificacion.split(':');
    final hora = TimeOfDay(
      hour: int.parse(horaActual[0]),
      minute: int.parse(horaActual[1]),
    );

    final horaSeleccionada = await showTimePicker(
      context: context,
      initialTime: hora,
    );

    if (horaSeleccionada != null) {
      final horaString =
          '${horaSeleccionada.hour.toString().padLeft(2, '0')}:${horaSeleccionada.minute.toString().padLeft(2, '0')}';
      setState(() {
        _preferencias = _preferencias.copyWith(horaNotificacion: horaString);
      });
    }
  }

  Future<void> _mostrarSelectorIdioma() async {
    final idiomas = ['es', 'en'];
    final idiomaSeleccionado = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Seleccionar Idioma'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: idiomas.map((idioma) {
            return ListTile(
              title: Text(idioma == 'es' ? 'Español' : 'English'),
              trailing: _preferencias.idioma == idioma
                  ? const Icon(Icons.check, color: Colors.green)
                  : null,
              onTap: () => Navigator.pop(context, idioma),
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );

    if (idiomaSeleccionado != null) {
      setState(() {
        _preferencias = _preferencias.copyWith(idioma: idiomaSeleccionado);
      });
    }
  }

  Future<void> _mostrarRutinasCalentamiento() async {
    // TODO: Implementar pantalla completa de rutinas de calentamiento
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pantalla de rutinas en desarrollo')),
    );
  }

  Future<void> _resetearPreferencias() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Resetear Preferencias'),
        content: const Text(
          '¿Estás seguro de que quieres resetear todas las preferencias?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Resetear'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      try {
        await _preferenciasService.resetearPreferencias();
        await _cargarDatos();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Preferencias reseteadas'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        _mostrarError('Error al resetear preferencias: $e');
      }
    }
  }

  Future<void> _resetearRutinas() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Resetear Rutinas'),
        content: const Text(
          '¿Estás seguro de que quieres eliminar todas las rutinas personalizadas?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Resetear'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      try {
        await _preferenciasService.resetearRutinasCalentamiento();
        await _cargarDatos();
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
}
