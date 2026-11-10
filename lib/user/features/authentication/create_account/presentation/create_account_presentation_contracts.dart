import 'package:flutter/widgets.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/features/authentication/create_account/domain/entities/create_account_location_entity.dart';

typedef CreateAccountLocationPicker =
    Future<CreateAccountLocationEntity?> Function(BuildContext context);

typedef CreateAccountSuccessListener =
    void Function(UserDataEntity userDataEntity);
