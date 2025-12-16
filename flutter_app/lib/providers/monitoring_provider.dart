import 'package:flutter/foundation.dart';

class MonitoringProvider extends ChangeNotifier {
  bool _isMonitoring = false;
  int _collectionCount = 0;
  Map<String, dynamic>? _lastData;
  List<String> _logs = [];
  String? _error;
  
  // Getters
  bool get isMonitoring => _isMonitoring;
  int get collectionCount => _collectionCount;
  Map<String, dynamic>? get lastData => _lastData;
  List<String> get logs => _logs;
  String? get error => _error;
  
  // Setters
  void setMonitoring(bool value) {
    _isMonitoring = value;
    notifyListeners();
  }
  
  void incrementCollectionCount() {
    _collectionCount++;
    notifyListeners();
  }
  
  void updateLastData(Map<String, dynamic> data) {
    _lastData = data;
    addLog('Dados coletados: ${data['timestamp']}');
    notifyListeners();
  }
  
  void setError(String? error) {
    _error = error;
    if (error != null) {
      addLog('Erro: $error');
    }
    notifyListeners();
  }
  
  void addLog(String message) {
    final timestamp = DateTime.now().toString().substring(11, 19);
    _logs.insert(0, '[$timestamp] $message');
    
    // Manter apenas os últimos 50 logs
    if (_logs.length > 50) {
      _logs = _logs.sublist(0, 50);
    }
    
    notifyListeners();
  }
  
  void clearLogs() {
    _logs.clear();
    notifyListeners();
  }
  
  void reset() {
    _isMonitoring = false;
    _collectionCount = 0;
    _lastData = null;
    _error = null;
    notifyListeners();
  }
}
