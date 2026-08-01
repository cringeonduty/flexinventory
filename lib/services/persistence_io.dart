import 'dart:io';
import 'package:path_provider/path_provider.dart';

class PersistenceService {
  static const _fileName = 'flexinventory_data.json';

  static Future<File> _dataFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_fileName');
  }

  static Future<void> saveInventoryJson(String json) async {
    final file = await _dataFile();
    final tempFile = File('${file.path}.tmp');
    await tempFile.writeAsString(json, flush: true);
    await tempFile.rename(file.path);
  }

  static Future<String?> loadInventoryJson() async {
    final file = await _dataFile();
    if (!await file.exists()) return null;
    try {
      return await file.readAsString();
    } catch (_) {
      return null;
    }
  }
}
