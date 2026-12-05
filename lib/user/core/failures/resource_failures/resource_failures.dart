import '../failure.dart';

/// Shared failures for resources addressed through different data sources.
abstract class ResourceFailure extends Failure {
  const ResourceFailure({
    required super.message,
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}

/// The requested resource does not exist in the current data source.
class NotFoundFailure extends ResourceFailure {
  const NotFoundFailure({
    super.message = 'The requested resource was not found',
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}
