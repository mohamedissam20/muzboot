import 'package:cached_network_image/cached_network_image.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shopping/admin/core/routes.dart';
import 'package:shopping/admin/features/submit_offer/presentation/controller/submit_offer_cubit.dart';
import 'package:shopping/admin/features/submit_offer/presentation/controller/submit_offer_states.dart';
import 'package:shopping/user/core/components/after_loading_custom_widget.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/core/features/item/domain/entities/offer_entities/offer_product_with_real_products_values.dart';
import 'package:shopping/user/core/text_form_fields/notes_or_description_text_field.dart';
import '../../../../../user/core/components/if_text_big_then_slide.dart';
import '../../../../../user/core/text_form_fields/conditional_name/conditional_name_form_field.dart';
import '../../../../../user/core/text_form_fields/price/price_form_field.dart';
import '../../../../../user/core/text_form_fields/shake.dart';
import '../../../../../user/core/utils/color_manager.dart';
import '../../../../../user/core/utils/text_styles.dart';
import '../../domain/entity/submit_offer_screen_entity.dart';

class MaxPiecesModel extends Equatable {
  final bool enableMaxPieces;
  final double range;
  final int counter;

  const MaxPiecesModel({
    required this.enableMaxPieces,
    required this.range,
    required this.counter,
  });

  @override
  List<Object?> get props => [enableMaxPieces, range, counter];
}

class SubmitOfferScreen extends StatelessWidget {
  final SubmitOfferScreenEntity submitOfferScreenEntity;

  const SubmitOfferScreen({super.key, required this.submitOfferScreenEntity});

