import 'package:get_storage/get_storage.dart';

class StorageService {
  static final _box = GetStorage();
  static const key = 'grocery_items';

  static List<dynamic> read() {
    return _box.read<List<dynamic>>(key) ?? [];
  }

  static Future<void> write(List<Map<String, dynamic>> data) async {
    await _box.write(key, data);
  }
}