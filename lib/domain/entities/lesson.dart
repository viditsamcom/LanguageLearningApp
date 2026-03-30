import 'package:equatable/equatable.dart';
import 'exercise.dart';

enum LessonStatus { locked, unlocked, completed }

class Lesson extends Equatable {
  final String id;
  final String title;
  final int orderIndex;
  final String levelId;
  final String nodeType; // star, chest, headphones, dumbbell, camera, owl
  final List<Exercise> exercises;
  final LessonStatus status;

  const Lesson({
    required this.id,
    required this.title,
    required this.orderIndex,
    required this.levelId,
    this.nodeType = 'star',
    this.exercises = const [],
    this.status = LessonStatus.locked,
  });

  Lesson copyWith({
    String? id,
    String? title,
    int? orderIndex,
    String? levelId,
    String? nodeType,
    List<Exercise>? exercises,
    LessonStatus? status,
  }) {
    return Lesson(
      id: id ?? this.id,
      title: title ?? this.title,
      orderIndex: orderIndex ?? this.orderIndex,
      levelId: levelId ?? this.levelId,
      nodeType: nodeType ?? this.nodeType,
      exercises: exercises ?? this.exercises,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [id, title, orderIndex, levelId, nodeType, exercises, status];
}