  @override
  Widget build(BuildContext navigationContext) {
    SubmitOfferCubit cubit = navigationContext.read<SubmitOfferCubit>();

    return BlocListener<SubmitOfferCubit, SubmitOfferStates>(
      listener: (BuildContext listenerContext, SubmitOfferStates state) {
        if (state is FinishSelectingDate) {
          cubit.timePicker(listenerContext, state.pickedDate);
        }
        if (state is FinishSubmitting) {
          // navigationContext.go(Routes.homeScreen);
        }
      },
      child: BlocSelector<SubmitOfferCubit, SubmitOfferStates, bool>(
        selector: (SubmitOfferStates state) => state.submitting,
        builder: (BuildContext willPopContext, bool submitting) {
          return WillPopScope(
            onWillPop: submitting
                ? () async => false
                : () async {
                    navigationContext.pop(cubit.state.offerProducts);
                    return false;
                  },
            child: Scaffold(
              appBar: AppBar(
                leading: IconButton(
                  onPressed: submitting
                      ? null
                      : () async {
                          navigationContext.pop(cubit.state.offerProducts);
                        },
                  padding: EdgeInsetsDirectional.zero,
                  icon: Icon(
                    Icons.arrow_back_ios,
                    size: 24.r,
                    color: submitting
                        ? ColorManager.grey(context: willPopContext)
                        : ColorManager.themeReverseColor(
                            context: willPopContext,
                          ),
                  ),
                ),
                title: Text("Submit offer"),
              ),
              body: AfterLoadingCustomWidget<SubmitOfferCubit, SubmitOfferStates>(
                selector: (SubmitOfferStates state) => state.startLoading,
                refreshFunction: () => cubit.start(
                  partitionId: submitOfferScreenEntity
                      .itemsScreenParametersEntity
                      .partitionId,
                  brandId: submitOfferScreenEntity
                      .itemsScreenParametersEntity
                      .brandEntity
                      .brandName,
                  selectedOfferProducts:
                      submitOfferScreenEntity.selectedProducts,
                ),
                builder: (_) => Padding(
                  padding: EdgeInsets.all(8.0.r),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              "Offer Products : ",
                              style: TextStyles.font18Regular(
                                context: willPopContext,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 5.h),
                        SizedBox(
                          height: 288.r,
                          child:
                              BlocSelector<
                                SubmitOfferCubit,
                                SubmitOfferStates,
                                List<OfferProductWithRealProductsValues>
                              >(
                                selector: (SubmitOfferStates state) =>
                                    state.offerProducts,
                                builder:
                                    (
                                      BuildContext offerProductsBuilderContext,
                                      List<OfferProductWithRealProductsValues>
                                      offerProducts,
                                    ) {
                                      return ListView.separated(
                                        scrollDirection: Axis.horizontal,
                                        itemBuilder: (_, index) => SizedBox(
                                          height: 270.r,
                                          width: 190.r,
                                          child: Column(
                                            children: [
                                              Stack(
                                                alignment: Alignment.topRight,
                                                children: [
                                                  Container(
                                                    width: 190.r,
                                                    height: 190.r,
                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            10.r,
                                                          ),
                                                    ),
                                                    clipBehavior: Clip
                                                        .antiAliasWithSaveLayer,
                                                    child: CachedNetworkImage(
                                                      imageUrl:
                                                          offerProducts[index]
                                                              .offerProduct
                                                              .productImages![0],
                                                      fit: BoxFit.cover,
                                                      placeholder:
                                                          (
                                                            context,
                                                            url,
                                                          ) => Center(
                                                            child:
                                                                AppConstants
                                                                    .isIOS!
                                                                ? CupertinoActivityIndicator()
                                                                : CircularProgressIndicator(),
                                                          ),
                                                      errorWidget:
                                                          (
                                                            context,
                                                            url,
                                                            error,
                                                          ) => Center(
                                                            child: Icon(
                                                              Icons
                                                                  .broken_image,
                                                              size: 25.r,
                                                              color:
                                                                  Colors.grey,
                                                            ),
                                                          ),
                                                    ),
                                                  ),
                                                  SizedBox(
                                                    height: 30.r,
                                                    width: 30.r,
                                                    child: MaterialButton(
                                                      minWidth: 0,
                                                      padding: EdgeInsets.zero,
                                                      color:
                                                          ColorManager.appMainColor(
                                                            context:
                                                                willPopContext,
                                                          ),
                                                      onPressed: () {
                                                        if (offerProducts
                                                                .length ==
                                                            1) {
                                                          navigationContext.pop(
                                                            List<
                                                              OfferProductWithRealProductsValues
                                                            >.from([]),
                                                          );
                                                        } else {
                                                          cubit.deletingProduct(
                                                            index,
                                                          );
                                                        }
                                                      },
                                                      child: Icon(
                                                        Icons.delete,
                                                        color:
                                                            ColorManager.appMainColorReverse(
                                                              context:
                                                                  willPopContext,
                                                            ),
                                                        size: 24.r,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              SizedBox(height: 2.h),
                                              Row(
                                                children: [
                                                  Text(
                                                    "Name : ",
                                                    style:
                                                        TextStyles.font12Bold(
                                                          context:
                                                              willPopContext,
                                                        ),
                                                  ),
                                                  Expanded(
                                                    child: IfTextBigThenSlide(
                                                      text: offerProducts[index]
                                                          .offerProduct
                                                          .productName,
                                                      textStyle:
                                                          TextStyles.font12Bold(
                                                            context:
                                                                willPopContext,
                                                          ),
                                                      ifTextIsNotBig:
                                                          TextPositionIfNotSliding
                                                              .notCenter,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              SizedBox(height: 2.h),
                                              Row(
                                                children: [
                                                  Text(
                                                    "Specifies : ",
                                                    style:
                                                        TextStyles.font12Bold(
                                                          context:
                                                              willPopContext,
                                                        ),
                                                  ),
                                                  Expanded(
                                                    child: IfTextBigThenSlide(
                                                      text:
                                                          "${offerProducts[index].offerProduct.productSpecifies}"
                                                              .replaceAll(
                                                                "{",
                                                                "",
                                                              )
                                                              .replaceAll(
                                                                "}",
                                                                "",
                                                              )
                                                              .replaceAll(
                                                                "[",
                                                                "(",
                                                              )
                                                              .replaceAll(
                                                                "]",
                                                                ")",
                                                              ),
                                                      textStyle:
                                                          TextStyles.font12Bold(
                                                            context:
                                                                willPopContext,
                                                          ),
                                                      ifTextIsNotBig:
                                                          TextPositionIfNotSliding
                                                              .notCenter,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              SizedBox(height: 2.h),
                                              Row(
                                                children: [
                                                  Text(
                                                    "Additions : ",
                                                    style:
                                                        TextStyles.font12Bold(
                                                          context:
                                                              willPopContext,
                                                        ),
                                                  ),
                                                  Expanded(
                                                    child: IfTextBigThenSlide(
                                                      text:
                                                          "${offerProducts[index].offerProduct.productAdditions.keys.toList()}"
                                                              .replaceAll(
                                                                "[",
                                                                "",
                                                              )
                                                              .replaceAll(
                                                                "]",
                                                                "",
                                                              ),
                                                      textStyle:
                                                          TextStyles.font12Bold(
                                                            context:
                                                                willPopContext,
                                                          ),
                                                      ifTextIsNotBig:
                                                          TextPositionIfNotSliding
                                                              .notCenter,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              SizedBox(height: 2.h),
                                              Row(
                                                children: [
                                                  Text(
                                                    "Offer pieces : ",
                                                    style:
                                                        TextStyles.font12Bold(
                                                          context:
                                                              willPopContext,
                                                        ),
                                                  ),
                                                  Expanded(
                                                    child: IfTextBigThenSlide(
                                                      text:
                                                          "${offerProducts[index].offerProductOfferPieces}",
                                                      textStyle:
                                                          TextStyles.font12Bold(
                                                            context:
                                                                willPopContext,
                                                          ),
                                                      ifTextIsNotBig:
                                                          TextPositionIfNotSliding
                                                              .notCenter,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              SizedBox(height: 2.h),
                                              Row(
                                                children: [
                                                  Text(
                                                    "Total Price : ",
                                                    style:
                                                        TextStyles.font12Bold(
                                                          context:
                                                              willPopContext,
                                                        ),
                                                  ),
                                                  Expanded(
                                                    child: IfTextBigThenSlide(
                                                      text:
                                                          "${offerProducts[index].offerProduct.productPrice * offerProducts[index].offerProductOfferPieces} EGP",
                                                      textStyle:
                                                          TextStyles.font12Bold(
                                                            context:
                                                                willPopContext,
                                                          ),
                                                      ifTextIsNotBig:
                                                          TextPositionIfNotSliding
                                                              .notCenter,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        separatorBuilder: (_, __) =>
                                            SizedBox(width: 10),
                                        itemCount: offerProducts.length,
                                      );
                                    },
                              ),
                        ),
                        SizedBox(height: 10.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              "Offer name : ",
                              style: TextStyles.font18Bold(
                                context: willPopContext,
                              ),
                            ),
                          ],
                        ),
                        ConditionalNameFormField(
                          cubit: cubit.offerName,
                          isEnabled: !submitting,
                          fieldLabel: "offer name",
                        ),
                        SizedBox(height: 10.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              "Offer description : ",
                              style: TextStyles.font18Bold(
                                context: willPopContext,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              "Offer price : ",
                              style: TextStyles.font18Bold(
                                context: willPopContext,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: PriceFormField(
                                cubit: cubit.offerOldPrice,
                                isEnabled: false,
                              ),
                            ),
                            SizedBox(width: 8.r),
                            Expanded(
                              child: PriceFormField(
                                cubit: cubit.offerPrice,
                                isEnabled: !submitting,
                              ),
                            ),
                          ],
                        ),
                        NotesOrDescriptionTextField(
                          controller: cubit.descriptionController,
                          enable: !submitting,
                          label: "offer description (optional)",
                        ),
                        SizedBox(height: 10.h),
                        BlocSelector<SubmitOfferCubit, SubmitOfferStates, bool>(
                          selector: (SubmitOfferStates state) =>
                              state.offerExpirationDateSuccessColor,
                          builder:
                              (
                                BuildContext offerExpirationTitleBuilderContext,
                                bool offerExpirationDateSuccessColor,
                              ) {
                                return ShakeWidget(
                                  shake: cubit.offerExpirationDateShake,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Offer expiration date : ",
                                        style:
                                            TextStyles.font18Bold(
                                              context: willPopContext,
                                            ).copyWith(
                                              color:
                                                  offerExpirationDateSuccessColor
                                                  ? ColorManager.appMainColor(
                                                      context: willPopContext,
                                                    )
                                                  : Colors.red,
                                            ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                        ),
                        Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                BlocSelector<
                                  SubmitOfferCubit,
                                  SubmitOfferStates,
                                  bool
                                >(
                                  selector: (SubmitOfferStates state) =>
                                      state.hasNoExpirationDate,
                                  builder:
                                      (
                                        BuildContext chooseDateBuilderContext,
                                        bool hasNoExpirationDate,
                                      ) {
                                        return GestureDetector(
                                          onTap:
                                              submitting || hasNoExpirationDate
                                              ? null
                                              : () {
                                                  cubit.datePicker(
                                                    chooseDateBuilderContext,
                                                  );
                                                },
                                          child: Container(
                                            height: 48.r,
                                            width: 48.r,
                                            padding: EdgeInsets.all(12.r),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(10.r),
                                              border: Border.all(
                                                width: 1,
                                                color: ColorManager.grey(
                                                  context: willPopContext,
                                                ),
                                              ),
                                              color:
                                                  submitting ||
                                                      hasNoExpirationDate
                                                  ? ColorManager.grey(
                                                      context: willPopContext,
                                                    )
                                                  : ColorManager.appMainColor(
                                                      context: willPopContext,
                                                    ),
                                            ),
                                            child: Icon(
                                              Icons.date_range_outlined,
                                              size: 22.r,
                                              color:
                                                  ColorManager.appMainColorReverse(
                                                    context: willPopContext,
                                                  ),
                                            ), // or any child
                                          ),
                                        );
                                      },
                                ),
                                SizedBox(width: 8.r),
                                BlocSelector<
                                  SubmitOfferCubit,
                                  SubmitOfferStates,
                                  DateTime?
                                >(
                                  selector: (SubmitOfferStates state) =>
                                      state.expirationDate,
                                  builder:
                                      (
                                        BuildContext
                                        expirationDateTextBuilderContext,
                                        DateTime? expirationDate,
                                      ) {
                                        if (expirationDate == null) {
                                          return Text(
                                            "Choose expiration date",
                                            style: TextStyles.font18Regular(
                                              context: willPopContext,
                                            ),
                                          );
                                        }
                                        return Text(
                                          DateFormat(
                                            'yyyy-MM-dd – kk:mm',
                                          ).format(expirationDate),
                                          style: TextStyles.font18Regular(
                                            context: willPopContext,
                                          ),
                                        );
                                      },
                                ),
                              ],
                            ),
                            SizedBox(height: 8.r),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Text(
                                  "or Until stocks last",
                                  style: TextStyles.font12Bold(
                                    context: willPopContext,
                                  ),
                                ),
                                Spacer(),
                                BlocSelector<
                                  SubmitOfferCubit,
                                  SubmitOfferStates,
                                  bool
                                >(
                                  selector: (SubmitOfferStates state) =>
                                      state.hasNoExpirationDate,
                                  builder:
                                      (
                                        BuildContext
                                        hasNoExpirationDateBuilderContext,
                                        bool hasNoExpirationDate,
                                      ) {
                                        return SizedBox(
                                          height: 30.r,
                                          width: 30.r,
                                          child: Checkbox(
                                            value: hasNoExpirationDate,
                                            activeColor: Colors.blue,
                                            onChanged: submitting
                                                ? null
                                                : (value) {
                                                    cubit.dateToggle();
                                                  },
                                          ),
                                        );
                                      },
                                ),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: 10.h),
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              width: 1,
                              color: ColorManager.themeReverseColor(
                                context: willPopContext,
                              ),
                            ),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          padding: EdgeInsetsDirectional.all(8.r),
                          child: BlocSelector<SubmitOfferCubit, SubmitOfferStates, MaxPiecesModel>(
                            selector: (SubmitOfferStates state) =>
                                MaxPiecesModel(
                                  enableMaxPieces: state.enableMaxPieces,
                                  range: state.range,
                                  counter: state.counter,
                                ),
                            builder:
                                (
                                  BuildContext maxPiecesBuilderContext,
                                  MaxPiecesModel maxPiecesModel,
                                ) {
                                  return Column(
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            "max pieces",
                                            style: TextStyles.font18Bold(
                                              context: maxPiecesBuilderContext,
                                            ),
                                          ),
                                          SizedBox(
                                            height: 30.r,
                                            width: 30.r,
                                            child: Checkbox(
                                              value: maxPiecesModel
                                                  .enableMaxPieces,
                                              activeColor: Colors.blue,
                                              onChanged: submitting
                                                  ? null
                                                  : (value) {
                                                      cubit.maxPiecesToggle();
                                                    },
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 8.h),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              children: [
                                                Text(
                                                  "${maxPiecesModel.range.round()}",
                                                  style:
                                                      TextStyles.font18Bold(
                                                        context:
                                                            maxPiecesBuilderContext,
                                                      ).copyWith(
                                                        color:
                                                            !maxPiecesModel
                                                                .enableMaxPieces
                                                            ? ColorManager.grey(
                                                                context:
                                                                    maxPiecesBuilderContext,
                                                              )
                                                            : ColorManager.themeReverseColor(
                                                                context:
                                                                    maxPiecesBuilderContext,
                                                              ),
                                                      ),
                                                ),
                                                SliderTheme(
                                                  data:
                                                      SliderTheme.of(
                                                        maxPiecesBuilderContext,
                                                      ).copyWith(
                                                        overlayShape:
                                                            SliderComponentShape
                                                                .noOverlay,
                                                      ),
                                                  child: Slider(
                                                    value: maxPiecesModel.range,
                                                    divisions: 19,
                                                    max: 190,
                                                    min: 0,
                                                    activeColor:
                                                        ColorManager.themeReverseColor(
                                                          context:
                                                              maxPiecesBuilderContext,
                                                        ),
                                                    inactiveColor:
                                                        ColorManager.grey(
                                                          context:
                                                              maxPiecesBuilderContext,
                                                        ),
                                                    thumbColor:
                                                        !maxPiecesModel
                                                            .enableMaxPieces
                                                        ? ColorManager.grey(
                                                            context:
                                                                maxPiecesBuilderContext,
                                                          )
                                                        : ColorManager.themeReverseColor(
                                                            context:
                                                                maxPiecesBuilderContext,
                                                          ),
                                                    onChanged:
                                                        submitting ||
                                                            !maxPiecesModel
                                                                .enableMaxPieces
                                                        ? null
                                                        : (value) {
                                                            cubit.changeLevel(
                                                              value,
                                                            );
                                                          },
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Container(
                                            padding: EdgeInsetsDirectional.all(
                                              10.r,
                                            ),
                                            decoration: BoxDecoration(
                                              color: ColorManager.appMainColor(
                                                context:
                                                    maxPiecesBuilderContext,
                                              ),
                                              border: Border.all(
                                                width: 1,
                                                color:
                                                    ColorManager.themeReverseColor(
                                                      context:
                                                          maxPiecesBuilderContext,
                                                    ),
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(10.r),
                                            ),
                                            clipBehavior:
                                                Clip.antiAliasWithSaveLayer,
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                GestureDetector(
                                                  onTap:
                                                      submitting ||
                                                          (maxPiecesModel
                                                                      .range ==
                                                                  0 &&
                                                              maxPiecesModel
                                                                      .counter ==
                                                                  1) ||
                                                          maxPiecesModel
                                                                  .counter ==
                                                              0 ||
                                                          !maxPiecesModel
                                                              .enableMaxPieces
                                                      ? null
                                                      : () {
                                                          cubit
                                                              .counterDecrease();
                                                        },
                                                  child: Container(
                                                    width: 33.r,
                                                    height: 33.r,
                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            10.r,
                                                          ),
                                                      color:
                                                          submitting ||
                                                              (maxPiecesModel
                                                                          .range ==
                                                                      0 &&
                                                                  maxPiecesModel
                                                                          .counter ==
                                                                      1) ||
                                                              maxPiecesModel
                                                                      .counter ==
                                                                  0 ||
                                                              !maxPiecesModel
                                                                  .enableMaxPieces
                                                          ? Colors.grey
                                                          : ColorManager.themeReverseColor(
                                                              context:
                                                                  maxPiecesBuilderContext,
                                                            ),
                                                    ),
                                                    clipBehavior: Clip
                                                        .antiAliasWithSaveLayer,
                                                    child: Icon(
                                                      Icons.remove,
                                                      color:
                                                          submitting ||
                                                              (maxPiecesModel
                                                                          .range ==
                                                                      0 &&
                                                                  maxPiecesModel
                                                                          .counter ==
                                                                      1) ||
                                                              maxPiecesModel
                                                                      .counter ==
                                                                  0 ||
                                                              !maxPiecesModel
                                                                  .enableMaxPieces
                                                          ? Colors.white
                                                          : ColorManager.themeSameColor(
                                                              context:
                                                                  maxPiecesBuilderContext,
                                                            ),
                                                      size: 24.r,
                                                    ),
                                                  ),
                                                ),
                                                SizedBox(width: 6.r),
                                                Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    Text(
                                                      ' ${maxPiecesModel.counter} ',
                                                      style: Theme.of(maxPiecesBuilderContext)
                                                          .textTheme
                                                          .bodyMedium!
                                                          .copyWith(
                                                            color:
                                                                !maxPiecesModel
                                                                    .enableMaxPieces
                                                                ? Colors.grey
                                                                : ColorManager.themeReverseColor(
                                                                    context:
                                                                        maxPiecesBuilderContext,
                                                                  ),
                                                            fontSize: 25.r,
                                                          ),
                                                    ),
                                                  ],
                                                ),
                                                SizedBox(width: 6.r),
                                                GestureDetector(
                                                  onTap:
                                                      submitting ||
                                                          maxPiecesModel
                                                                  .counter >
                                                              8 ||
                                                          !maxPiecesModel
                                                              .enableMaxPieces
                                                      ? null
                                                      : () {
                                                          cubit
                                                              .counterIncrease();
                                                        },
                                                  child: Container(
                                                    width: 33.r,
                                                    height: 33.r,
                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            10.r,
                                                          ),
                                                      color:
                                                          submitting ||
                                                              maxPiecesModel
                                                                      .counter >
                                                                  8 ||
                                                              !maxPiecesModel
                                                                  .enableMaxPieces
                                                          ? Colors.grey
                                                          : ColorManager.themeSameColor(
                                                              context:
                                                                  maxPiecesBuilderContext,
                                                            ),
                                                    ),
                                                    clipBehavior: Clip
                                                        .antiAliasWithSaveLayer,
                                                    child: Icon(
                                                      Icons.add,
                                                      color:
                                                          submitting ||
                                                              maxPiecesModel
                                                                      .counter >
                                                                  8 ||
                                                              !maxPiecesModel
                                                                  .enableMaxPieces
                                                          ? Colors.white
                                                          : ColorManager.themeSameColor(
                                                              context:
                                                                  maxPiecesBuilderContext,
                                                            ),
                                                      size: 24.r,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  );
                                },
                          ),
                        ),
                        SizedBox(height: 10.h),
                        SharedButton(
                          text: "Submit",
                          func: submitting
                              ? null
                              : () {
                                  cubit.submit(
                                    partitionId: submitOfferScreenEntity
                                        .itemsScreenParametersEntity
                                        .partitionId,
                                    brandId: submitOfferScreenEntity
                                        .itemsScreenParametersEntity
                                        .brandEntity
                                        .brandName,
                                  );
                                },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
