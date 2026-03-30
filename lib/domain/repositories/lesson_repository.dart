import '../entities/lesson.dart';
import '../entities/level.dart';

abstract class LessonRepository {
  Future<List<Level>> getLevels();
  Future<Lesson> getLessonById(String lessonId);
  Future<void> seedDataFromAsset();
  Future<bool> isDataSeeded();
}
