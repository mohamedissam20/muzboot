import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';

import '../entities/create_account_result_entity.dart';

typedef CreateAccountSessionWriter =
    Future<Either<Failure, Unit>> Function(CreateAccountResultEntity result);
