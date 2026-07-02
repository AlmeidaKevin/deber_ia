import 'package:geolocator/geolocator.dart';

/// Excepción propia para errores de GPS, con un código legible
/// que la UI puede usar para mostrar mensajes claros al usuario.
class GpsException implements Exception {
  final String code;
  final String message;
  GpsException(this.code, this.message);

  @override
  String toString() => 'GpsException($code): $message';
}

class GpsService {
  /// Verifica que el GPS del dispositivo esté encendido y que los
  /// permisos estén concedidos. Lanza [GpsException] si algo falla.
  Future<void> _ensureReady() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw GpsException(
        'SERVICE_DISABLED',
        'El servicio de ubicación (GPS) está desactivado',
      );
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw GpsException(
          'PERMISSION_DENIED',
          'El usuario denegó el permiso de ubicación',
        );
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw GpsException(
        'PERMISSION_DENIED_FOREVER',
        'Permiso denegado permanentemente. Habilítalo desde Ajustes.',
      );
    }
  }

  /// Obtiene la posición actual una única vez.
  Future<Position> getCurrentPosition() async {
    await _ensureReady();
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
    } catch (e) {
      throw GpsException('POSITION_ERROR', 'No se pudo obtener la ubicación: $e');
    }
  }

  /// Stream de posiciones para seguimiento continuo (watch).
  /// [distanceFilter] define cada cuántos metros se emite una nueva posición.
  Stream<Position> watchPosition({int distanceFilter = 5}) async* {
    await _ensureReady();
    final settings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: distanceFilter,
    );
    yield* Geolocator.getPositionStream(locationSettings: settings);
  }

  /// Abre los ajustes de la app para que el usuario habilite permisos
  /// manualmente cuando fueron denegados para siempre.
  Future<void> openSettings() async {
    await Geolocator.openAppSettings();
  }
}
