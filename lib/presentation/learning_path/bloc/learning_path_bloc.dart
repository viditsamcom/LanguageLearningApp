import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/lesson.dart';
import '../../../domain/entities/level.dart';
import '../../../domain/repositories/lesson_repository.dart';
import '../../../domain/repositories/progress_repository.dart';
import 'learning_path_event.dart';
import 'learning_path_state.dart';

class LearningPathBloc extends Bloc<LearningPathEvent, LearningPathState> {
  final LessonRepository lessonRepository;
  final ProgressRepository progressRepository;

  LearningPathBloc({
    required this.lessonRepository,
    required this.progressRepository,
  }) : super(LearningPathInitial()) {
    on<LearningPathLoadRequested>(_onLoadRequested);
    on<LearningPathRefreshRequested>(_onRefreshRequested);
  }

  Future<void> _onLoadRequested(
    LearningPathLoadRequested event,
    Emitter<LearningPathState> emit,
  ) async {
    emit(LearningPathLoading());
    try {
      // Seed data if first launch or data format changed
      final isSeeded = await lessonRepository.isDataSeeded();
      if (!isSeeded) {
        await progressRepository.resetProgress();
        await lessonRepository.seedDataFromAsset();
      }

      await _loadData(emit);
    } catch (e) {
      emit(LearningPathError(e.toString()));
    }
  }

  Future<void> _onRefreshRequested(
    LearningPathRefreshRequested event,
    Emitter<LearningPathState> emit,
  ) async {
    try {
      // Emit loading to force BlocBuilder rebuild with fresh data
      emit(LearningPathLoading());
      await _loadData(emit);
    } catch (e) {
      emit(LearningPathError(e.toString()));
    }
  }

  Future<void> _loadData(Emitter<LearningPathState> emit) async {
    final levels = await lessonRepository.getLevels();
    final progress = await progressRepository.getProgress();

    debugPrint('>>> LearningPath: completedLessonIds = ${progress.completedLessonIds}');
    debugPrint('>>> LearningPath: claimedRewardIds = ${progress.claimedRewardIds}');
    debugPrint('>>> LearningPath: totalXp = ${progress.totalXp}');

    // Apply progress status to lessons
    final updatedLevels = _applyProgressToLevels(levels, progress.completedLessonIds);

    // Log lesson statuses
    for (final level in updatedLevels) {
      for (final lesson in level.lessons) {
        debugPrint('>>> LearningPath: ${lesson.id} "${lesson.title}" => ${lesson.status}');
      }
    }

    emit(LearningPathLoaded(levels: updatedLevels, progress: progress));
  }

  List<Level> _applyProgressToLevels(List<Level> levels, Set<String> completedIds) {
    // Flatten all lessons, sorted by orderIndex
    final allLessons = <Lesson>[];
    for (final level in levels) {
      allLessons.addAll(level.lessons);
    }
    allLessons.sort((a, b) => a.orderIndex.compareTo(b.orderIndex));

    // Determine status for each lesson
    final statusMap = <String, LessonStatus>{};
    bool previousCompleted = true;

    for (final lesson in allLessons) {
      if (completedIds.contains(lesson.id)) {
        statusMap[lesson.id] = LessonStatus.completed;
        previousCompleted = true;
      } else if (previousCompleted) {
        statusMap[lesson.id] = LessonStatus.unlocked;
        previousCompleted = false;
      } else {
        statusMap[lesson.id] = LessonStatus.locked;
      }
    }

    // Rebuild levels with updated statuses
    return levels.map((level) {
      final updatedLessons = level.lessons.map((lesson) {
        return lesson.copyWith(
          status: statusMap[lesson.id] ?? LessonStatus.locked,
        );
      }).toList();

      return Level(
        id: level.id,
        title: level.title,
        subtitle: level.subtitle,
        orderIndex: level.orderIndex,
        lessons: updatedLessons,
      );
    }).toList();
  }
}
