import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/admin/features/submit_offer/presentation/controller/submit_offer_states.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/product_address_headers_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_product_entity.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_product_with_real_products_values.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/brands/domain/entities/brand_entity.dart';
import 'package:shopping/user/features/home/domain/entities/partition_entity.dart';
import '../../../../../user/core/text_form_fields/conditional_name/cubit/conditional_name_form_field_cubit.dart';
import '../../../../../user/core/text_form_fields/price/cubit/price_form_field_cubit.dart';
import '../../../../../user/core/components/toast.dart';
import '../../../../../admin/injection_container.dart' as admin_di;
import '../../domain/use_cases/submit_offer_use_case.dart';

class SubmitOfferCubit extends Cubit<SubmitOfferStates> {
  final SubmitOfferUseCase submitOfferUseCase;

  SubmitOfferCubit({required this.submitOfferUseCase})
    : super(SubmitOfferStates.initial());

  @override
  void emit(SubmitOfferStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  CancelToken? submitOfferCancelToken;

  @override
  Future<void> close() {
    submitOfferCancelToken?.cancel();
    return super.close();
  }

  ConditionalNameFormFieldCubit offerName = admin_di
      .sl<ConditionalNameFormFieldCubit>();
  PriceFormFieldCubit offerPrice = admin_di.sl<PriceFormFieldCubit>();
  PriceFormFieldCubit offerOldPrice = admin_di.sl<PriceFormFieldCubit>();
  TextEditingController descriptionController = TextEditingController();
  FocusNode descriptionFocusNode = FocusNode();
  int maxPieces = 1;
  bool offerExpirationDateShake = false;

  Future<void> start({
    required String partitionId,
    required String brandId,
    required List<OfferProductWithRealProductsValues> selectedOfferProducts,
  }) async {
    emit(state.copyWith(startLoading: Loading()));
    List<OfferProductWithRealProductsValues> temp =
        List<OfferProductWithRealProductsValues>.from(selectedOfferProducts);
    double theOldPriceTemp = 0;
    for (OfferProductWithRealProductsValues offerProduct in temp) {
      theOldPriceTemp +=
          (offerProduct.offerProduct.productPrice *
          offerProduct.offerProductOfferPieces);
    }

    offerOldPrice.controller.text = "${theOldPriceTemp.toStringAsFixed(1)} EGP";

    offerName.controller.text = temp
        .map((e) => ' ${e.offerProduct.productName} ')
        .toSet()
        .join(',');
    emit(
      state.copyWith(startLoading: SuccessfulLoading(), offerProducts: temp),
    );
  }

  void changeLevel(double value) {
    maxPieces = (value.round() + state.counter);
    emit(state.copyWith(range: value, counter: value == 0 ? 1 : state.counter));
  }

  void counterDecrease() {
    maxPieces = (state.range.round() + (state.counter - 1));
    emit(state.copyWith(counter: state.counter - 1));
  }

  void counterIncrease() {
    maxPieces = (state.range.round() + (state.counter + 1));
    emit(state.copyWith(counter: state.counter + 1));
  }

  void maxPiecesToggle() {
    emit(state.copyWith(enableMaxPieces: !state.enableMaxPieces));
  }

  Future<void> submitNoOfferExpirationDate() async {
    offerExpirationDateShake = true;
    emit(
      state.copyWith(offerExpirationDateSuccessColor: false, submitting: false),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      offerExpirationDateShake = false;
    });
  }

