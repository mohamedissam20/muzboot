import 'package:equatable/equatable.dart';

import '../../../../../shared/app_constants.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/address_headers_abstract_class.dart';
import '../../../../../shared/shared_entities_and_models/item/real_values_abstract_class.dart';

class AppStates extends Equatable {

  final bool isDarkTheme;
  final bool isPhoneWidth;
  final List<AddressHeadersAbstractClass> likes;
  final List<RealValuesAbstractClass> likedItems;

  const AppStates({
    required this.isDarkTheme,
    required this.isPhoneWidth,
    required this.likes,
    required this.likedItems,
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
    );
  }

  AppStates copyWith({
    bool? isDarkTheme,
    bool? isPhoneWidth,
    List<AddressHeadersAbstractClass>? likes,
    List<RealValuesAbstractClass>? likedItems,
  }) {
    return AppStates(
      isDarkTheme: isDarkTheme ?? this.isDarkTheme,
      isPhoneWidth: isPhoneWidth ?? this.isPhoneWidth,
      likes: likes ?? this.likes,
      likedItems: likedItems ?? this.likedItems,
    );
  }

  @override
  List<Object?> get props => [
    isDarkTheme,
    isPhoneWidth,
    likes,
    likedItems,
  ];
}

class TokenFailedState extends AppStates{
  TokenFailedState({required AppStates previousState}) : super(
    isDarkTheme: previousState.isDarkTheme,
    isPhoneWidth: previousState.isPhoneWidth,
    likes: previousState.likes,
    likedItems: previousState.likedItems,
  );
}

