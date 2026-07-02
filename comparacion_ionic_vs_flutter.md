# Comparación de soluciones GPS: Ionic vs Flutter

Basado en las implementaciones de `ionic-gps` (Capacitor Geolocation) y `flutter-gps` (geolocator + Riverpod).

---

## 1. Comparación lado a lado del código

### 1.1 Verificar y pedir permisos

**Ionic (`gps.service.ts`)**
```typescript
async ensurePermissions(): Promise<boolean> {
  let status = await Geolocation.checkPermissions();
  if (status.location !== 'granted') {
    status = await Geolocation.requestPermissions();
  }
  return status.location === 'granted';
}
```

**Flutter (`gps_service.dart`)**
```dart
Future<void> _ensureReady() async {
  final serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) throw GpsException('SERVICE_DISABLED', '...');

  LocationPermission permission = await Geolocator.checkPermission();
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

> **Diferencia clave:** `geolocator` distingue explícitamente el estado `deniedForever`, algo que Capacitor no expone directamente — en Ionic hay que inferirlo o guiar al usuario a Ajustes manualmente. `geolocator` también verifica si el servicio de ubicación del sistema está encendido (`isLocationServiceEnabled`) antes de tocar permisos; en Capacitor esa verificación no es tan explícita, normalmente el error llega recién al pedir la posición.

### 1.2 Obtener la posición actual (una vez)

**Ionic**
```typescript
const position = await Geolocation.getCurrentPosition({
  enableHighAccuracy: true,
  timeout: 10000,
  maximumAge: 0,
});
```

**Flutter**
```dart
final position = await Geolocator.getCurrentPosition(
  locationSettings: const LocationSettings(
    accuracy: LocationAccuracy.high,
    timeLimit: Duration(seconds: 10),
  ),
);
```

> Prácticamente simétrico. La diferencia es de nombres: `enableHighAccuracy: true` vs. `LocationAccuracy.high` (que además admite más niveles intermedios: `lowest`, `low`, `medium`, `high`, `best`, `bestForNavigation`).

### 1.3 Seguimiento continuo (watch / stream)

**Ionic — patrón callback**
```typescript
this.watchId = await Geolocation.watchPosition(
  { enableHighAccuracy: true, timeout: 10000 },
  (position, err) => {
    if (position) this.positionSubject.next(position);
    if (err) this.errorSubject.next({ code: 'WATCH_ERROR', message: err.message });
  }
);
// ...
await Geolocation.clearWatch({ id: this.watchId });
```

**Flutter — patrón Stream nativo del lenguaje**
```dart
Stream<Position> watchPosition({int distanceFilter = 5}) async* {
  await _ensureReady();
  final settings = LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: distanceFilter);
  yield* Geolocator.getPositionStream(locationSettings: settings);
}
// consumo:
ref.watch(positionStreamProvider); // se cancela solo al salir de pantalla (autoDispose)
```

> **Esta es la diferencia más importante entre ambas soluciones.** Ionic/Capacitor sigue el patrón *callback + id manual* heredado de Cordova: hay que guardar un `watchId` y acordarse de llamar `clearWatch()` (si no, se filtra el listener). Flutter expone un `Stream<Position>` real del lenguaje: se integra directo con `StreamBuilder`, `StreamProvider` de Riverpod, operadores de `rxdart`, etc., y con `autoDispose` se cancela solo. El código Flutter es más corto y con menos posibilidad de fugas de memoria por olvidarse de limpiar el listener.

---

## 2. Tabla comparativa

| Criterio | Ionic (Capacitor Geolocation) | Flutter (geolocator) |
|---|---|---|
| **Lenguaje / runtime** | TypeScript sobre WebView (puente JS↔nativo) | Dart compilado a código nativo ARM/x86 |
| **Rendimiento en updates frecuentes** | Cada posición cruza el puente JS-Nativo; overhead pequeño pero medible con `distanceFilter` bajo | Acceso más directo al canal de plataforma, menor latencia en streams de alta frecuencia |
| **Precisión configurable** | Boolean (`enableHighAccuracy`) | Enum de 6 niveles (`lowest` → `bestForNavigation`) |
| **Detección de servicio apagado** | Implícita (falla al pedir posición) | Explícita (`isLocationServiceEnabled()`) |
| **Estado "denegado para siempre"** | No diferenciado automáticamente | `LocationPermission.deniedForever` + `openAppSettings()` para abrir ajustes |
| **Patrón de seguimiento continuo** | Callback + `watchId` manual, requiere `clearWatch()` explícito | `Stream<Position>` nativo de Dart, se integra con `StreamProvider`/`StreamBuilder` |
| **Riesgo de fuga de memoria** | Medio (si se olvida `clearWatch`) | Bajo (`autoDispose` cancela el stream al salir de pantalla) |
| **Integración con gestión de estado** | RxJS (`BehaviorSubject`) — patrón común en Angular | Riverpod (`StreamProvider`/`FutureProvider`) — patrón idiomático de Flutter |
| **Configuración nativa post-instalación** | Requiere `npx cap sync` cada vez que cambia un plugin nativo | No requiere paso de sync adicional, solo `flutter pub get` |
| **Curva de aprendizaje** | Baja si ya se sabe Angular/RxJS | Baja si ya se sabe Dart/Riverpod (tu caso, dado que ya usás Riverpod en tus apps) |
| **Ecosistema de mapas asociado** | `@capacitor/google-maps` o Leaflet en WebView | `google_maps_flutter` — renderizado nativo, más fluido en listas/mapas con muchos marcadores |
| **Tamaño del código para la misma funcionalidad** | ~90 líneas (servicio + página) | ~85 líneas (servicio + provider + página), algo más repartido en capas |

---

## 3. ¿Cuál conviene según el caso de uso?

| Escenario | Recomendación | Motivo |
|---|---|---|
| Marcar ubicación una sola vez (check-in, formulario con geolocalización) | **Empate** — cualquiera sirve | La diferencia de rendimiento es imperceptible para una sola lectura |
| Rastreo GPS en tiempo real (delivery, navegación, apps de transporte) | **Flutter** | Menor overhead del stream nativo, sin puente WebView, mejor uso de batería en sesiones largas |
| Equipo ya trabaja 100% en Ionic/Angular | **Ionic** | Reutiliza conocimiento del equipo, no vale la pena introducir otro stack solo por el GPS |
| Proyecto ya usa Flutter + Supabase + Riverpod (tu stack actual) | **Flutter** | El código de este ejemplo ya se integra directo a tus providers existentes, sin fricción de arquitectura |
| Apps con geolocalización en segundo plano (background) | **Ambos requieren plugin adicional** | Ionic: `background-geolocation` de terceros. Flutter: `flutter_background_geolocation` o `workmanager`. Ninguno lo resuelve "de fábrica" con el paquete base |

---

## 4. Conclusión

Funcionalmente, ambas soluciones logran exactamente lo mismo con una cantidad de código casi idéntica: pedir permisos, leer la posición una vez, y suscribirse a actualizaciones continuas. La diferencia real está en el **modelo de concurrencia**: Capacitor expone un patrón de callbacks heredado de Cordova/JS, mientras que `geolocator` en Flutter expone un `Stream` nativo del lenguaje que es más seguro (se limpia solo) y se integra mejor con gestores de estado reactivos como Riverpod. Para tu stack habitual (Flutter + Supabase + Riverpod), la solución Flutter es la que menos fricción de arquitectura introduce.
