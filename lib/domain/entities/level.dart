import 'package:equatable/equatable.dart';
import 'lesson.dart';

class Level extends Equatable {
  final String id;
  final String title;
  final String subtitle;
  final int orderIndex;
  final List<Lesson> lessons;

  const Level({
    required this.id,
    required this.title,
    this.subtitle = '',
    required this.orderIndex,
    this.lessons = const [],
  });

  bool get isCompleted => lessons.every((l) => l.status == LessonStatus.completed);

  @override
  List<Object?> get props => [id, title, subtitle, orderIndex, lessons];
}
