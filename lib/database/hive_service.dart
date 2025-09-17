import 'package:hive_flutter/hive_flutter.dart';
import '../models/preferencias_usuario.dart';
import '../models/rutina_calentamiento.dart';

class HiveService {
  static final HiveService _instance = HiveService._internal();
  factory HiveService() => _instance;
  HiveService._internal();

  late Box<PreferenciasUsuario> _preferenciasBox;
  late Box<RutinaCalentamiento> _rutinasCalentamientoBox;

  Future<void> init() async {
    await Hive.initFlutter();

    // Registrar adaptadores
    Hive.registerAdapter(PreferenciasUsuarioAdapter());
    Hive.registerAdapter(RutinaCalentamientoAdapter());

    // Abrir cajas
    _preferenciasBox = await Hive.openBox<PreferenciasUsuario>(
      'preferencias_usuario',
    );
    _rutinasCalentamientoBox = await Hive.openBox<RutinaCalentamiento>(
      'rutinas_calentamiento',
    );

    // Inicializar preferencias por defecto si no existen
    await _inicializarPreferenciasPorDefecto();
    await _inicializarRutinasCalentamientoPorDefecto();
  }

  // Métodos para Preferencias de Usuario
  Future<void> guardarPreferencias(PreferenciasUsuario preferencias) async {
    await _preferenciasBox.put('usuario', preferencias);
  }

  Future<PreferenciasUsuario> obtenerPreferencias() async {
    final preferencias = _preferenciasBox.get('usuario');
    if (preferencias == null) {
      final preferenciasPorDefecto = PreferenciasUsuario();
      await guardarPreferencias(preferenciasPorDefecto);
      return preferenciasPorDefecto;
    }
    return preferencias;
  }

  Future<void> actualizarModoOscuro(bool modoOscuro) async {
    final preferencias = await obtenerPreferencias();
    final nuevasPreferencias = preferencias.copyWith(modoOscuro: modoOscuro);
    await guardarPreferencias(nuevasPreferencias);
  }

  Future<void> actualizarRutinaDiaria(String rutinaId) async {
    final preferencias = await obtenerPreferencias();
    final nuevasPreferencias = preferencias.copyWith(rutinaDiaria: rutinaId);
    await guardarPreferencias(nuevasPreferencias);
  }

  Future<void> actualizarDuracionCalentamiento(int duracion) async {
    final preferencias = await obtenerPreferencias();
    final nuevasPreferencias = preferencias.copyWith(
      duracionCalentamiento: duracion,
    );
    await guardarPreferencias(nuevasPreferencias);
  }

  Future<void> actualizarNotificaciones(bool activas, String hora) async {
    final preferencias = await obtenerPreferencias();
    final nuevasPreferencias = preferencias.copyWith(
      notificacionesActivas: activas,
      horaNotificacion: hora,
    );
    await guardarPreferencias(nuevasPreferencias);
  }

  // Métodos para Rutinas de Calentamiento
  Future<void> guardarRutinaCalentamiento(RutinaCalentamiento rutina) async {
    await _rutinasCalentamientoBox.put(rutina.id, rutina);
  }

  Future<List<RutinaCalentamiento>> obtenerRutinasCalentamiento() async {
    return _rutinasCalentamientoBox.values.toList();
  }

  Future<RutinaCalentamiento?> obtenerRutinaCalentamiento(String id) async {
    return _rutinasCalentamientoBox.get(id);
  }

  Future<void> eliminarRutinaCalentamiento(String id) async {
    await _rutinasCalentamientoBox.delete(id);
  }

  // Métodos de inicialización
  Future<void> _inicializarPreferenciasPorDefecto() async {
    if (!_preferenciasBox.containsKey('usuario')) {
      final preferenciasPorDefecto = PreferenciasUsuario();
      await guardarPreferencias(preferenciasPorDefecto);
    }
  }

  Future<void> _inicializarRutinasCalentamientoPorDefecto() async {
    if (_rutinasCalentamientoBox.isEmpty) {
      final rutinasPorDefecto = [
        RutinaCalentamiento(
          id: 'calentamiento_basico',
          nombre: 'Calentamiento Básico',
          descripcion:
              'Rutina de calentamiento fundamental para cualquier entrenamiento',
          ejercicios: [
            'Rotación de hombros',
            'Círculos con brazos',
            'Rotación de cuello',
            'Estiramiento lateral',
            'Círculos con tobillos',
            'Saltos suaves en el lugar',
          ],
          duracionMinutos: 10,
          nivel: 'principiante',
          esPredefinida: true,
        ),
        RutinaCalentamiento(
          id: 'calentamiento_intenso',
          nombre: 'Calentamiento Intenso',
          descripcion:
              'Calentamiento más completo para entrenamientos exigentes',
          ejercicios: [
            'Trote en el lugar',
            'Jumping jacks',
            'Burpees suaves',
            'Estiramiento dinámico',
            'Rotación de cadera',
            'Movimientos de boxeo sin impacto',
            'Estiramiento de isquiotibiales',
          ],
          duracionMinutos: 15,
          nivel: 'intermedio',
          esPredefinida: true,
        ),
        RutinaCalentamiento(
          id: 'calentamiento_avanzado',
          nombre: 'Calentamiento Avanzado',
          descripcion: 'Calentamiento completo para boxeadores experimentados',
          ejercicios: [
            'Sombra con movimiento',
            'Saltos con rodillas altas',
            'Mountain climbers',
            'Estiramiento dinámico completo',
            'Rotación de tronco',
            'Movimientos de defensa',
            'Estiramiento de flexores',
            'Activación de core',
          ],
          duracionMinutos: 20,
          nivel: 'avanzado',
          esPredefinida: true,
        ),
      ];

      for (final rutina in rutinasPorDefecto) {
        await guardarRutinaCalentamiento(rutina);
      }
    }
  }

  // Métodos de utilidad
  Future<void> resetearPreferencias() async {
    await _preferenciasBox.clear();
    await _inicializarPreferenciasPorDefecto();
  }

  Future<void> resetearRutinasCalentamiento() async {
    await _rutinasCalentamientoBox.clear();
    await _inicializarRutinasCalentamientoPorDefecto();
  }

  Future<void> cerrar() async {
    await _preferenciasBox.close();
    await _rutinasCalentamientoBox.close();
  }
}
