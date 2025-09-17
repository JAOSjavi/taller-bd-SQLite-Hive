# 🥊 Mi Entrenamiento de Boxeo

Una aplicación Flutter que demuestra el uso de dos bases de datos diferentes:
- **SQLite** para almacenamiento local
- **Hive** para sincronización en la nube

## 📱 Funcionalidades

### Base de Datos Local (SQLite)
- **Entrenamientos**: Registra tus sesiones de entrenamiento con detalles como duración, tipo, intensidad y notas
- **Progreso**: Lleva un seguimiento de tu condición física (peso, flexiones, abdominales, saltos)
- **Trabajo offline**: Funciona completamente sin conexión a internet

### Base de Datos en la Nube (Hive)
- **Preferencias de Usuario**: Configuración de modo oscuro, rutina diaria, notificaciones
- **Rutinas de Calentamiento**: Rutinas predefinidas y personalizadas de calentamiento
- **Sincronización**: Sincroniza preferencias entre dispositivos

## 🏗️ Arquitectura

### Modelos de Datos
- `Entrenamiento`: Información de sesiones de entrenamiento
- `Progreso`: Registros de condición física
- `PreferenciasUsuario`: Configuración del usuario (modo oscuro, rutina diaria, etc.)
- `RutinaCalentamiento`: Rutinas de calentamiento predefinidas y personalizadas

### Servicios
- `EntrenamientoService`: Manejo de entrenamientos en SQLite
- `ProgresoService`: Manejo de progreso en SQLite
- `PreferenciasService`: Manejo de preferencias de usuario en Hive
- `SincronizacionService`: Coordinación entre SQLite y Hive
- `HiveService`: Manejo de preferencias y rutinas de calentamiento

### Pantallas
- `HomeScreen`: Dashboard principal con resumen
- `EntrenamientosScreen`: Lista y gestión de entrenamientos
- `ProgresoScreen`: Visualización de progreso físico
- `RutinasCompartidasScreen`: Rutinas de calentamiento disponibles
- `PreferenciasScreen`: Configuración de preferencias del usuario

## 🚀 Instalación

1. Clona el repositorio
2. Instala las dependencias:
   ```bash
   flutter pub get
   ```
3. Genera los adaptadores de Hive:
   ```bash
   flutter packages pub run build_runner build
   ```
4. Ejecuta la aplicación:
   ```bash
   flutter run
   ```

## 📊 Demostración de Bases de Datos

### SQLite (Local)
- Almacena entrenamientos y progreso localmente
- Funciona sin conexión a internet
- Datos persistentes en el dispositivo

### Hive (Preferencias)
- Almacena preferencias del usuario (modo oscuro, rutina diaria)
- Rutinas de calentamiento predefinidas y personalizadas
- Sincronización de configuraciones entre dispositivos

## 🎯 Casos de Uso

1. **Entrenamiento Offline**: Registra entrenamientos sin internet
2. **Preferencias**: Configura modo oscuro y rutina diaria de calentamiento
3. **Sincronización**: Sincroniza preferencias entre dispositivos
4. **Progreso**: Visualiza tu evolución física

## 🛠️ Tecnologías Utilizadas

- **Flutter**: Framework de desarrollo
- **SQLite**: Base de datos local (sqflite)
- **Hive**: Base de datos en la nube
- **Material Design**: Interfaz de usuario

## 📱 Capturas de Pantalla

La aplicación incluye:
- Dashboard con resumen de entrenamientos
- Formularios para agregar entrenamientos y progreso
- Lista de rutinas compartidas de la comunidad
- Indicadores de sincronización

## 🔄 Flujo de Sincronización

1. **Datos Locales**: Se guardan en SQLite
2. **Sincronización**: Se envían a Hive cuando hay internet
3. **Descarga**: Se obtienen rutinas de la comunidad
4. **Backup**: Los datos se mantienen seguros en la nube

## 📝 Notas de Desarrollo

- Los datos de "nube" son simulados para demostración
- La sincronización incluye indicadores visuales
- La aplicación maneja errores de red gracefully
- Interfaz responsive y fácil de usar

---

**Desarrollado para demostrar el uso de SQLite y Hive en Flutter** 🥊