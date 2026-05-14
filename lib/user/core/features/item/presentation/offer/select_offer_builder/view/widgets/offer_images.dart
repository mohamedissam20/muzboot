import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/features/item/presentation/offer/select_offer_builder/controller/select_offer_cubit.dart';
import 'package:shopping/user/core/features/item/presentation/widgets/image_arrows.dart';
import 'package:shopping/user/core/utils/color_manager.dart';

class OfferImagesBuilder extends StatelessWidget {
  const OfferImagesBuilder({super.key});

  @override
  Widget build(BuildContext context) {
    final SelectOfferCubit cubit = SelectOfferCubit.get(context);
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.8 * .6,
      width: MediaQuery.sizeOf(context).height * 0.8 * .6,
      child: Stack(
        children: [
          Builder(
            builder: (BuildContext context) => PageView.builder(
              controller: cubit.pageController,
              onPageChanged: (pageIndex) {
                cubit.selectImage(pageIndex);
              },
              itemBuilder: (context, index) => CachedNetworkImage(
                imageUrl: cubit.images[index],
                fit: BoxFit.cover,
                placeholder: (context, url) => Center(
                  child: Platform.isIOS
                      ? CupertinoActivityIndicator()
                      : CircularProgressIndicator(),
                ),
                errorWidget: (context, url, error) => Center(
                  child: Icon(
                    Icons.broken_image,
                    size: 25.r,
                    color: ColorManager.grey(
                      context: context,
                    ),
                  ),
                ),
              ),
              itemCount: cubit.images.length,
            ),
          ),
          Builder(
            builder: (BuildContext context) {
              if (cubit.images.length > 1) {
                return ProductImageNavigator(
                  controller: cubit.pageController,
                  totalImages: cubit.images.length,
                  onImageSelected: cubit.selectImage,
                );
              } else {
                return SizedBox.shrink();
              }
            },
          ),
        ],
      ),
    );
  }
}
