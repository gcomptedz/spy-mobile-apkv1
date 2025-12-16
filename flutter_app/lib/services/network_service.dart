import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';

class NetworkService {
  static final Connectivity _connectivity = Connectivity();
  static final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();
  
  /// Verifica se há conexão com a internet
  static Future<bool> hasConnection() async {
    try {
      final result = await _connectivity.checkConnectivity();
      return result != ConnectivityResult.none;
    } catch (e) {
      return false;
    }
  }
  
  /// Obtém o tipo de conexão atual
  static Future<String> getConnectionType() async {
    try {
      final result = await _connectivity.checkConnectivity();
      
      switch (result) {
        case ConnectivityResult.wifi:
          return 'WiFi';
        case ConnectivityResult.mobile:
          return 'Dados Móveis';
        case ConnectivityResult.ethernet:
          return 'Ethernet';
        case ConnectivityResult.bluetooth:
          return 'Bluetooth';
        case ConnectivityResult.vpn:
          return 'VPN';
        case ConnectivityResult.none:
          return 'Sem Conexão';
        default:
          return 'Desconhecido';
      }
    } catch (e) {
      return 'Erro ao verificar';
    }
  }
  
  /// Obtém o endereço IP local (aproximado)
  static Future<String> getLocalIP() async {
    try {
      // Tenta pegar o IP local através das interfaces de rede
      for (var interface in await NetworkInterface.list()) {
        for (var addr in interface.addresses) {
          if (addr.type == InternetAddressType.IPv4 && !addr.isLoopback) {
            return addr.address;
          }
        }
      }
      return 'IP não disponível';
    } catch (e) {
      return 'Erro ao obter IP';
    }
  }
  
  /// Obtém informações do dispositivo
  static Future<Map<String, dynamic>> getDeviceInfo() async {
    try {
      if (Platform.isAndroid) {
        AndroidDeviceInfo androidInfo = await _deviceInfo.androidInfo;
        return {
          'platform': 'Android',
          'model': androidInfo.model,
          'manufacturer': androidInfo.manufacturer,
          'version': androidInfo.version.release,
          'sdk': androidInfo.version.sdkInt,
          'device': androidInfo.device,
          'brand': androidInfo.brand,
          'isPhysicalDevice': androidInfo.isPhysicalDevice,
        };
      } else if (Platform.isIOS) {
        IosDeviceInfo iosInfo = await _deviceInfo.iosInfo;
        return {
          'platform': 'iOS',
          'model': iosInfo.model,
          'name': iosInfo.name,
          'version': iosInfo.systemVersion,
          'isPhysicalDevice': iosInfo.isPhysicalDevice,
        };
      }
      return {'platform': 'Unknown'};
    } catch (e) {
      return {'error': e.toString()};
    }
  }
  
  /// Monitora mudanças na conectividade
  static Stream<ConnectivityResult> onConnectivityChanged() {
    return _connectivity.onConnectivityChanged;
  }
  
  /// Verifica se está conectado via WiFi
  static Future<bool> isWiFiConnected() async {
    final result = await _connectivity.checkConnectivity();
    return result == ConnectivityResult.wifi;
  }
  
  /// Verifica se está usando dados móveis
  static Future<bool> isMobileDataConnected() async {
    final result = await _connectivity.checkConnectivity();
    return result == ConnectivityResult.mobile;
  }
  
  /// Obtém informações completas de rede
  static Future<Map<String, dynamic>> getNetworkInfo() async {
    return {
      'connectionType': await getConnectionType(),
      'hasConnection': await hasConnection(),
      'localIP': await getLocalIP(),
      'isWiFi': await isWiFiConnected(),
      'isMobile': await isMobileDataConnected(),
      'timestamp': DateTime.now().toIso8601String(),
    };
  }
}
