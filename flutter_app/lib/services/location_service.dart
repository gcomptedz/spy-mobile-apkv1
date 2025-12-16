import 'package:geolocator/geolocator.dart';
import 'dart:async';

class LocationService {
  static Position? _lastPosition;
  static StreamSubscription<Position>? _positionStream;
  
  /// Verifica se o serviço de localização está habilitado
  static Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }
  
  /// Verifica permissões de localização
  static Future<LocationPermission> checkPermission() async {
    return await Geolocator.checkPermission();
  }
  
  /// Solicita permissões de localização
  static Future<LocationPermission> requestPermission() async {
    return await Geolocator.requestPermission();
  }
  
  /// Obtém a posição atual do dispositivo
  static Future<Position?> getCurrentLocation() async {
    try {
      // Verificar se o serviço está habilitado
      bool serviceEnabled = await isLocationServiceEnabled();
      if (!serviceEnabled) {
        return null;
      }
      
      // Verificar permissões
      LocationPermission permission = await checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await requestPermission();
        if (permission == LocationPermission.denied) {
          return null;
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        return null;
      }
      
      // Obter posição
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
      
      _lastPosition = position;
      return position;
    } catch (e) {
      print('Erro ao obter localização: $e');
      return _lastPosition; // Retorna última posição conhecida
    }
  }
  
  /// Inicia monitoramento contínuo de localização
  static void startLocationTracking(Function(Position) onLocationUpdate) {
    _positionStream?.cancel();
    
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10, // Atualiza a cada 10 metros
    );
    
    _positionStream = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen((Position position) {
      _lastPosition = position;
      onLocationUpdate(position);
    });
  }
  
  /// Para o monitoramento de localização
  static void stopLocationTracking() {
    _positionStream?.cancel();
    _positionStream = null;
  }
  
  /// Obtém a última posição conhecida
  static Future<Position?> getLastKnownPosition() async {
    try {
      return await Geolocator.getLastKnownPosition();
    } catch (e) {
      return null;
    }
  }
  
  /// Calcula distância entre duas coordenadas (em metros)
  static double calculateDistance(
    double startLat,
    double startLng,
    double endLat,
    double endLng,
  ) {
    return Geolocator.distanceBetween(startLat, startLng, endLat, endLng);
  }
  
  /// Formata coordenadas para exibição
  static String formatCoordinates(Position position) {
    return 'Lat: ${position.latitude.toStringAsFixed(6)}, '
           'Lng: ${position.longitude.toStringAsFixed(6)}';
  }
  
  /// Obtém endereço aproximado (requer geocoding - não implementado)
  static Future<String> getAddressFromCoordinates(Position position) async {
    // TODO: Implementar com geocoding_plus ou google_maps_flutter
    return 'Lat: ${position.latitude.toStringAsFixed(4)}, '
           'Lng: ${position.longitude.toStringAsFixed(4)}';
  }
}
