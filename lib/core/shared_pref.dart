import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefHelper {
  static const _key = 'peminjaman_data';

  static Future<void> saveData(List<Map<String, dynamic>> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(data));
  }

  static Future<List<Map<String, dynamic>>> getData() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_key);
    if (jsonString == null) return [];
    final List<dynamic> decodedList = jsonDecode(jsonString);
    return decodedList.map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e)).toList();
  }
}
