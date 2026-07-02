# Flutter GPS App

Demo de geolocalización con **Flutter + geolocator + Riverpod**.

![Vista previa de la app Flutter GPS](./screenshots/flutter-gps-mockup.png)

> Mockup ilustrativo de la pantalla principal: AppBar índigo de Material 3, card con los datos de ubicación y dos botones (uno para leer la posición una vez, otro para iniciar/detener el seguimiento continuo, que cambia de verde a rojo según el estado).

---

## Índice

1. [Qué hace la app](#qué-hace-la-app)
2. [Estructura del proyecto](#estructura-del-proyecto)
3. [Requisitos previos](#requisitos-previos)
4. [Instalación](#instalación)
5. [Configurar permisos nativos](#configurar-permisos-nativos)
6. [Ejecutar la app](#ejecutar-la-app)
7. [Cómo funciona el código](#cómo-funciona-el-código)
8. [Solución de problemas](#solución-de-problemas)

---

## Qué hace la app

Una sola pantalla (`HomePage`) con:

- **Obtener ubicación actual**: botón que invalida `currentPositionProvider`, disparando `Geolocator.getCurrentPosition()` y mostrando latitud, longitud, precisión y hora.
- **Iniciar / Detener seguimiento**: botón que activa `isWatchingProvider`, lo que hace que `positionStreamProvider` empiece a escuchar `Geolocator.getPositionStream()` y actualice la UI en tiempo real. El botón cambia de verde ("Iniciar") a rojo ("Detener") según el estado.
- Errores (GPS apagado, permiso denegado, denegado para siempre) manejados con una excepción propia `GpsException` y mostrados directamente en la tarjeta.

## Estructura del proyecto

```
flutter-gps/
├── pubspec.yaml
├── android-permissions.xml     # copiar dentro de AndroidManifest.xml
├── ios-permissions.plist       # copiar dentro de Info.plist
├── screenshots/
│   └── flutter-gps-mockup.png
└── lib/
    ├── main.dart
    ├── services/
    │   └── gps_service.dart       # permisos, getCurrentPosition, watchPosition
    ├── providers/
    │   └── gps_provider.dart      # providers de Riverpod
    └── pages/
        └── home_page.dart         # UI
```

## Requisitos previos

- Flutter SDK 3.3+ (`flutter --version` para confirmar)
- Android Studio (con SDK de Android) o Xcode para iOS
- Un dispositivo físico o emulador con Google Play Services (para GPS simulado en el emulador de Android)

## Instalación

```bash
flutter pub get
```

Esto descarga `geolocator`, `flutter_riverpod` e `intl` según lo definido en `pubspec.yaml`. A diferencia de Ionic/Capacitor, **no hace falta un paso de sync adicional** después de instalar un paquete nativo.

## Configurar permisos nativos

### Android

Abrí `android/app/src/main/AndroidManifest.xml` y pegá, dentro de `<manifest>` (antes de `<application>`), el contenido de `android-permissions.xml`:

```xml
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
```

### iOS

Abrí `ios/Runner/Info.plist` y pegá el contenido de `ios-permissions.plist`:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>Esta app necesita tu ubicación para mostrarte contenido cercano</string>
```

## Ejecutar la app

```bash
# con un dispositivo/emulador ya corriendo (flutter devices para verificar)
flutter run

# build de release para Android
flutter build apk --release

# build de debug (más rápido para probar)
flutter build apk --debug
```

## Cómo funciona el código

**`gps_service.dart`** centraliza la lógica y valida en este orden:

```dart
Future<void> _ensureReady() async {
  final serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) throw GpsException('SERVICE_DISABLED', '...');

  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) {
      throw GpsException('PERMISSION_DENIED', '...');
    }
  }
  if (permission == LocationPermission.deniedForever) {
    throw GpsException('PERMISSION_DENIED_FOREVER', '...');
  }
}
```

1. ¿Está el GPS del sistema encendido?
2. ¿Hay permiso? Si no, lo pide.
3. ¿Fue denegado para siempre? Si es así, hay que guiar al usuario a Ajustes con `openSettings()`.

**`gps_provider.dart`** conecta el servicio con la UI vía Riverpod:

- `currentPositionProvider` (`FutureProvider.autoDispose`): una sola lectura, se puede volver a disparar con `ref.invalidate(...)`.
- `positionStreamProvider` (`StreamProvider.autoDispose`): solo se activa cuando `isWatchingProvider` es `true`; al ponerlo en `false` o salir de la pantalla, el stream se cancela solo (sin necesidad de un `clearWatch()` manual como en Ionic).

**`home_page.dart`** es un `ConsumerWidget` que observa ambos providers y muestra la posición o el error correspondiente.

## Solución de problemas

- **"El servicio de ubicación (GPS) está desactivado"**: activar el GPS desde los ajustes rápidos del dispositivo/emulador.
- **"Permiso denegado permanentemente"**: Ajustes → Apps → (tu app) → Permisos → Ubicación → habilitar manualmente (Android ya no vuelve a preguntar automáticamente después de dos rechazos).
- **El emulador no manda ubicación real**: usar los controles extendidos del emulador (⋮ → Location) para simular coordenadas o una ruta GPX.
- **`flutter build apk --release` falla con `Gradle build daemon disappeared unexpectedly` / crash de la JVM (`hs_err_pid...log`)**: típico en PCs con 8 GB de RAM, porque el daemon de Gradle pide más memoria de la disponible. Solución: en `android/gradle.properties` bajar la memoria del daemon:

  ```properties
  org.gradle.jvmargs=-Xmx2560M -XX:MaxMetaspaceSize=512m -XX:+HeapDumpOnOutOfMemoryError
  org.gradle.parallel=false
  org.gradle.daemon=true
  ```

  y luego limpiar antes de reintentar:

  ```bash
  cd android
  .\gradlew --stop
  cd ..
  flutter clean
  flutter pub get
  flutter build apk --release
  ```
