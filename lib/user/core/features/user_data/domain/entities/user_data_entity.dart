import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';

import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_address_headers_entity.dart';

class UserDataEntity extends Equatable {
  final UserEntity userEntity;
  final List<ProductAddressHeadersEntity> likes;

  const UserDataEntity({required this.userEntity, required this.likes});

  UserDataEntity copyWith({
    UserEntity? userEntity,
    List<ProductAddressHeadersEntity>? likes,
  }) {
    return UserDataEntity(
      userEntity: userEntity ?? this.userEntity,
      likes: likes ?? this.likes,
    );
  }

  @override
  List<Object?> get props => [userEntity, likes];
}
