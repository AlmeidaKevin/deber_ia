import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../services/gps_service.dart';

/// Instancia única del servicio de GPS.
final gpsServiceProvider = Provider<GpsService>((ref) => GpsService());

/// Obtiene la posición actual una sola vez (se dispara al leerlo
/// o al llamar a ref.invalidate(currentPositionProvider) para refrescar).
final currentPositionProvider = FutureProvider.autoDispose<Position>((ref) {
  return ref.watch(gpsServiceProvider).getCurrentPosition();
});

/// Controla si el seguimiento continuo está activo o no.
final isWatchingProvider = StateProvider<bool>((ref) => false);

/// Stream de posiciones, solo activo cuando isWatchingProvider es true.
final positionStreamProvider = StreamProvider.autoDispose<Position>((ref) {
  final isWatching = ref.watch(isWatchingProvider);
  if (!isWatching) {
    return const Stream.empty();
  }
  return ref.watch(gpsServiceProvider).watchPosition();
});
