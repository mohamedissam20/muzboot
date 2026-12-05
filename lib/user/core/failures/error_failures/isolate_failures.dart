import '../failure.dart';

abstract class IsolateFailure extends Failure {
  const IsolateFailure({
    required super.message,
    required super.rawError,
    required super.stackTrace,
  });
}

class IsolateSpawnFailure extends IsolateFailure {
  const IsolateSpawnFailure({
    super.message = 'A background isolate could not be started',
    required super.rawError,
    required super.stackTrace,
  });
}

class RemoteExecutionFailure extends IsolateFailure {
  const RemoteExecutionFailure({
    super.message = 'An error occurred in a background isolate',
    required super.rawError,
    required super.stackTrace,
  });
}
