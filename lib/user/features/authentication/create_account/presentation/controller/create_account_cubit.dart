import 'dart:async';
import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/text_form_fields/location_form_field/cubit/location_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/name/cubit/name_form_field_cubit.dart';
import 'package:shopping/user/core/text_form_fields/password/cubit/password_form_field_cubit.dart';
import 'package:shopping/user/features/authentication/create_account/domain/use_cases/create_account_use_case.dart';
import 'package:shopping/user/features/authentication/create_account/domain/entities/create_account_location_entity.dart';
import 'package:shopping/user/features/authentication/create_account/domain/integration/create_account_session_writer.dart';
import '../../../../check_phone_and_send_verification/presentation/phone_form_field_with_verification_button/controller/phone_form_field_with_verification_button_cubit.dart';
import '../../../../check_phone_and_send_verification/presentation/phone_form_field_with_verification_button/controller/phone_form_field_with_verification_button_states.dart';
import 'create_account_states.dart';
import 'handlers/create_account_handler.dart';
import 'handlers/location_and_address_handler.dart';

class CreateAccountCubit extends Cubit<CreateAccountStates> {
  final CreateAccountUseCase createAccountUseCase;
  StreamSubscription<PhoneFormFieldWithVerificationButtonStates>?
  _phoneStateSubscription;

  // UI state variables (accessed by handlers)
  bool performAnimation = true;
  bool phoneShake = false;
  List<String> countries = ["Egypt"];
  String? selectedCountry;
  List<String> cities = ["Fayoum"];
  String? selectedCity;
  CreateAccountLocationEntity? userLocation;

  // Child Cubits
  final NameFormFieldCubit firstNameCubit;
  final NameFormFieldCubit lastNameCubit;
  final PasswordFormFieldCubit passwordCubit;
  final PasswordFormFieldCubit confirmPasswordCubit;
  final PhoneFormFieldWithVerificationButtonCubit
  phoneFormFieldWithVerificationButtonCubit;
  final LocationFormFieldCubit locationCubit;
  final CreateAccountSessionWriter persistSession;

  late final LocationAndAddressHandler locationAndAddressHandler;
  late final CreateAccountHandler createAccountHandler;

  CreateAccountCubit({
    required this.createAccountUseCase,
    required this.firstNameCubit,
    required this.lastNameCubit,
    required this.passwordCubit,
    required this.confirmPasswordCubit,
    required this.phoneFormFieldWithVerificationButtonCubit,
    required this.locationCubit,
    required this.persistSession,
  }) : super(CreateAccountStates.initial()) {
    locationAndAddressHandler = LocationAndAddressHandler(this);
    createAccountHandler = CreateAccountHandler(
      this,
      createAccountUseCase: createAccountUseCase,
      persistSession: persistSession,
    );
    _phoneStateSubscription = phoneFormFieldWithVerificationButtonCubit.stream
        .listen(_phoneStateListener);
  }

  @override
  void emit(CreateAccountStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    await _phoneStateSubscription?.cancel();
    createAccountHandler.dispose();
    await firstNameCubit.close();
    await lastNameCubit.close();
    await passwordCubit.close();
    await confirmPasswordCubit.close();
    await phoneFormFieldWithVerificationButtonCubit.close();
    await locationCubit.close();
    await super.close();
  }

  void _phoneStateListener(
    PhoneFormFieldWithVerificationButtonStates phoneState,
  ) {
    if (phoneState.phoneVerificationStatus ==
        PhoneVerificationStatus.verifying) {
      emit(state.copyWith(startLoading: true, isValidPhone: true));
    } else if (phoneState.phoneVerificationStatus ==
        PhoneVerificationStatus.notVerified) {
      emit(state.copyWith(startLoading: false));
    } else if (phoneState.phoneVerificationStatus ==
        PhoneVerificationStatus.verified) {
      emit(state.copyWith(startLoading: false, isValidPhone: true));
    }
  }

  // --- Getter proxies so the Screen accesses shake vars without knowing about the Handler ---
  bool get locationShake => locationAndAddressHandler.locationShake;
  bool get countryShake => locationAndAddressHandler.countryShake;
  bool get cityShake => locationAndAddressHandler.cityShake;

  void setImage({File? file}) => emit(state.copyWith(croppedImage: file));

  void selectCountry({required String country}) =>
      locationAndAddressHandler.selectCountry(country: country);
  void selectCity({required String city}) =>
      locationAndAddressHandler.selectCity(city: city);
  void selectLocation({required CreateAccountLocationEntity location}) =>
      locationAndAddressHandler.selectLocation(location: location);
  void cancelSelectedLocation() =>
      locationAndAddressHandler.cancelSelectedLocation();
  void togglePreferToRight() => locationAndAddressHandler.togglePreferToRight();
  void submitWithUnselectedCountry() =>
      locationAndAddressHandler.submitWithUnselectedCountry();
  void submitWithUnselectedCity() =>
      locationAndAddressHandler.submitWithUnselectedCity();
  void submitWithUnselectedLocation() =>
      locationAndAddressHandler.submitWithUnselectedLocation();
  void submitWithUnVerifiedPhone() =>
      locationAndAddressHandler.submitWithUnVerifiedPhone();

  Future<void> nextButton({required String email}) =>
      createAccountHandler.nextButton(email: email);
}
