import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Cache error occurred']);
}

class DataParsingFailure extends Failure {
  const DataParsingFailure([super.message = 'Failed to parse data']);
}

class SpeechFailure extends Failure {
  const SpeechFailure([super.message = 'Speech recognition error']);
}
