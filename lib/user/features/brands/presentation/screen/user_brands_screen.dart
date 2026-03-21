import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/shared/components/if_text_big_then_slide.dart';
import 'package:shopping/user/core/routes.dart';
import 'package:shopping/user/features/brand_items/presentation/screen/brand_items_screen.dart';
import 'package:shopping/user/features/brands/presentation/controller/brands_cubit.dart';
import 'package:shopping/user/features/brands/presentation/controller/brands_states.dart';

import '../../../../../shared/Themes/color_manager.dart';
import '../../../../../shared/Themes/text_styles.dart';
import '../../../../../shared/app_constants.dart';
import '../../../../../shared/shared_entities_and_models/items_screen_parameters/items_screen_parameters_entity.dart';
import '../../../../../shared/utils/contains_arabic.dart';
import '../../../../../shared/shared_entities_and_models/partition/partition_entity.dart';

class UserBrandsScreen extends StatelessWidget {
  final PartitionEntity partitionEntity;
  const UserBrandsScreen({super.key, required this.partitionEntity});

  @override
  Widget build(BuildContext navigationContext) {
    BrandsCubit cubit = navigationContext.read<BrandsCubit>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            navigationContext.pop();
          },
          padding: EdgeInsetsDirectional.zero,
          icon: Icon(
            Icons.arrow_back_ios,
            size: 24.r,
            color: ColorManager.themeReverseColor(context: navigationContext),
          ),
        ),
        title: IfTextBigThenSlide(
          text: partitionEntity.partitionName,
          textStyle: TextStyles.font24SemiBold(context: navigationContext)
              .copyWith(
                color: ColorManager.appMainColor(context: navigationContext),
              ),
          ifTextIsNotBig: TextPositionIfNotSliding.center,
        ),
      ),
      body: BlocSelector<BrandsCubit, BrandsStates, LoadingState>(
        selector: (BrandsStates state) => state.loadingState,
        builder: (BuildContext blocSelectorContext, LoadingState loadingLikes) {
          if (loadingLikes is Loading) {
            return const Center(child: CircularProgressIndicator());
          } else if (loadingLikes is SuccessfulLoading) {
            return ConditionalBuilder(
              condition: cubit.brands.isNotEmpty,
              builder: (_) => SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.all(8.r),
                  child: Column(
                    children: [
                      Center(
                        child: Wrap(
                          spacing: 10.r,
                          runSpacing: 10.r,
                          children: List.generate(
                            cubit.brands.length,
                            (index) => GestureDetector(
                              onTap: () {
                                navigationContext.push(
                                  Routes.brandItemsScreen,
                                  extra: ItemsScreenParametersEntity(
                                    partitionId: partitionEntity.partitionName,
                                    brandEntity: cubit.brands[index],
                                  ),
                                );
                              },
                              child: Container(
                                height: 130.r + (20.r * 1.2.r) + 14.r,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10.r),
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.white,
                                      Colors.white,
                                      ColorManager.appMainColorReverse(
                                        context: blocSelectorContext,
                                      ),
                                      ColorManager.appMainColorReverse(
                                        context: blocSelectorContext,
                                      ),
                                    ],
                                    stops: [
                                      0,
                                      130.r / (130.r + (20.r * 1.2.r) + 14.r),
                                      130.r / (130.r + (20.r * 1.2.r) + 14.r),
                                      1,
                                    ],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: ColorManager.themeReverseColor(
                                        context: blocSelectorContext,
                                      ).withOpacity(.1),
                                      blurRadius: 6,
                                      offset: Offset(0, 3),
                                    ),
                                  ],
                                ),
                                clipBehavior: Clip.antiAliasWithSaveLayer,
                                child: Column(
                                  children: [
                                    SizedBox(
                                      height: 130.r,
                                      child: AspectRatio(
                                        aspectRatio: 1,
                                        child: CachedNetworkImage(
                                          imageUrl:
                                              cubit.brands[index].brandImage,
                                          fit: BoxFit.cover,
                                          placeholder: (context, url) => Center(
                                            child: Platform.isIOS
                                                ? CupertinoActivityIndicator()
                                                : CircularProgressIndicator(),
                                          ),
                                          errorWidget: (context, url, error) =>
                                              Center(
                                                child: Icon(
                                                  Icons.broken_image,
                                                  size: 28.r,
                                                  color: ColorManager.grey(
                                                    context:
                                                        blocSelectorContext,
                                                  ),
                                                ),
                                              ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 3.5.r),
                                    Container(
                                      padding: EdgeInsetsDirectional.only(
                                        start: 7.r,
                                        end: 7.r,
                                      ),
                                      child: Text(
                                        cubit.brands[index].brandName.trim(),
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyles.font20Regular(
                                          context: blocSelectorContext,
                                        ),
                                        textDirection:
                                            containsArabic(
                                              cubit.brands[index].brandName
                                                  .trim(),
                                            )
                                            ? TextDirection.rtl
                                            : TextDirection.ltr,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              fallback: (_) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Center(
                    child: Text(
                      "No brands yet",
                      style: TextStyles.font25Regular(
                        context: blocSelectorContext,
                      ),
                    ),
                  ),
                ],
              ),
            );
          } else if (loadingLikes is FailureLoading) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    loadingLikes.message,
                    style: TextStyles.font14Regular(
                      context: blocSelectorContext,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  GestureDetector(
                    onTap: () async {
                      await cubit.getBrands(partitionEntity: partitionEntity);
                    },
                    child: Icon(
                      Icons.refresh,
                      size: 20.r,
                      color: ColorManager.themeReverseColor(
                        context: blocSelectorContext,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
