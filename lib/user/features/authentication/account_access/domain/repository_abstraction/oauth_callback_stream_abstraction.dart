import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class OAuthCallbackStreamAbstraction {
  Stream<Uri> get callbackLinks;

  Future<Either<Failure, Uri?>> getInitialCallbackLink();
}
