import 'package:shared_preferences/shared_preferences.dart';

class PersistenceService {
  static const _dataKey = 'flexinventory_data_v1';

  static Future<void> saveInventoryJson(String json) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_dataKey, json);
  }

  static Future<String?> loadInventoryJson() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_dataKey);
  }
}
