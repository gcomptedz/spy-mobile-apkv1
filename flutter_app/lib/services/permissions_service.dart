import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/material.dart';

class PermissionsService {
  static Future<void> initialize() async {
    // Verificar permissões iniciais
    await checkAllPermissions();
  }
  
  static Future<Map<String, bool>> checkAllPermissions() async {
    return {
      'location': await Permission.location.isGranted,
      'locationAlways': await Permission.locationAlways.isGranted,
      'storage': await Permission.storage.isGranted,
      'camera': await Permission.camera.isGranted,
      'phone': await Permission.phone.isGranted,
    };
  }
  
  static Future<bool> requestLocationPermission() async {
    final status = await Permission.location.request();
    if (status.isGranted) {
      // Tentar pedir permissão "always"
      await Permission.locationAlways.request();
      return true;
    }
    return false;
  }
  
  static Future<bool> requestStoragePermission() async {
    final status = await Permission.storage.request();
    return status.isGranted;
  }
  
  static Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.request();
    return status.isGranted;
  }
  
  static Future<bool> requestPhonePermission() async {
    final status = await Permission.phone.request();
    return status.isGranted;
  }
  
  static Future<bool> requestAllPermissions() async {
    Map<Permission, PermissionStatus> statuses = await [
      Permission.location,
      Permission.locationAlways,
      Permission.storage,
      Permission.camera,
      Permission.phone,
    ].request();
    
    // Retorna true se pelo menos location foi concedida
    return statuses[Permission.location]?.isGranted ?? false;
  }
  
  static Future<void> showPermissionDialog(BuildContext context, String permission) async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permissão Necessária'),
        content: Text('O app precisa de permissão de $permission para funcionar corretamente.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: const Text('Abrir Configurações'),
          ),
        ],
      ),
    );
  }
}
