import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_entity.dart';

import '../../utils/app_constants.dart';

class AppStates extends Equatable {
  static const _unset = Object();
  final bool isDarkTheme;
  final bool isPhoneWidth;
  final List<ProductAddressHeadersEntity> likes;
  final List<ProductEntity> likedItems;
  final List<String> verifiedPhones;
  final List<String> verifiedEmails;

  final String? image;
  final String? firstName;
  final String? lastName;
  final String? writtenLocation;

  const AppStates({
    required this.isDarkTheme,
    required this.isPhoneWidth,
    required this.likes,
    required this.likedItems,
    required this.image,
    required this.firstName,
    required this.lastName,
    required this.writtenLocation,
    required this.verifiedPhones,
    required this.verifiedEmails,
  });

  factory AppStates.initial({
    required bool isDarkTheme,
    required bool isPhoneWidth,
  }) {
    AppConstants.isPhoneWidth = isPhoneWidth;
    return AppStates(
      isDarkTheme: isDarkTheme,
      isPhoneWidth: isPhoneWidth,
      likes: [],
      likedItems: [],
      image: null,
      firstName: null,
      lastName: null,
      verifiedPhones: [],
      verifiedEmails: [],
      writtenLocation: null,
    );
  }

  AppStates copyWith({
    bool? isDarkTheme,
    bool? isPhoneWidth,
    List<ProductAddressHeadersEntity>? likes,
    List<ProductEntity>? likedItems,
    Object? image = _unset,
    Object? firstName = _unset,
    Object? lastName = _unset,
    List<String>? verifiedPhones,
    List<String>? verifiedEmails,
    Object? writtenLocation = _unset,
  }) {
    return AppStates(
      isDarkTheme: isDarkTheme ?? this.isDarkTheme,
      isPhoneWidth: isPhoneWidth ?? this.isPhoneWidth,
      likes: likes ?? this.likes,
      likedItems: likedItems ?? this.likedItems,
      image: image == _unset ? this.image : image as String?,
      firstName: firstName == _unset ? this.firstName : firstName as String?,
      lastName: lastName == _unset ? this.lastName : lastName as String?,
      writtenLocation:
          writtenLocation == _unset
              ? this.writtenLocation
              : writtenLocation as String?,
      verifiedPhones: verifiedPhones ?? this.verifiedPhones,
      verifiedEmails: verifiedEmails ?? this.verifiedEmails,
    );
  }

  @override
  List<Object?> get props => [isDarkTheme, isPhoneWidth, likes, likedItems, image, firstName, lastName, writtenLocation, verifiedPhones, verifiedEmails];
}

class TokenFailedState extends AppStates {
  TokenFailedState({required AppStates previousState})
    : super(
        isDarkTheme: previousState.isDarkTheme,
        isPhoneWidth: previousState.isPhoneWidth,
        likes: previousState.likes,
        likedItems: previousState.likedItems,
        image: previousState.image,
        firstName: previousState.firstName,
        lastName: previousState.lastName,
        writtenLocation: previousState.writtenLocation,
        verifiedPhones: previousState.verifiedPhones,
        verifiedEmails: previousState.verifiedEmails,
      );
}
