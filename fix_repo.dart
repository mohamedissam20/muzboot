import 'dart:io';

void main() async {
  final files = [
    'lib/user/features/authentication/register/data/repository_implementation/login_with_email_and_password_repo_implementation.dart',
    'lib/user/features/authentication/remind_me/data/repository_implementation/refresh_token_repo_implementation.dart',
    'lib/user/core/features/item/data/repository_implementation/add_to_cart_repository_implementation.dart',
    'lib/user/core/features/searched_products_and_offers/data/repository_implementation/get_searched_products_and_offers_repo_implementation.dart',
    'lib/user/features/authentication/payment_pin/data/repository_implementation/set_pin_repo_implementation.dart',
    'lib/user/features/authentication/create_account/data/repository_implementation/create_account_repo_implementation.dart'
  ];

  for (final path in files) {
    final file = File(path);
    if (!file.existsSync()) continue;
    String content = await file.readAsString();

    // Strategy for simple methods that return Right(result)
    // Replace:
    // try {
    //   final Type result = await remoteDataSourceAbstraction.method(...);
    //   return Right(result);
    // } catch (e, st) {
    //   return Left(FailureMapper.fromObject(e, st));
    // }
    //
    // With:
    //   final result = await remoteDataSourceAbstraction.method(...);
    //   return result;
    
    // Strategy for methods that return a mapped result (like LoginOrSignUpResultEntity)
    // We will do a generic replacement for try/catch that does mapping
    // But since it's only 6 files, I'll print the content that needs manual fix or use regex.

    // A generic regex for simple try/catch that returns Right(result) directly:
    final simpleRegex = RegExp(r'try \{\s*final [A-Za-z0-9_<>]+ (result) = await ([^;]+);\s*return Right\(result\);\s*\} catch \(e, st\) \{\s*return Left\(FailureMapper\.fromObject\(e, st\)\);\s*\}');
    content = content.replaceAllMapped(simpleRegex, (m) {
      return 'return await ${m.group(2)};';
    });

    final simpleRegexNoType = RegExp(r'try \{\s*final result = await ([^;]+);\s*return Right\(result\);\s*\} catch \(e, st\) \{\s*return Left\(FailureMapper\.fromObject\(e, st\)\);\s*\}');
    content = content.replaceAllMapped(simpleRegexNoType, (m) {
      return 'return await ${m.group(1)};';
    });

    // Strategy for mapped result:
    // try {
    //   final Type result = await remoteDataSourceAbstraction.method(...);
    //   return Right(Entity(...));
    // } catch (e, st) {
    //   return Left(FailureMapper.fromObject(e, st));
    // }
    final complexRegex = RegExp(r'try \{\s*final [A-Za-z0-9_<>]+ result = await ([^;]+);\s*return Right\(\s*([^\}]+?)\s*\);\s*\} catch \(e, st\) \{\s*return Left\(FailureMapper\.fromObject\(e, st\)\);\s*\}', dotAll: true);
    content = content.replaceAllMapped(complexRegex, (m) {
      final awaitCall = m.group(1)!;
      final rightContent = m.group(2)!;
      return '''final result = await $awaitCall;
    return result.fold(
      (error) => Left(error),
      (result) => Right($rightContent),
    );''';
    });

    // another catch format: catch (e)
    final complexRegex2 = RegExp(r'try \{\s*final [A-Za-z0-9_<>]+ result = await ([^;]+);\s*return Right\(\s*([^\}]+?)\s*\);\s*\} catch \(e\) \{\s*return Left\(FailureMapper\.fromObject\(e\)\);\s*\}', dotAll: true);
    content = content.replaceAllMapped(complexRegex2, (m) {
      final awaitCall = m.group(1)!;
      final rightContent = m.group(2)!;
      return '''final result = await $awaitCall;
    return result.fold(
      (error) => Left(error),
      (result) => Right($rightContent),
    );''';
    });

    await file.writeAsString(content);
    print('Fixed $path');
  }
}
