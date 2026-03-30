import 'dart:convert';
import 'package:flutter/services.dart';
import '../../../core/constants/app_constants.dart';

class LessonRemoteDatasource {
  Future<Map<String, dynamic>> loadSeedData() async {
    final jsonString = await rootBundle.loadString(AppConstants.seedDataPath);
    return json.decode(jsonString) as Map<String, dynamic>;
  }
}
