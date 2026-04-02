import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/send_reset_password_email/data/data_source/send_reset_password_email_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/authentication_methods/send_reset_password_email/network/send_reset_password_email_helper.dart';

class SendResetPasswordEmailRemoteDataSourceImplementation
    implements SendResetPasswordEmailRemoteDataSourceAbstraction {
  final SendResetPasswordEmailHelper sendResetPasswordEmailHelper;

  SendResetPasswordEmailRemoteDataSourceImplementation({
    required this.sendResetPasswordEmailHelper,
  });

  @override
  Future<Unit> sendResetPasswordEmail({
    required String email,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Unit> result = await sendResetPasswordEmailHelper
        .sendResetPasswordEmail(email: email, cancelToken: cancelToken);

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (_) => unit,
    );
  }
}
