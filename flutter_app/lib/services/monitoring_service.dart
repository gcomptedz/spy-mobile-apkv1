import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import '../config/app_config.dart';
import 'location_service.dart';
import 'network_service.dart';
import 'screenshot_service.dart';

class MonitoringService {
  static Timer? _monitoringTimer;
  static bool _isMonitoring = false;
  static int _collectionCount = 0;
  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      validateStatus: (status) => true, // Aceita todos os status
    ),
  );
  
  /// Verifica se o monitoramento está ativo
  static bool get isMonitoring => _isMonitoring;
  
  /// Retorna o contador de coletas
  static int get collectionCount => _collectionCount;
  
  /// Inicia o monitoramento periódico
  static Future<void> startMonitoring({
    required Function(Map<String, dynamic>) onDataCollected,
    required Function(String) onError,
  }) async {
    if (_isMonitoring) {
      onError('Monitoramento já está ativo');
      return;
    }
    
    _isMonitoring = true;
    _collectionCount = 0;
    await AppConfig.setMonitoringEnabled(true);
    
    // Coleta imediata
    await _collectAndSendData(onDataCollected, onError);
    
    // Configurar timer periódico
    final interval = AppConfig.getCollectionInterval();
    _monitoringTimer = Timer.periodic(
      Duration(seconds: interval),
      (_) => _collectAndSendData(onDataCollected, onError),
    );
  }
  
  /// Para o monitoramento
  static Future<void> stopMonitoring() async {
    _monitoringTimer?.cancel();
    _monitoringTimer = null;
    _isMonitoring = false;
    LocationService.stopLocationTracking();
    await AppConfig.setMonitoringEnabled(false);
  }
  
  /// Coleta dados e envia para o servidor
  static Future<void> _collectAndSendData(
    Function(Map<String, dynamic>) onDataCollected,
    Function(String) onError,
  ) async {
    try {
      final data = await collectAllData();
      _collectionCount++;
      
      onDataCollected(data);
      
      // Enviar para o servidor
      await sendDataToServer(data);
    } catch (e) {
      onError('Erro na coleta: $e');
    }
  }
  
  /// Coleta todos os dados do dispositivo
  static Future<Map<String, dynamic>> collectAllData() async {
    final Map<String, dynamic> data = {
      'device_id': AppConfig.getDeviceId(),
      'timestamp': DateTime.now().toIso8601String(),
      'collection_number': _collectionCount + 1,
    };
    
    // Coletar localização
    try {
      Position? position = await LocationService.getCurrentLocation();
      if (position != null) {
        data['location'] = {
          'latitude': position.latitude,
          'longitude': position.longitude,
          'accuracy': position.accuracy,
          'altitude': position.altitude,
          'speed': position.speed,
          'heading': position.heading,
          'timestamp': position.timestamp.toIso8601String(),
        };
      }
    } catch (e) {
      data['location'] = {'error': e.toString()};
    }
    
    // Coletar informações de rede
    try {
      data['network'] = await NetworkService.getNetworkInfo();
    } catch (e) {
      data['network'] = {'error': e.toString()};
    }
    
    // Coletar informações do dispositivo
    try {
      data['device'] = await NetworkService.getDeviceInfo();
    } catch (e) {
      data['device'] = {'error': e.toString()};
    }
    
    // Informações adicionais
    data['app_info'] = {
      'version': '2.0.0',
      'platform': Platform.operatingSystem,
      'os_version': Platform.operatingSystemVersion,
    };
    
    return data;
  }
  
  /// Envia dados para o servidor
  static Future<bool> sendDataToServer(Map<String, dynamic> data) async {
    try {
      final serverUrl = AppConfig.getServerUrl();
      final endpoint = '$serverUrl/api/monitoring/data';
      
      final response = await _dio.post(
        endpoint,
        data: jsonEncode(data),
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
        ),
      );
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        print('Dados enviados com sucesso');
        return true;
      } else {
        print('Falha ao enviar dados: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('Erro ao enviar dados: $e');
      // Salvar localmente para envio posterior
      await _saveDataLocally(data);
      return false;
    }
  }
  
  /// Salva dados localmente quando não consegue enviar
  static Future<void> _saveDataLocally(Map<String, dynamic> data) async {
    // TODO: Implementar salvamento local com SQLite
    print('Salvando dados localmente para envio posterior');
  }
  
  /// Envia screenshot para o servidor
  static Future<bool> sendScreenshot(File screenshot) async {
    try {
      final serverUrl = AppConfig.getServerUrl();
      final endpoint = '$serverUrl/api/monitoring/screenshot';
      
      FormData formData = FormData.fromMap({
        'device_id': AppConfig.getDeviceId(),
        'timestamp': DateTime.now().toIso8601String(),
        'screenshot': await MultipartFile.fromFile(
          screenshot.path,
          filename: screenshot.path.split('/').last,
        ),
      });
      
      final response = await _dio.post(
        endpoint,
        data: formData,
      );
      
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print('Erro ao enviar screenshot: $e');
      return false;
    }
  }
  
  /// Obtém estatísticas do monitoramento
  static Future<Map<String, dynamic>> getStatistics() async {
    final screenshotsSize = await ScreenshotService.getTotalScreenshotsSize();
    
    return {
      'is_monitoring': _isMonitoring,
      'collection_count': _collectionCount,
      'screenshots_size_mb': screenshotsSize.toStringAsFixed(2),
      'interval_seconds': AppConfig.getCollectionInterval(),
      'device_id': AppConfig.getDeviceId(),
    };
  }
}
