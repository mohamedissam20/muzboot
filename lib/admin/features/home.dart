import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/admin/core/routes.dart';
import 'package:shopping/shared/components/custom_country_picker/cubit/countries.dart';
import 'package:shopping/shared/components/custom_country_picker/presentation/widgets/custom_country_picker_button.dart';
import 'package:shopping/shared/shared_entities_and_models/brand/brand_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/items_screen_parameters/items_screen_parameters_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/partition/partition_entity.dart';
import '../../shared/utils/color_manager.dart';
import '../../shared/utils/contains_arabic.dart';
import '../../shared/utils/text_styles.dart';

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext navigationContext) {
    return Scaffold(
      appBar: AppBar(),
      body: Column(
        children: [
          Center(
            child: Wrap(
              spacing: 10.r,
              runSpacing: 10.r,
              children: List.generate(6, (index) {
                final String imagePrefix = "assets/images/";
                final String imageSuffix = ".jpg";

                final String indexImage = switch (index) {
                  0 => "${imagePrefix}add_banner$imageSuffix",
                  1 => "${imagePrefix}add_partition$imageSuffix",
                  2 => "${imagePrefix}add_top_rated_item$imageSuffix",
                  3 => "${imagePrefix}add_brand$imageSuffix",
                  4 => "${imagePrefix}add_product$imageSuffix",
                  5 => "${imagePrefix}add_offer$imageSuffix",
                  _ => "",
                };
                final String indexName = switch (index) {
                  0 => "add banner",
                  1 => "add partition",
                  2 => "add top rated item",
                  3 => "add brand",
                  4 => "add product",
                  5 => "add offer",
                  _ => "",
                };
                return GestureDetector(
                  onTap: () {
                    switch (index) {
                      case (0):
                        print("Add banner");
                        break;
                      case (1):
                        print("Add partition");
                        break;
                      case (2):
                        break;
                      case (3):
                        navigationContext.push(
                          Routes.createBrandScreen,
                          extra: PartitionEntity(
                            partitionId: "",
                            partitionName: "",
                            partitionImage: "",
                          ),
                        );
                        break;
                      case (4):
                        navigationContext.push(
                          Routes.addProductScreen,
                          extra: ItemsScreenParametersEntity(
                            partitionId: "Snacks",
                            brandEntity: BrandEntity(
                              brandName: "Chips and crisps",
                              brandImage:
                                  "https://firebasestorage.googleapis.com/v0/b/furniture-1a005.appspot.com/o/PartitionsImages%2FSnacks%2FBrandsImages%2FChips_and_crisps%2Fimage_cropper_1755710480589.jpg?alt=media&token=1b01c43d-57df-43bc-a25f-ab81dbbc91be",
                              brandCoverImage: "",
                              brandId: '',
                              brandDescription: '',
                              brandPhone: '',
                              brandCountryKey: '',
                              brandCountryCode: '',
                              brandEmail: '',
                              brandLatLng: LatLng(0.0, 0.0),
                              brandWrittenLocation: '',
                              brandDelivery: BrandDeliveryEntity(
                                deliveryPeriod: '30-45 mins',
                                brandFee: 30,
                                deliveryZones: [],
                              ),
                              isBrandVerified: false,
                              brandOrdersRate: 3.5,
                              brandRank: 4.8,
                              isBrandOpen: true,
                              brandPartition: PartitionEntity(
                                partitionId: '',
                                partitionName: '',
                                partitionImage: '',
                              ),
                            ),
                          ),
                        );
                        break;
                      case (5):
                        navigationContext.push(
                          Routes.addOfferScreen,
                          extra: ItemsScreenParametersEntity(
                            partitionId: "Snacks",
                            brandEntity: BrandEntity(
                              brandName: "Chips and crisps",
                              brandImage:
                                  "https://firebasestorage.googleapis.com/v0/b/furniture-1a005.appspot.com/o/PartitionsImages%2FSnacks%2FBrandsImages%2FChips_and_crisps%2Fimage_cropper_1755710480589.jpg?alt=media&token=1b01c43d-57df-43bc-a25f-ab81dbbc91be",
                              brandCoverImage: "",
                              brandId: '',
                              brandDescription: '',
                              brandPhone: '',
                              brandCountryKey: '',
                              brandCountryCode: '',
                              brandEmail: '',
                              brandLatLng: LatLng(0.0, 0.0),
                              brandWrittenLocation: '',
                              brandDelivery: BrandDeliveryEntity(
                                deliveryPeriod: '30-45 mins',
                                brandFee: 30,
                                deliveryZones: [],
                              ),
                              isBrandVerified: false,
                              brandOrdersRate: 3.5,
                              brandRank: 4.8,
                              isBrandOpen: true,
                              brandPartition: PartitionEntity(
                                partitionId: '',
                                partitionName: '',
                                partitionImage: '',
                              ),
                            ),
                          ),
                        );
                        break;
                    }
                  },
                  child: index == 2
                      ? CustomCountryPickerButton(
                          onCountryChanged: (Country country) {
                            print(country);
                          },
                        )
                      : Container(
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
                                  context: navigationContext,
                                ),
                                ColorManager.appMainColorReverse(
                                  context: navigationContext,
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
                                  context: navigationContext,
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
                                  child: Image.asset(indexImage),
                                ),
                              ),
                              SizedBox(height: 3.5.r),
                              Container(
                                padding: EdgeInsetsDirectional.only(
                                  start: 7.r,
                                  end: 7.r,
                                ),
                                child: Text(
                                  indexName,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyles.font20Regular(
                                    context: navigationContext,
                                  ),
                                  textDirection: containsArabic(indexName)
                                      ? TextDirection.rtl
                                      : TextDirection.ltr,
                                ),
                              ),
                            ],
                          ),
                        ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
