import 'failure_abstract_class.dart';

class DioFailure extends Failure {
  final int? statusCode;

  DioFailure(
      super.message, {
        this.statusCode,
      });
}


class CancelTokenFailure extends DioFailure{
  CancelTokenFailure(super.message);
}

class DocumentNotFoundFailure extends Failure{
  const DocumentNotFoundFailure(super.message);
}

class UnauthorizedFailure extends Failure{
  const UnauthorizedFailure(super.message);
}