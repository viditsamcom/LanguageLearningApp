import 'package:hive/hive.dart';
import '../../../core/constants/app_constants.dart';

class LessonLocalDatasource {
  late Box _lessonsBox;

  Future<void> init() async {
    _lessonsBox = await Hive.openBox(AppConstants.lessonsBoxName);
  }

  Future<void> saveLevels(List<Map<String, dynamic>> levels) async {
    await _lessonsBox.put('levels', levels);
  }

  List<Map<String, dynamic>>? getLevels() {
    final data = _lessonsBox.get('levels');
    if (data == null) return null;
    return List<Map<String, dynamic>>.from(
      (data as List).map((e) => _deepConvert(e)),
    );
  }

  /// Recursively converts Hive's internal lazy types to standard Dart types.
  /// Hive can return null for deeply nested maps/lists; this handles that safely.
  static dynamic _deepConvert(dynamic value) {
    if (value is Map) {
      return Map<String, dynamic>.fromEntries(
        value.entries.map((e) => MapEntry(e.key.toString(), _deepConvert(e.value))),
      );
    } else if (value is List) {
      return value.map((e) => _deepConvert(e)).toList();
    }
    return value;
  }

  Future<void> saveLanguage(Map<String, dynamic> language) async {
    await _lessonsBox.put('language', language);
  }

  Map<String, dynamic>? getLanguage() {
    final data = _lessonsBox.get('language');
    if (data == null) return null;
    return Map<String, dynamic>.from(data as Map);
  }

  static const int _dataVersion = 10; // Bumped: added read_aloud speech exercises

  bool get isSeeded {
    final version = _lessonsBox.get('dataVersion', defaultValue: 0) as int;
    return version == _dataVersion;
  }

  Future<void> markSeeded() async {
    await _lessonsBox.put('seeded', true);
    await _lessonsBox.put('dataVersion', _dataVersion);
  }

  Future<void> resetData() async {
    await _lessonsBox.clear();
  }
}
