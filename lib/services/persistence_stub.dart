class PersistenceService {
  static Future<void> saveInventoryJson(String json) async {
    throw UnsupportedError('No persistence implementation for this platform.');
  }

  static Future<String?> loadInventoryJson() async {
    throw UnsupportedError('No persistence implementation for this platform.');
  }
}
