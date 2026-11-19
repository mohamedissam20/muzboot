import 'package:dio/dio.dart';
import 'package:dartz/dartz.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:phone_numbers_parser/metadata.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';
import 'package:shopping/user/core/text_form_fields/unique_phone_form_field/country_picker/cubit/countries.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/utils/international_phone_number.dart';

import 'handlers/unique_phone_form_field_handler.dart';
import 'unique_phone_form_field_states.dart';

typedef UniquePhoneAvailabilityChecker =
    Future<Either<Failure, bool>> Function({
      required String fullPhoneNumberWithPlusAndCountryKey,
      required CancelToken cancelToken,
    });

class UniquePhoneFormFieldCubit extends Cubit<UniquePhoneFormFieldStates> {
  final UniquePhoneAvailabilityChecker checkPhoneAvailability;
  late final UniquePhoneFormFieldHandler uniquePhoneFormFieldHandler;

  UniquePhoneFormFieldCubit({required this.checkPhoneAvailability})
    : super(UniquePhoneFormFieldStates.initial()) {
    uniquePhoneFormFieldHandler = UniquePhoneFormFieldHandler(this);
  }

  CancelToken? cancelCheckingToken;

  GlobalKey<FormState> formKey = GlobalKey<FormState>();
  TextEditingController controller = TextEditingController();
  FocusNode focusNode = FocusNode();
  bool shake = false;

  bool isFirstTime = true;

  bool? isExistsPhone;
  String theCompletePhoneNumber = "";
  bool isValidPhoneLength = false;

  @override
  void emit(UniquePhoneFormFieldStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  PhoneNumber? parsedPhoneNumber({required String countryCode}) =>
      InternationalPhoneNumber.parseMobile(
        value: controller.text.trim(),
        countryCode: countryCode,
      );

  bool isValidPhoneNumber({required String countryCode}) =>
      parsedPhoneNumber(countryCode: countryCode) != null;

  int maxInputLengthForCountry(String countryCode) {
    final isoCode = isoCodeConversionMap[countryCode.toUpperCase()];
    final lengths = isoCode == null ? null : metadataLengthsByIsoCode[isoCode];
    if (isoCode == null || lengths == null || lengths.mobile.isEmpty) return 16;

    final nationalPrefixLength =
        (metadataByIsoCode[isoCode]?.nationalPrefix ?? '')
            .replaceAll(RegExp(r'\D'), '')
            .length;
    final longestMobileNumber = lengths.mobile.reduce(
      (longest, length) => length > longest ? length : longest,
    );

    // Allow a national trunk prefix when the user enters one. The parser still
    // performs the authoritative validation after formatting.
    return (longestMobileNumber + nationalPrefixLength).clamp(1, 16);
  }

  List<int> numberLengthRangeForCountry(String countryCode) {
    final isoCode = isoCodeConversionMap[countryCode.toUpperCase()];
    final lengths = isoCode == null ? null : metadataLengthsByIsoCode[isoCode];
    if (isoCode == null || lengths == null || lengths.mobile.isEmpty) {
      return const [1, 15];
    }

    final nationalPrefixLength =
        (metadataByIsoCode[isoCode]?.nationalPrefix ?? '')
            .replaceAll(RegExp(r'\D'), '')
            .length;
    final acceptedNationalLengths = <int>{
      ...lengths.mobile,
      ...lengths.mobile.map((length) => length + nationalPrefixLength),
    }.toList()..sort();

    return [acceptedNationalLengths.first, acceptedNationalLengths.last];
  }

  @override
  Future<void> close() async {
    controller.dispose();
    focusNode.dispose();
    cancelCheckingToken?.cancel();
    await super.close();
  }

  void changePhoneCountry({required Country country}) =>
      uniquePhoneFormFieldHandler.changePhoneCountry(country: country);

  void onChangePhone() => uniquePhoneFormFieldHandler.onChangePhone();

  void onChangePhoneButDoNotAffectsState() =>
      uniquePhoneFormFieldHandler.onChangePhoneButDoNotAffectsState();

  void onSubmitInvalidForm() => uniquePhoneFormFieldHandler.onSubmitInvalidForm();

  Future<Either<Failure, bool>> isPhoneAvailable({
    required VoidCallback startLoading,
  }) => uniquePhoneFormFieldHandler.isPhoneAvailable(startLoading: startLoading);

  /// Legacy name retained for the admin app; true means the number is unused.
  Future<Either<Failure, bool>> isPhoneExists({
    required VoidCallback startLoading,
  }) => isPhoneAvailable(startLoading: startLoading);
}
