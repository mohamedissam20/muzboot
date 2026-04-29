import 'dart:io';

void main() async {
  final dir = Directory('lib/user');
  if (!dir.existsSync()) {
    print('Directory lib/user does not exist');
    return;
  }

  final files = dir.listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart')).toList();

  for (final file in files) {
    String content = await file.readAsString();
    bool changed = false;
    final fileName = file.path.split(Platform.pathSeparator).last;
    final isDataSourceImpl = fileName.endsWith('_remote_data_source_implementation.dart');
    final isDataSourceAbs = fileName.endsWith('_remote_data_source_abstraction.dart');
    final isRepoImpl = fileName.endsWith('_repo_implementation.dart') || fileName.endsWith('_repository_implementation.dart');
    final isRepoAbs = fileName.endsWith('_repo_abstraction.dart') || fileName.endsWith('_repository_abstraction.dart');
    final isUseCase = file.path.contains('${Platform.pathSeparator}use_cases${Platform.pathSeparator}');

    if (isDataSourceImpl) {
      if (!content.contains('Future<Either<AppError,')) {
        // Change Future<X> to Future<Either<AppError, X>>
        content = content.replaceAllMapped(RegExp(r'Future<([^>]+)>'), (m) {
          if (m.group(1)!.startsWith('Either')) return m.group(0)!;
          return 'Future<Either<AppError, ${m.group(1)}>>';
        });
        
        // Change dioHelper methods
        content = content.replaceAll('dioHelper.get(', 'dioHelper.getAppError(');
        content = content.replaceAll('dioHelper.post(', 'dioHelper.postAppError(');
        content = content.replaceAll('dioHelper.put(', 'dioHelper.putAppError(');
        content = content.replaceAll('dioHelper.delete(', 'dioHelper.deleteAppError(');
        content = content.replaceAll('dioHelper.patch(', 'dioHelper.patchAppError(');

        // Replace throw FailureMapper.toException(failure) with return Left(FailureMapper.fromObject(failure))
        content = content.replaceAll(
          'throw FailureMapper.toException(failure)',
          'return Left(FailureMapper.fromObject(failure))',
        );
        content = content.replaceAll(
          'throw FailureMapper.toException(e)',
          'return Left(FailureMapper.fromObject(e))',
        );

        // We also need to wrap success return with Right() - this is tricky with regex.
        // Usually it's `return Model.fromJson(...)` or `return unit`.
        // Let's do a more careful replace if it's returning something in the happy path.
        // Wait, what if they don't have try/catch? If they already throw Failure, they probably don't have Left/Right in DataSource Impl.
        // Actually, let's see if we can just wrap the whole body or change specific returns.
      }
    }

    if (isDataSourceAbs) {
       if (!content.contains('Future<Either<AppError,')) {
         content = content.replaceAllMapped(RegExp(r'Future<([^>]+)>'), (m) {
            if (m.group(1)!.startsWith('Either')) return m.group(0)!;
            return 'Future<Either<AppError, ${m.group(1)}>>';
         });
       }
    }

    if (isRepoAbs || isUseCase) {
      if (!content.contains('Future<Either<AppError,')) {
        content = content.replaceAllMapped(RegExp(r'Future<Either<Failure,([^>]+)>>'), (m) {
          return 'Future<Either<AppError,${m.group(1)}>>';
        });
        content = content.replaceAllMapped(RegExp(r'Future<Either<Failure, ([^>]+)>>'), (m) {
          return 'Future<Either<AppError, ${m.group(1)}>>';
        });
        // Also handle Future<X> if any
        content = content.replaceAllMapped(RegExp(r'Future<([^>]+)>'), (m) {
          if (m.group(1)!.startsWith('Either<AppError')) return m.group(0)!;
          if (m.group(1)!.startsWith('Either<Failure')) {
            return 'Future<Either<AppError, ' + m.group(1)!.substring(15);
          }
          if (m.group(1)!.startsWith('Either')) return m.group(0)!;
          return 'Future<Either<AppError, ${m.group(1)}>>';
        });
      }
    }

    if (isRepoImpl) {
      // In repo impl, we need to remove try/catch and just return the result.
      // This is very hard to do with pure regex without breaking the Dart syntax.
      // E.g.
      // try {
      //   final result = await remoteDataSource.get();
      //   return Right(result);
      // } on ServerException catch (e) {
      //   return Left(FailureMapper.fromObject(e));
      // }
      // Should become:
      // return await remoteDataSource.get();
      // Or result.fold(...)
    }

    // Add AppError import if not present and we made changes, or just add it to all targeted files.
    if (isDataSourceImpl || isDataSourceAbs || isRepoImpl || isRepoAbs || isUseCase) {
      if (!content.contains('app_error.dart')) {
        content = "import 'package:shopping/user/core/error/app_error.dart';\n" + content;
      }
    }

    if (content != await file.readAsString()) {
      await file.writeAsString(content);
      print('Updated: ${file.path}');
    }
  }
}
