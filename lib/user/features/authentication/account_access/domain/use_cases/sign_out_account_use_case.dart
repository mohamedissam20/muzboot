import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/relied_supabase_session_repository.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_logout_result_entity.dart';

class SignOutAccountUseCase {
  final SupabaseSessionRepositoryAbstraction
  supabaseSessionRepositoryAbstraction;

  SignOutAccountUseCase({required this.supabaseSessionRepositoryAbstraction});

  Future<Either<Failure, SupabaseLogoutResultEntity>> call({
    required CancelToken cancelToken,
  }) => supabaseSessionRepositoryAbstraction.logout(cancelToken: cancelToken);
}
