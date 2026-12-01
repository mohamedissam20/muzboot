import 'package:dartz/dartz.dart';
import 'package:app_links/app_links.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/oauth_callback_stream_abstraction.dart';

class OAuthCallbackDataSource implements OAuthCallbackStreamAbstraction {
  final AppLinks appLinks;

  OAuthCallbackDataSource({required this.appLinks});

  @override
  Stream<Uri> get callbackLinks => appLinks.uriLinkStream;

  @override
  Future<Either<Failure, Uri?>> getInitialCallbackLink() async {
    try {
      return Right(await appLinks.getInitialLink());
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }
}
