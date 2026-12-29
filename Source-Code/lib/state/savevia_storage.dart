import 'package:shared_preferences/shared_preferences.dart';

abstract class SaveviaStorage {
  Future<String?> readState();
  Future<void> writeState(String rawJson);
}

class SharedPreferencesStorage implements SaveviaStorage {
  static const String stateKey = 'savevia.state.v1';

  @override
  Future<String?> readState() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(stateKey);
  }

  @override
  Future<void> writeState(String rawJson) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(stateKey, rawJson);
  }
}

class MemorySaveviaStorage implements SaveviaStorage {
  String? _data;

  MemorySaveviaStorage([this._data]);

  @override
  Future<String?> readState() async => _data;

  @override
  Future<void> writeState(String rawJson) async {
    _data = rawJson;
  }
}
