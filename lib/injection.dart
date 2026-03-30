import 'package:get_it/get_it.dart';
import 'data/datasources/local/auth_local_datasource.dart';
import 'data/datasources/local/lesson_local_datasource.dart';
import 'data/datasources/local/progress_local_datasource.dart';
import 'data/datasources/remote/lesson_remote_datasource.dart';
import 'data/repositories/lesson_repository_impl.dart';
import 'data/repositories/progress_repository_impl.dart';
import 'data/repositories/reward_repository_impl.dart';
import 'domain/repositories/lesson_repository.dart';
import 'domain/repositories/progress_repository.dart';
import 'domain/repositories/reward_repository.dart';
import 'services/speech_service.dart';
import 'services/tts_service.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // Auth datasource
  final authLocal = AuthLocalDatasource();
  await authLocal.init();
  sl.registerLazySingleton(() => authLocal);

  // Datasources
  final lessonLocal = LessonLocalDatasource();
  await lessonLocal.init();
  sl.registerLazySingleton(() => lessonLocal);

  final progressLocal = ProgressLocalDatasource();
  await progressLocal.init();
  sl.registerLazySingleton(() => progressLocal);

  sl.registerLazySingleton(() => LessonRemoteDatasource());

  // Repositories
  sl.registerLazySingleton<LessonRepository>(
    () => LessonRepositoryImpl(
      localDatasource: sl<LessonLocalDatasource>(),
      remoteDatasource: sl<LessonRemoteDatasource>(),
    ),
  );

  sl.registerLazySingleton<ProgressRepository>(
    () => ProgressRepositoryImpl(localDatasource: sl<ProgressLocalDatasource>()),
  );

  sl.registerLazySingleton<RewardRepository>(
    () => RewardRepositoryImpl(),
  );

  // Services
  sl.registerLazySingleton(() => SpeechService());
  sl.registerLazySingleton(() => TtsService());
}