  void datePicker(BuildContext context) async {
    final tomorrow = DateTime.now().add(Duration(days: 1));
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: tomorrow,
      currentDate: tomorrow,
      firstDate: tomorrow,
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.green, // header background & selected date
              onPrimary: Colors.white, // text on primary color
              onSurface: Colors.black, // default text color
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: Colors.green, // button text color
              ),
            ),
            textTheme: TextTheme(
              bodyMedium: Theme.of(context).textTheme.bodyMedium!,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      emit(FinishSelectingDate(previousState: state, pickedDate: pickedDate));
    }
  }

  void timePicker(BuildContext context, DateTime pickedDate) async {
    TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.green, // header background & selected date
              onPrimary: Colors.white, // text on primary color
              onSurface: Colors.black, // default text color
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: Colors.green, // button text color
              ),
            ),
            textTheme: TextTheme(
              bodyMedium: Theme.of(context).textTheme.bodyMedium!,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedTime != null) {
      final DateTime fullDateTime = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );

      emit(
        state.copyWith(
          hasNoExpirationDate: false,
          expirationDate: fullDateTime,
          offerExpirationDateSuccessColor: true,
        ),
      );
    }
  }

  void deletingProduct(int index) {
    List<OfferProductWithRealProductsValues> temp =
        List<OfferProductWithRealProductsValues>.from(state.offerProducts)
          ..removeAt(index);
    double theOldPriceTemp = 0;
    for (OfferProductWithRealProductsValues offerProduct in temp) {
      theOldPriceTemp +=
          (offerProduct.offerProduct.productPrice *
          offerProduct.offerProductOfferPieces);
    }

    offerOldPrice.controller.text = "${theOldPriceTemp.toStringAsFixed(1)} EGP";

    offerName.controller.text = temp
        .map((e) => ' ${e.offerProduct.productName} ')
        .toSet()
        .join(',');

    emit(state.copyWith(offerProducts: temp));
  }

  void dateToggle() {
    emit(
      state.copyWith(
        expirationDate: null,
        hasNoExpirationDate: !state.hasNoExpirationDate,
        offerExpirationDateSuccessColor: true,
      ),
    );
  }

  Future<void> submit({
    required String partitionId,
    required String brandId,
  }) async {
    bool isAllFieldsValid = true;

    // TODO: check if offer name is repeated
    if (true) {
      isAllFieldsValid = false;
    }

    if (!offerPrice.formKey.currentState!.validate()) {
      offerPrice.onSubmitInvalidForm();
      isAllFieldsValid = false;
    }

    if (!state.hasNoExpirationDate && state.expirationDate == null) {
      submitNoOfferExpirationDate();
      isAllFieldsValid = false;
    }

    if (isAllFieldsValid) {
      submitOfferCancelToken?.cancel();
      submitOfferCancelToken = CancelToken();

      emit(state.copyWith(submitting: true));

      final OfferEntity tempOfferEntity = OfferEntity(
        offerId: null,
        offerProducts: state.offerProducts
            .map(
              (offerProductWithRealValue) => OfferProductEntity(
                productAddressHeadersEntity: ProductAddressHeadersEntity(
                  productPartition:
                      offerProductWithRealValue.offerProduct.productPartition.partitionId,
                  productBrand:
                      offerProductWithRealValue.offerProduct.productBrand.brandId!,
                  productCategory:
                      offerProductWithRealValue.offerProduct.productCategory.categoryId,
                  productId: offerProductWithRealValue.offerProduct.productId!,
                ),
                offerProductOfferPieces:
                    offerProductWithRealValue.offerProductOfferPieces,
                productSpecifies:
                    offerProductWithRealValue.offerProduct.productSpecifies,
                productAdditions:
                    offerProductWithRealValue.offerProduct.productAdditions,
              ),
            )
            .toList(),
        offerName: offerName.controller.text.trim(),
        offerDescription: descriptionController.text.trim().isNotEmpty
            ? descriptionController.text.trim()
            : null,
        offerNewPrice: double.parse(offerPrice.controller.text.trim()),
        offerExpirationDate: state.hasNoExpirationDate
            ? null
            : state.expirationDate,
        offerMaxPieces: state.enableMaxPieces ? maxPieces : null,
        offerPartition: PartitionEntity(partitionId: partitionId, partitionName: "", partitionImage: "",), 
        offerBrand: BrandEntity(
          brandId: brandId,
          brandName: 'brandName',
          brandImage: 'brandImage',
          brandCoverImage: 'brandCoverImage',
          brandDescription: 'brandDescription',
          brandPhone: 'brandPhone',
          brandCountryKey: 'brandCountryKey',
          brandCountryCode: 'brandCountryCode',
          brandEmail: 'brandEmail',
          brandLatLng: LatLng(0,0),
          brandWrittenLocation: "brandWrittenLocation",
          brandDelivery: BrandDeliveryEntity(
            deliveryTimeFrom: 0,
            deliveryTimeTo: 0,
            deliveryFee: 0,
            deliveryZones: []
          ),
          isBrandVerified: false,
          brandOrdersRate: 0,
          brandRank: 0,
          brandPartition: PartitionEntity(partitionId: "", partitionName: "", partitionImage: "",),
          isBrandOpen: false
        ), 
        offerFullStars: 0,
        offerHalfStars: 0,
        offerEmptyStars: 5,
      );

      final Either<Failure, Unit> submitResult = await submitOfferUseCase.call(
        accessToken: null,
        offerEntity: tempOfferEntity,
        cancelToken: submitOfferCancelToken!,
      );

      submitOfferCancelToken?.cancel();

      if (submitResult.isLeft()) {
        final Failure failure = submitResult.swap().getOrElse(
          () => throw Exception(),
        );
        emit(state.copyWith(submitting: false));
        showToast(text: failure.message, state: ToastStates.error);
      } else {
        return emit(FinishSubmitting(previousState: state));
      }
    }
  }
}
