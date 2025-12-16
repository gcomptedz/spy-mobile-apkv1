import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:ui' as ui;

class ScreenshotService {
  /// Captura screenshot de um widget específico
  static Future<File?> captureWidget(GlobalKey key) async {
    try {
      RenderRepaintBoundary boundary =
          key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      
      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      
      if (byteData == null) return null;
      
      Uint8List pngBytes = byteData.buffer.asUint8List();
      
      // Salvar arquivo
      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filePath = '${directory.path}/screenshot_$timestamp.png';
      
      File file = File(filePath);
      await file.writeAsBytes(pngBytes);
      
      return file;
    } catch (e) {
      print('Erro ao capturar screenshot: $e');
      return null;
    }
  }
  
  /// Salva screenshot com nome customizado
  static Future<String?> saveScreenshot(Uint8List bytes, String filename) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/$filename';
      
      File file = File(filePath);
      await file.writeAsBytes(bytes);
      
      return filePath;
    } catch (e) {
      print('Erro ao salvar screenshot: $e');
      return null;
    }
  }
  
  /// Lista todos os screenshots salvos
  static Future<List<File>> listScreenshots() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final dir = Directory(directory.path);
      
      List<File> screenshots = [];
      await for (var entity in dir.list()) {
        if (entity is File && entity.path.contains('screenshot_')) {
          screenshots.add(entity);
        }
      }
      
      // Ordenar por data (mais recente primeiro)
      screenshots.sort((a, b) => b.path.compareTo(a.path));
      
      return screenshots;
    } catch (e) {
      print('Erro ao listar screenshots: $e');
      return [];
    }
  }
  
  /// Deleta um screenshot específico
  static Future<bool> deleteScreenshot(String filePath) async {
    try {
      File file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      print('Erro ao deletar screenshot: $e');
      return false;
    }
  }
  
  /// Deleta todos os screenshots antigos (mais de 7 dias)
  static Future<int> deleteOldScreenshots({int daysOld = 7}) async {
    try {
      final screenshots = await listScreenshots();
      int deletedCount = 0;
      final cutoffDate = DateTime.now().subtract(Duration(days: daysOld));
      
      for (var file in screenshots) {
        final stat = await file.stat();
        if (stat.modified.isBefore(cutoffDate)) {
          await file.delete();
          deletedCount++;
        }
      }
      
      return deletedCount;
    } catch (e) {
      print('Erro ao deletar screenshots antigos: $e');
      return 0;
    }
  }
  
  /// Obtém o tamanho total dos screenshots em MB
  static Future<double> getTotalScreenshotsSize() async {
    try {
      final screenshots = await listScreenshots();
      int totalBytes = 0;
      
      for (var file in screenshots) {
        totalBytes += await file.length();
      }
      
      return totalBytes / (1024 * 1024); // Converter para MB
    } catch (e) {
      print('Erro ao calcular tamanho: $e');
      return 0.0;
    }
  }
}
