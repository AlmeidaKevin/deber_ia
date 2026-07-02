import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import '../providers/gps_provider.dart';
import '../services/gps_service.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isWatching = ref.watch(isWatchingProvider);
    final streamAsync = ref.watch(positionStreamProvider);
    final onceAsync = ref.watch(currentPositionProvider);

    // Mientras se está en modo watch, priorizamos el stream;
    // si no, mostramos el resultado de la última lectura puntual.
    final Position? posicion = isWatching
        ? streamAsync.asData?.value
        : onceAsync.asData?.value;

    final String? errorMsg = isWatching
        ? _errorText(streamAsync.asError?.error)
        : _errorText(onceAsync.asError?.error);

    return Scaffold(
      appBar: AppBar(title: const Text('GPS con Flutter + geolocator')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: posicion != null
                    ? _PositionInfo(posicion: posicion)
                    : const Text('Todavía no se ha obtenido la ubicación.'),
              ),
            ),
            if (errorMsg != null) ...[
              const SizedBox(height: 8),
              Text(errorMsg, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: const Icon(Icons.my_location),
              label: onceAsync.isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Obtener ubicación actual'),
              onPressed: () => ref.invalidate(currentPositionProvider),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              icon: Icon(isWatching ? Icons.stop : Icons.play_arrow),
              style: ElevatedButton.styleFrom(
                backgroundColor: isWatching ? Colors.red : Colors.green,
                foregroundColor: Colors.white,
              ),
              label: Text(isWatching
                  ? 'Detener seguimiento'
                  : 'Iniciar seguimiento (watch)'),
              onPressed: () {
                ref.read(isWatchingProvider.notifier).state = !isWatching;
              },
            ),
          ],
        ),
      ),
    );
  }

  String? _errorText(Object? error) {
    if (error == null) return null;
    if (error is GpsException) return error.message;
    return error.toString();
  }
}

class _PositionInfo extends StatelessWidget {
  final Position posicion;
  const _PositionInfo({required this.posicion});

  @override
  Widget build(BuildContext context) {
    final hora = DateFormat('HH:mm:ss').format(
      DateTime.fromMillisecondsSinceEpoch(posicion.timestamp.millisecondsSinceEpoch),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Latitud: ${posicion.latitude}'),
        Text('Longitud: ${posicion.longitude}'),
        Text('Precisión: ${posicion.accuracy.toStringAsFixed(1)} m'),
        Text('Hora: $hora'),
      ],
    );
  }
}
