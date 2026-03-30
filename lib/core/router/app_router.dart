import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../injection.dart';
import '../../domain/repositories/lesson_repository.dart';
import '../../domain/repositories/progress_repository.dart';
import '../../services/speech_service.dart';
import '../../presentation/learning_path/bloc/learning_path_bloc.dart';
import '../../presentation/learning_path/bloc/learning_path_event.dart';
import '../../presentation/learning_path/screens/learning_path_screen.dart';
import '../../presentation/lesson/bloc/lesson_bloc.dart';
import '../../presentation/lesson/bloc/lesson_event.dart';
import '../../presentation/lesson/screens/lesson_screen.dart';
import '../../presentation/reward/screens/reward_screen.dart';
import '../../presentation/auth/auth_screen.dart';
import '../../presentation/splash/splash_screen.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return MaterialPageRoute(
          builder: (_) => const SplashScreen(),
        );

      case '/auth':
        return MaterialPageRoute(
          builder: (_) => const AuthScreen(),
        );

      case '/home':
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => LearningPathBloc(
              lessonRepository: sl<LessonRepository>(),
              progressRepository: sl<ProgressRepository>(),
            )..add(LearningPathLoadRequested()),
            child: const LearningPathScreen(),
          ),
        );

      case '/lesson':
        final lessonId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => LessonBloc(
              lessonRepository: sl<LessonRepository>(),
              progressRepository: sl<ProgressRepository>(),
              speechService: sl<SpeechService>(),
            )..add(LessonStarted(lessonId)),
            child: const LessonScreen(),
          ),
        );

      case '/reward':
        return MaterialPageRoute(
          builder: (_) => const RewardScreen(),
        );

      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text('Route not found')),
          ),
        );
    }
  }
}
