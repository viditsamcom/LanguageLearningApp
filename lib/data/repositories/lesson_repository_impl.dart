import '../../domain/entities/exercise.dart';
import '../../domain/entities/lesson.dart';
import '../../domain/entities/level.dart';
import '../../domain/repositories/lesson_repository.dart';
import '../datasources/local/lesson_local_datasource.dart';
import '../datasources/remote/lesson_remote_datasource.dart';

class LessonRepositoryImpl implements LessonRepository {
  final LessonLocalDatasource localDatasource;
  final LessonRemoteDatasource remoteDatasource;

  LessonRepositoryImpl({
    required this.localDatasource,
    required this.remoteDatasource,
  });

  @override
  Future<bool> isDataSeeded() async {
    return localDatasource.isSeeded;
  }

  @override
  Future<void> seedDataFromAsset() async {
    if (localDatasource.isSeeded) return;

    // Clear old data when re-seeding (e.g. after format change)
    await localDatasource.resetData();

    final data = await remoteDatasource.loadSeedData();

    final courseTitle = data['course_title'] as String? ?? 'Course';

    // Store course title as language info for compatibility
    await localDatasource.saveLanguage({
      'id': 'es',
      'name': courseTitle,
      'locale': 'es-ES',
    });

    // Wrap flat lessons into a single level
    final lessons = (data['lessons'] as List).map((l) {
      final lessonMap = Map<String, dynamic>.from(l as Map);
      lessonMap['exercises'] = (lessonMap['exercises'] as List)
          .map((ex) => Map<String, dynamic>.from(ex as Map))
          .toList();
      return lessonMap;
    }).toList();

    final level = <String, dynamic>{
      'id': 'level_1',
      'title': courseTitle,
      'subtitle': '',
      'orderIndex': 0,
      'lessons': lessons,
    };

    await localDatasource.saveLevels([level]);
    await localDatasource.markSeeded();
  }

  @override
  Future<List<Level>> getLevels() async {
    final levelsData = localDatasource.getLevels();
    if (levelsData == null) return [];

    final language = localDatasource.getLanguage();
    final locale = language?['locale'] as String? ?? 'es-ES';

    return levelsData.map((levelMap) {
      final rawLessons = levelMap['lessons'];
      final lessonsList = rawLessons is List ? rawLessons : <dynamic>[];
      final lessons = lessonsList
          .where((e) => e != null && e is Map)
          .map((lessonMap) {
        final lMap = Map<String, dynamic>.from(lessonMap as Map);
        return _parseLesson(lMap, levelMap['id'] as String, locale);
      }).toList();

      return Level(
        id: levelMap['id'] as String,
        title: levelMap['title'] as String,
        subtitle: levelMap['subtitle'] as String? ?? '',
        orderIndex: levelMap['orderIndex'] as int,
        lessons: lessons,
      );
    }).toList()
      ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
  }

  @override
  Future<Lesson> getLessonById(String lessonId) async {
    final levels = await getLevels();
    for (final level in levels) {
      for (final lesson in level.lessons) {
        if (lesson.id == lessonId) return lesson;
      }
    }
    throw Exception('Lesson not found: $lessonId');
  }

  Lesson _parseLesson(Map<String, dynamic> map, String levelId, String locale) {
    final rawExercises = map['exercises'];
    final exercisesList = rawExercises is List ? rawExercises : <dynamic>[];
    final exercises = exercisesList
        .where((e) => e != null && e is Map)
        .map((exMap) {
      final eMap = Map<String, dynamic>.from(exMap as Map);
      return _parseExercise(eMap, locale);
    }).toList();

    return Lesson(
      id: map['id'] as String,
      title: map['title'] as String,
      orderIndex: (map['order'] ?? map['orderIndex'] ?? 0) as int,
      levelId: levelId,
      nodeType: map['nodeType'] as String? ?? 'star',
      exercises: exercises,
    );
  }

  Exercise _parseExercise(Map<String, dynamic> map, String locale) {
    final type = map['type'] as String;

    switch (type) {
      case 'translate':
        // Support both old (prompt/correctAnswer) and new (phrase/correct_option_index) formats
        final options = List<String>.from(map['options'] as List);
        final String prompt;
        final String correctAnswer;

        if (map.containsKey('phrase')) {
          prompt = map['phrase'] as String;
          final correctIndex = map['correct_option_index'] as int;
          correctAnswer = options[correctIndex];
        } else {
          prompt = map['prompt'] as String;
          correctAnswer = map['correctAnswer'] as String;
        }

        return TranslateExercise(
          id: map['id'] as String,
          prompt: prompt,
          correctAnswer: correctAnswer,
          options: options,
        );
      case 'read_out_loud':
      case 'read_aloud':
        // Support both old (expectedPhrase) and new (text_to_read) formats
        final expectedPhrase = (map['text_to_read'] ?? map['expectedPhrase']) as String;
        final prompt = (map['prompt'] ?? 'Read this out loud:') as String;

        return ReadAloudExercise(
          id: map['id'] as String,
          prompt: prompt,
          expectedPhrase: expectedPhrase,
          locale: map['locale'] as String? ?? locale,
        );
      case 'fill_blank':
        return FillBlankExercise(
          id: map['id'] as String,
          prompt: map['prompt'] as String,
          sentenceBefore: map['sentenceBefore'] as String,
          sentenceAfter: map['sentenceAfter'] as String,
          correctAnswer: map['correctAnswer'] as String,
          wordChoices: List<String>.from(map['wordChoices'] as List),
        );
      case 'chat_complete':
        return ChatCompleteExercise(
          id: map['id'] as String,
          prompt: map['prompt'] as String,
          speakerName: map['speakerName'] as String,
          speakerMessage: map['speakerMessage'] as String,
          correctResponse: map['correctResponse'] as String,
          responseOptions: List<String>.from(map['responseOptions'] as List),
        );
      default:
        throw Exception('Unknown exercise type: $type');
    }
  }
}
