import 'package:shared_preferences/shared_preferences.dart';

class AppConfig {
  static late SharedPreferences _prefs;
  
  // Configurações do servidor
  // Para desenvolvimento local, use o IP da sua rede
  static const String localServerUrl = 'http://10.0.1.3:3000';
  // Para produção com Docker, configure a variável de ambiente SERVER_URL
  static const String defaultServerUrl = 'https://symmetrical-invention-wpqp74xx4vg3vg46-3000.app.github.dev';
  
  // URL do servidor (pode ser sobrescrito por variável de ambiente)
  static String get serverUrl {
    // Em produção, o Docker vai injetar a URL correta
    const envServerUrl = String.fromEnvironment('SERVER_URL', defaultValue: '');
    if (envServerUrl.isNotEmpty) {
      return envServerUrl;
    }
    return defaultServerUrl;
  }
  
  static const int collectionInterval = 120; // 2 minutos
  static const int requestTimeout = 15; // segundos
  
  // Bundle IDs
  static const String iosBundleId = 'com.github.iurirod.contador';
  static const String androidPackageName = 'com.iurirod.contador';
  
  // Configurações de monitoramento
  static const bool enableGPS = true;
  static const bool enableScreenshot = true;
  static const bool enableNetwork = true;
  static const bool enableBattery = true;
  
  static Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
  }
  
  static SharedPreferences get prefs => _prefs;
  
  // Getters para configurações personalizadas
  static String getServerUrl() {
    return _prefs.getString('server_url') ?? serverUrl;
  }
  
  static int getCollectionInterval() {
    return _prefs.getInt('collection_interval') ?? collectionInterval;
  }
  
  static bool isMonitoringEnabled() {
    return _prefs.getBool('monitoring_enabled') ?? false;
  }
  
  static Future<void> setMonitoringEnabled(bool value) async {
    await _prefs.setBool('monitoring_enabled', value);
  }
  
  static String getDeviceId() {
    String? deviceId = _prefs.getString('device_id');
    if (deviceId == null) {
      deviceId = DateTime.now().millisecondsSinceEpoch.toString();
      _prefs.setString('device_id', deviceId);
    }
    return deviceId;
  }
}
